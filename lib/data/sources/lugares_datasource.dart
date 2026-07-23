import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/exceptions.dart';
import '../models/lugar_model.dart';

abstract class LugaresDataSource {
  Stream<List<LugarModel>> observarLugares();
  Stream<List<LugarModel>> observarLugaresPorCategoria(String? categoria);
  Future<LugarModel> obtenerLugarPorId(String id);
  Future<List<LugarModel>> buscarLugares(String consulta);
  Future<List<LugarModel>> obtenerLugares();
  Future<void> alternarGuardarLugar(String idLugar);
  Future<void> marcarComoVisitado(String idLugar);
  Future<void> desmarcarVisitado(String idLugar);
  Future<void> calificarLugar(String idLugar, double calificacion);
  Future<double?> obtenerMiCalificacion(String idLugar);
}

class LugaresDataSourceImpl implements LugaresDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  const LugaresDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  CollectionReference<Map<String, dynamic>> get _lugares =>
      _firestore.collection('places');

  CollectionReference<Map<String, dynamic>> get _usuarios =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _visitasAnalytics =>
      _firestore.collection('analytics_place_visits');


  Future<DocumentSnapshot<Map<String, dynamic>>?> _getDocPreferCache(
      DocumentReference<Map<String, dynamic>> ref,
      ) async {
    try {
      return await ref.get(const GetOptions(source: Source.cache));
    } catch (_) {
      try {
        return await ref.get();
      } catch (_) {
        return null;
      }
    }
  }


  Future<DocumentSnapshot<Map<String, dynamic>>?> _getDocFromServer(
      DocumentReference<Map<String, dynamic>> ref,
      ) async {
    try {
      return await ref.get(const GetOptions(source: Source.server));
    } catch (_) {
      try {
        return await ref.get(const GetOptions(source: Source.cache));
      } catch (_) {
        return null;
      }
    }
  }

  Future<QuerySnapshot<Map<String, dynamic>>?> _getQueryPreferCache(
      Query<Map<String, dynamic>> query,
      ) async {
    try {
      return await query.get(const GetOptions(source: Source.cache));
    } catch (_) {
      try {
        return await query.get();
      } catch (_) {
        return null;
      }
    }
  }

  List<LugarModel> _mapAndSort(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> docs,
      ) {
    final places = docs
        .map((d) => LugarModel.fromFirestore(d))
        .where((p) => p.estaActivo)
        .toList();
    places.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
    return places;
  }


  @override
  Stream<List<LugarModel>> observarLugares() {
    return _lugares.snapshots().handleError((error) {
      throw ServerException('Error al cargar lugares: $error');
    }).map((s) => _mapAndSort(s.docs));
  }

  @override
  Stream<List<LugarModel>> observarLugaresPorCategoria(String? categoria) {
    final categoriaNormalizada = categoria?.trim() ?? '';

    if (categoriaNormalizada.isEmpty ||
        categoriaNormalizada.toLowerCase() == 'todos') {
      return observarLugares();
    }

    return _lugares.snapshots().handleError((error) {
      throw ServerException('Error al cargar lugares: $error');
    }).map((s) {
      final todos = _mapAndSort(s.docs);
      return todos
          .where(
            (p) =>
        p.categoria.trim().toLowerCase() ==
            categoriaNormalizada.toLowerCase(),
      )
          .toList();
    });
  }

  @override
  Future<LugarModel> obtenerLugarPorId(String id) async {
    try {
      final doc = await _getDocFromServer(_lugares.doc(id));
      if (doc == null || !doc.exists) {
        throw const NotFoundException('Lugar no encontrado');
      }
      return LugarModel.fromFirestore(doc);
    } on NotFoundException {
      rethrow;
    } catch (e) {
      throw ServerException('Error al obtener lugar: $e');
    }
  }

  @override
  Future<List<LugarModel>> buscarLugares(String consulta) async {
    try {
      final q = consulta.trim().toLowerCase();
      if (q.isEmpty) return obtenerLugares();

      final snap = await _getQueryPreferCache(_lugares);
      if (snap == null) {
        throw const ServerException('No se pudieron cargar los lugares');
      }
      final places = _mapAndSort(snap.docs);

      return places.where((p) {
        final tags = p.etiquetas.map((e) => e.toLowerCase()).join(' ');
        final blob = [
          p.nombre,
          p.categoria,
          p.descripcion,
          p.contextoHistorico ?? '',
          p.direccion,
          tags,
        ].join(' ').toLowerCase();
        return blob.contains(q);
      }).toList();
    } catch (e) {
      throw ServerException('Error al buscar lugares: $e');
    }
  }

  @override
  Future<List<LugarModel>> obtenerLugares() async {
    try {
      final snap = await _getQueryPreferCache(_lugares);
      if (snap == null) {
        throw const ServerException('No se pudieron cargar los lugares');
      }
      return _mapAndSort(snap.docs);
    } catch (e) {
      throw ServerException('Error al obtener lugares: $e');
    }
  }


  @override
  Future<void> alternarGuardarLugar(String idLugar) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('No autenticado');

    final userRef = _usuarios.doc(uid);
    final placeRef = _lugares.doc(idLugar);

    final placeSnap = await _getDocPreferCache(placeRef);
    if (placeSnap == null || !placeSnap.exists) {
      throw const NotFoundException('Lugar no encontrado');
    }

    final userSnap = await _getDocPreferCache(userRef);
    final guardados =
    List<String>.from(userSnap?.data()?['savedPlaceIds'] ?? []);

    await userRef.set({
      'savedPlaceIds': guardados.contains(idLugar)
          ? FieldValue.arrayRemove([idLugar])
          : FieldValue.arrayUnion([idLugar]),
    }, SetOptions(merge: true));
  }


  @override
  Future<void> marcarComoVisitado(String idLugar) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('No autenticado');

    final userRef = _usuarios.doc(uid);
    final placeRef = _lugares.doc(idLugar);

    final userSnap = await _getDocFromServer(userRef);
    final placeSnap = await _getDocPreferCache(placeRef);

    if (placeSnap == null || !placeSnap.exists) {
      throw const NotFoundException('Lugar no encontrado');
    }

    final visitedIds =
    List<String>.from(userSnap?.data()?['visitedPlaceIds'] ?? []);
    if (visitedIds.contains(idLugar)) return; // Already visited — nothing to do.

    await userRef.set({
      'visitedPlaceIds': FieldValue.arrayUnion([idLugar]),
    }, SetOptions(merge: true));

    try {
      final analyticsRef = _visitasAnalytics.doc();
      final batch = _firestore.batch();
      batch.set(
        placeRef,
        {
          'visitsCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
      batch.set(analyticsRef, {
        'placeId': idLugar,
        'userId': uid,
        'createdAt': FieldValue.serverTimestamp(),
      });
      await batch.commit();
    } catch (_) {

    }
  }


  @override
  Future<void> desmarcarVisitado(String idLugar) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('No autenticado');

    final userRef = _usuarios.doc(uid);
    final placeRef = _lugares.doc(idLugar);

    final userSnap = await _getDocFromServer(userRef);
    final placeSnap = await _getDocPreferCache(placeRef);

    if (placeSnap == null || !placeSnap.exists) {
      throw const NotFoundException('Lugar no encontrado');
    }

    final visitedIds =
    List<String>.from(userSnap?.data()?['visitedPlaceIds'] ?? []);
    if (!visitedIds.contains(idLugar)) return;

    await userRef.set({
      'visitedPlaceIds': FieldValue.arrayRemove([idLugar]),
    }, SetOptions(merge: true));


    try {
      await placeRef.set(
        {
          'visitsCount': FieldValue.increment(-1),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
      // Non-fatal.
    }
  }


  @override
  Future<double?> obtenerMiCalificacion(String idLugar) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return null;

    final doc = await _getDocFromServer(
      _firestore
          .collection('places')
          .doc(idLugar)
          .collection('ratings')
          .doc(uid),
    );

    if (doc == null || !doc.exists) return null;
    return (doc.data()?['value'] as num?)?.toDouble();
  }


  @override
  Future<void> calificarLugar(String idLugar, double calificacion) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('No autenticado');

    final placeRef = _lugares.doc(idLugar);
    final ratingRef = _firestore
        .collection('places')
        .doc(idLugar)
        .collection('ratings')
        .doc(uid);

    final placeSnap = await _getDocFromServer(placeRef);
    if (placeSnap == null || !placeSnap.exists) {
      throw const NotFoundException('Lugar no encontrado');
    }

    final prev = await _getDocFromServer(ratingRef);
    final prevVal = (prev?.exists == true)
        ? (prev?.data()?['value'] as num?)?.toDouble() ?? 0.0
        : 0.0;

    await ratingRef.set(
      {
        'value': calificacion,
        'userId': uid,
        'updatedAt': FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );

    try {
      final data = placeSnap.data() ?? {};
      final totalResenas = (data['reviewsCount'] as num?)?.toInt() ?? 0;
      final calActual = (data['rating'] as num?)?.toDouble() ?? 0.0;

      double nuevaCal;
      int nuevasTotales;

      if (prev?.exists == true) {
        final sumaActual = calActual * totalResenas;
        nuevaCal = totalResenas > 0
            ? (sumaActual - prevVal + calificacion) / totalResenas
            : calificacion;
        nuevasTotales = totalResenas;
      } else {
        final sumaActual = calActual * totalResenas;
        nuevaCal = (sumaActual + calificacion) / (totalResenas + 1);
        nuevasTotales = totalResenas + 1;
      }

      await placeRef.set(
        {
          'rating': double.parse(nuevaCal.toStringAsFixed(1)),
          'reviewsCount': nuevasTotales,
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (_) {
    }
  }
}