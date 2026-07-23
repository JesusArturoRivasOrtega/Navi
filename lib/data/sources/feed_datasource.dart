import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import '../../core/errors/exceptions.dart';
import '../models/todos_models.dart';

abstract class FeedDataSource {
  Stream<List<PublicacionModel>> observarFeed();
  Stream<List<PublicacionModel>> observarPublicacionesDeUsuario(String userId);
  Stream<List<PublicacionModel>> observarPublicacionesGuardadas(String userId);
  Stream<List<PublicacionModel>> observarPublicacionesDeLugar(String placeId);
  Future<List<LugarTendenciaModel>> obtenerTendencias();
  Future<int> alternarMeGusta(String idPublicacion);
  Future<void> alternarGuardarPublicacion(String idPublicacion);
  Future<PublicacionModel> crearPublicacion({
    required String idLugar,
    required String nombreLugar,
    required String? categoriaLugar,
    required String urlImagen,
    required String? descripcion,
    required List<String> etiquetas,
  });
  Future<void> editarPublicacion({
    required String idPublicacion,
    required String? descripcion,
    required List<String> etiquetas,
  });
  Future<void> eliminarPublicacion(String idPublicacion);

  Stream<List<ComentarioModel>> observarComentarios(String idPublicacion);
  Future<ComentarioModel> agregarComentario({
    required String idPublicacion,
    required String texto,
  });
  Future<void> editarComentario({
    required String idComentario,
    required String texto,
  });
  Future<void> eliminarComentario({
    required String idComentario,
    required String idPublicacion,
  });
}

class FeedDataSourceImpl implements FeedDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  const FeedDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  String? get _uid => _auth.currentUser?.uid;

  CollectionReference<Map<String, dynamic>> get _publicaciones =>
      _firestore.collection('posts');

  CollectionReference<Map<String, dynamic>> get _comments =>
      _firestore.collection('comments');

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

  List<PublicacionModel> _mapPosts(QuerySnapshot<Map<String, dynamic>> s) {
    final posts = s.docs
        .map((d) => PublicacionModel.fromFirestore(d, idUsuarioActual: _uid))
        .toList();
    posts.sort((a, b) => b.fechaCreacion.compareTo(a.fechaCreacion));
    return posts;
  }

  @override
  Stream<List<PublicacionModel>> observarFeed() {
    return _publicaciones
        .orderBy('createdAt', descending: true)
        .limit(50)
        .snapshots()
        .map(_mapPosts);
  }

  @override
  Stream<List<PublicacionModel>> observarPublicacionesDeUsuario(String userId) {
    if (userId.isEmpty) return Stream.value([]);
    return _publicaciones
        .where('userId', isEqualTo: userId)
        .snapshots()
        .map(_mapPosts)
        .handleError((e, st) {
          debugPrint('[FeedDS] observarPublicacionesDeUsuario error: $e');
          throw e; // re-throw so StreamProvider shows error state
        });
  }

  @override
  Stream<List<PublicacionModel>> observarPublicacionesGuardadas(String userId) {
    return _publicaciones
        .where('savedBy', arrayContains: userId)
        .snapshots()
        .map(_mapPosts);
  }

  @override
  Stream<List<PublicacionModel>> observarPublicacionesDeLugar(String placeId) {
    return _publicaciones
        .where('placeId', isEqualTo: placeId)
        .limit(30)
        .snapshots()
        .map(_mapPosts);
  }

  @override
  Future<List<LugarTendenciaModel>> obtenerTendencias() async {
    try {
      final semanaAtras = DateTime.now().subtract(const Duration(days: 7));
      final snap = await _getQueryPreferCache(
        _publicaciones.where(
          'createdAt',
          isGreaterThan: Timestamp.fromDate(semanaAtras),
        ),
      );
      if (snap == null) throw const ServerException();

      final Map<String, Map<String, dynamic>> conteos = {};
      for (final doc in snap.docs) {
        final d = doc.data();
        final idLugar = d['placeId'] as String? ?? '';
        if (idLugar.isEmpty) continue;
        if (conteos.containsKey(idLugar)) {
          conteos[idLugar]!['postsCount'] =
              (conteos[idLugar]!['postsCount'] as int) + 1;
        } else {
          conteos[idLugar] = {
            'placeId': idLugar,
            'placeName': d['placeName'] ?? '',
            'imageUrl': d['imageUrl'] ?? '',
            'category': d['placeCategory'],
            'postsCount': 1,
          };
        }
      }

      final ordenados = conteos.values.toList()
        ..sort((a, b) =>
            (b['postsCount'] as int).compareTo(a['postsCount'] as int));

      return ordenados.take(6).map(LugarTendenciaModel.fromMap).toList();
    } catch (_) {
      throw const ServerException();
    }
  }

  @override
  Future<int> alternarMeGusta(String idPublicacion) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    final ref = _publicaciones.doc(idPublicacion);
    return _firestore.runTransaction<int>((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) throw const NotFoundException();

      final data = snap.data()!;
      final likeDe = List<String>.from(data['likedBy'] ?? []);
      final conteoActual = data['likesCount'] as int? ?? 0;

      int nuevoConteo;
      if (likeDe.contains(uid)) {
        likeDe.remove(uid);
        nuevoConteo = (conteoActual - 1).clamp(0, 999999);
      } else {
        likeDe.add(uid);
        nuevoConteo = conteoActual + 1;
      }

      tx.update(ref, {'likedBy': likeDe, 'likesCount': nuevoConteo});
      return nuevoConteo;
    });
  }

  @override
  Future<void> alternarGuardarPublicacion(String idPublicacion) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    final pubRef = _publicaciones.doc(idPublicacion);
    final userRef = _firestore.collection('users').doc(uid);
    final pubSnap = await _getDocPreferCache(pubRef);
    if (pubSnap == null || !pubSnap.exists) throw const NotFoundException();

    final guardadaPor = List<String>.from(pubSnap.data()?['savedBy'] ?? []);
    final batch = _firestore.batch();

    if (guardadaPor.contains(uid)) {
      batch.set(pubRef, {'savedBy': FieldValue.arrayRemove([uid])},
          SetOptions(merge: true));
      batch.set(userRef, {'savedPostIds': FieldValue.arrayRemove([idPublicacion])},
          SetOptions(merge: true));
    } else {
      batch.set(pubRef, {'savedBy': FieldValue.arrayUnion([uid])},
          SetOptions(merge: true));
      batch.set(userRef, {'savedPostIds': FieldValue.arrayUnion([idPublicacion])},
          SetOptions(merge: true));
    }
    await batch.commit();
  }

  @override
  Future<PublicacionModel> crearPublicacion({
    required String idLugar,
    required String nombreLugar,
    required String? categoriaLugar,
    required String urlImagen,
    required String? descripcion,
    required List<String> etiquetas,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    try {
      final userDoc =
      await _getDocPreferCache(_firestore.collection('users').doc(uid));
      final userData = userDoc?.data() ?? {};

      final modelo = PublicacionModel(
        id: '',
        idUsuario: uid,
        nombreUsuario: userData['username'] as String? ?? 'usuario',
        urlFotoUsuario: userData['photoUrl'] as String?,
        idLugar: idLugar,
        nombreLugar: nombreLugar,
        categoriaLugar: categoriaLugar,
        urlImagen: urlImagen,
        descripcion: descripcion,
        etiquetas: etiquetas,
        fechaCreacion: DateTime.now(),
      );

      final docRef = await _publicaciones.add(modelo.toFirestore());
      await _firestore
          .collection('users')
          .doc(uid)
          .set({'photosCount': FieldValue.increment(1)}, SetOptions(merge: true));

      final creado = await _getDocPreferCache(docRef);
      if (creado == null || !creado.exists) throw const ServerException();
      return PublicacionModel.fromFirestore(creado, idUsuarioActual: uid);
    } catch (_) {
      throw const ServerException();
    }
  }

  @override
  Future<void> editarPublicacion({
    required String idPublicacion,
    required String? descripcion,
    required List<String> etiquetas,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    final ref = _publicaciones.doc(idPublicacion);
    final snap = await _getDocPreferCache(ref);
    if (snap == null || !snap.exists) throw const NotFoundException();

    final ownerId = snap.data()?['userId'] as String?;
    if (ownerId != uid) throw const AuthException('No tienes permiso');

    await ref.set({
      'caption': descripcion,
      'hashtags': etiquetas,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> eliminarPublicacion(String idPublicacion) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    final ref = _publicaciones.doc(idPublicacion);
    final snap = await _getDocPreferCache(ref);
    if (snap == null || !snap.exists) throw const NotFoundException();

    final ownerId = snap.data()?['userId'] as String?;
    if (ownerId != uid) throw const AuthException('No tienes permiso');

    final batch = _firestore.batch();
    batch.delete(ref);

    batch.set(
      _firestore.collection('users').doc(uid),
      {'photosCount': FieldValue.increment(-1)},
      SetOptions(merge: true),
    );

    QuerySnapshot<Map<String, dynamic>>? comentariosSnap;
    try {
      comentariosSnap = await _comments
          .where('postId', isEqualTo: idPublicacion)
          .get();
    } catch (_) {
      comentariosSnap = null;
    }
    if (comentariosSnap != null) {
      for (final doc in comentariosSnap.docs) {
        batch.delete(doc.reference);
      }
    }

    await batch.commit();
  }

  @override
  Stream<List<ComentarioModel>> observarComentarios(String idPublicacion) {
    return _comments
        .where('postId', isEqualTo: idPublicacion)
        .snapshots()
        .map((s) {
      final lista = s.docs.map(ComentarioModel.fromFirestore).toList();
      lista.sort((a, b) => a.fechaCreacion.compareTo(b.fechaCreacion));
      return lista;
    });
  }

  @override
  Future<ComentarioModel> agregarComentario({
    required String idPublicacion,
    required String texto,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    try {
      final userDoc =
      await _getDocPreferCache(_firestore.collection('users').doc(uid));
      final userData = userDoc?.data() ?? {};
      final postRef = _publicaciones.doc(idPublicacion);
      final postSnap = await _getDocPreferCache(postRef);
      if (postSnap == null || !postSnap.exists) throw const NotFoundException();

      final docRef = _comments.doc();
      final data = {
        'postId': idPublicacion,
        'userId': uid,
        'username': userData['username'] as String? ?? 'usuario',
        'userPhotoUrl': userData['photoUrl'] as String?,
        'text': texto.trim(),
        'createdAt': FieldValue.serverTimestamp(),
      };

      final batch = _firestore.batch();
      batch.set(docRef, data);
      batch.set(postRef, {'commentsCount': FieldValue.increment(1)},
          SetOptions(merge: true));
      await batch.commit();

      return ComentarioModel(
        id: docRef.id,
        idUsuario: uid,
        nombreUsuario: userData['username'] as String? ?? 'usuario',
        urlFotoUsuario: userData['photoUrl'] as String?,
        texto: texto.trim(),
        fechaCreacion: DateTime.now(),
      );
    } catch (e) {
      if (e is AuthException) rethrow;
      throw const ServerException();
    }
  }

  @override
  Future<void> editarComentario({
    required String idComentario,
    required String texto,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    final ref = _comments.doc(idComentario);
    final snap = await _getDocPreferCache(ref);
    if (snap == null || !snap.exists) throw const NotFoundException();

    final ownerId = snap.data()?['userId'] as String?;
    if (ownerId != uid) throw const AuthException('No tienes permiso');

    await ref.set({
      'text': texto.trim(),
      'editedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  @override
  Future<void> eliminarComentario({
    required String idComentario,
    required String idPublicacion,
  }) async {
    final uid = _uid;
    if (uid == null) throw const AuthException('No autenticado');

    final ref = _comments.doc(idComentario);
    final snap = await _getDocPreferCache(ref);
    if (snap == null || !snap.exists) throw const NotFoundException();

    final ownerId = snap.data()?['userId'] as String?;
    if (ownerId != uid) throw const AuthException('No tienes permiso');

    final batch = _firestore.batch();
    batch.delete(ref);
    batch.set(
      _publicaciones.doc(idPublicacion),
      {'commentsCount': FieldValue.increment(-1)},
      SetOptions(merge: true),
    );
    await batch.commit();
  }
}