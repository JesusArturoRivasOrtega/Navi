import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';

import '../../core/errors/exceptions.dart';
import '../../domain/repositories/otros_repositories.dart';
import '../models/lugar_model.dart';

abstract class AdminDataSource {
  Future<EstadisticasAdmin> obtenerEstadisticas();
  Stream<List<LugarModel>> observarTodosLosLugares();

  Future<LugarModel> agregarLugar({
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  });

  Future<LugarModel> actualizarLugar({
    required String idLugar,
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  });

  Future<void> eliminarLugar(String idLugar);
  Future<void> alternarActivoLugar(String idLugar, bool estaActivo);
  Future<void> alternarDestacadoLugar(String idLugar, bool esDestacado);
}

class AdminDataSourceImpl implements AdminDataSource {
  final FirebaseFirestore _firestore;

  const AdminDataSourceImpl({
    required FirebaseFirestore firestore,
  }) : _firestore = firestore;

  CollectionReference<Map<String, dynamic>> get _lugares =>
      _firestore.collection('places');

  CollectionReference<Map<String, dynamic>> get _usuarios =>
      _firestore.collection('users');

  CollectionReference<Map<String, dynamic>> get _publicaciones =>
      _firestore.collection('posts');

  CollectionReference<Map<String, dynamic>> get _visitasAnalytics =>
      _firestore.collection('analytics_place_visits');

  String _mesLabel(DateTime date) {
    final raw = DateFormat('MMM', 'es_MX').format(date);
    if (raw.isEmpty) return '';
    final limpio = raw.replaceAll('.', '');
    return limpio[0].toUpperCase() + limpio.substring(1);
  }

  List<DateTime> _ultimos6IniciosDeMes() {
    final ahora = DateTime.now();
    return List.generate(6, (i) {
      final d = DateTime(ahora.year, ahora.month - (5 - i), 1);
      return DateTime(d.year, d.month, 1);
    });
  }

  Future<QuerySnapshot<Map<String, dynamic>>?> _safeGetSnapshot(
    Query<Map<String, dynamic>> query,
  ) async {
    try {
      return await query.get();
    } catch (_) {
      try {
        return await query.get(const GetOptions(source: Source.cache));
      } catch (_) {
        return null;
      }
    }
  }

  Future<DocumentSnapshot<Map<String, dynamic>>?> _safeGetDoc(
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

  Future<int> _safeCountQuery(Query<Map<String, dynamic>> query) async {
    try {
      final result = await query.count().get();
      return result.count ?? 0;
    } catch (_) {
      final snapshot = await _safeGetSnapshot(query);
      return snapshot?.docs.length ?? 0;
    }
  }

  Future<int> _countInRange(
      CollectionReference<Map<String, dynamic>> collection,
      DateTime start,
      DateTime end,
      ) async {
    try {
      final query = collection
          .where(
        'createdAt',
        isGreaterThanOrEqualTo: Timestamp.fromDate(start),
      )
        .where(
      'createdAt',
      isLessThan: Timestamp.fromDate(end),
    );

      final result = await query.count().get();
      return result.count ?? 0;
    } catch (_) {
      final snapshot = await _safeGetSnapshot(
        collection
            .where(
          'createdAt',
          isGreaterThanOrEqualTo: Timestamp.fromDate(start),
        )
            .where(
          'createdAt',
          isLessThan: Timestamp.fromDate(end),
        ),
      );
      return snapshot?.docs.length ?? 0;
    }
  }

  @override
  Future<EstadisticasAdmin> obtenerEstadisticas() async {
    try {
      final ahora = DateTime.now();
      final hoy = DateTime(ahora.year, ahora.month, ahora.day);
      final manana = hoy.add(const Duration(days: 1));

      final results = await Future.wait([
        _safeCountQuery(_lugares.where('isActive', isEqualTo: true)),
        _safeCountQuery(_usuarios),
        _safeCountQuery(_publicaciones),
        _safeCountQuery(
          _publicaciones
              .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(hoy))
              .where('createdAt', isLessThan: Timestamp.fromDate(manana)),
        ),
        _safeGetSnapshot(_lugares.where('isActive', isEqualTo: true)),
        _safeCountQuery(
          _visitasAnalytics
              .where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(hoy))
              .where('createdAt', isLessThan: Timestamp.fromDate(manana)),
        ),
      ]);

      final lugaresActivos = results[0] as int;
      final totalUsuarios = results[1] as int;
      final totalPublicaciones = results[2] as int;
      final publicacionesHoy = results[3] as int;
      final docsLugares = results[4] as QuerySnapshot<Map<String, dynamic>>?;
      final visitasHoy = results[5] as int;

      double sumCalificacion = 0;
      int conteoCalificacion = 0;
      int totalVisitas = 0;

      for (final doc in docsLugares?.docs ?? const []) {
        final d = doc.data();
        final c = (d['rating'] as num?)?.toDouble() ?? 0;
        if (c > 0) {
          sumCalificacion += c;
          conteoCalificacion++;
        }
        totalVisitas += (d['visitsCount'] as num?)?.toInt() ?? 0;
      }

      final calificacionPromedio = conteoCalificacion > 0
          ? double.parse(
        (sumCalificacion / conteoCalificacion).toStringAsFixed(1),
      )
          : 0.0;

      final meses = _ultimos6IniciosDeMes();
      final visitasMensuales = <VisitaMensual>[];
      final publicacionesMensuales = <PublicacionMensual>[];

      for (final inicio in meses) {
        final fin = DateTime(inicio.year, inicio.month + 1, 1);

        final visitasMes = await _countInRange(_visitasAnalytics, inicio, fin);
        final publicacionesMes =
        await _countInRange(_publicaciones, inicio, fin);

        visitasMensuales.add(
          VisitaMensual(
            mes: _mesLabel(inicio),
            visitas: visitasMes,
          ),
        );

        publicacionesMensuales.add(
          PublicacionMensual(
            mes: _mesLabel(inicio),
            publicaciones: publicacionesMes,
          ),
        );
      }

      return EstadisticasAdmin(
        visitasHoy: visitasHoy,
        nuevasPublicaciones: publicacionesHoy,
        calificacionPromedio: calificacionPromedio,
        lugaresActivos: lugaresActivos,
        usuariosRegistrados: totalUsuarios,
        totalPublicaciones: totalPublicaciones,
        visitasTotales: totalVisitas,
        visitasMensuales: visitasMensuales,
        publicacionesMensuales: publicacionesMensuales,
      );
    } catch (_) {
      throw const ServerException('Error al obtener estadísticas');
    }
  }

  @override
  Stream<List<LugarModel>> observarTodosLosLugares() {
    return _lugares.orderBy('createdAt', descending: true).snapshots().map(
          (s) => s.docs.map(LugarModel.fromFirestore).toList(),
    );
  }

  @override
  Future<LugarModel> agregarLugar({
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  }) async {
    try {
      final ahora = DateTime.now();

      final nuevo = LugarModel(
        id: '',
        nombre: nombre.trim(),
        categoria: categoria,
        descripcion: descripcion.trim(),
        contextoHistorico: contextoHistorico?.trim(),
        urlImagen: urlImagen.trim(),
        latitud: latitud,
        longitud: longitud,
        direccion: direccion.trim(),
        horario: horario.trim(),
        fechaCreacion: ahora,
        fechaActualizacion: ahora,
      );

      final ref = await _lugares.add(nuevo.toFirestore());
      final creado = await _safeGetDoc(ref);
      if (creado == null || !creado.exists) {
        throw const ServerException('Error al agregar lugar');
      }
      return LugarModel.fromFirestore(creado);
    } catch (_) {
      throw const ServerException('Error al agregar lugar');
    }
  }

  @override
  Future<LugarModel> actualizarLugar({
    required String idLugar,
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  }) async {
    try {
      await _lugares.doc(idLugar).set({
        'name': nombre.trim(),
        'category': categoria,
        'description': descripcion.trim(),
        'historicalContext': contextoHistorico?.trim(),
        'imageUrl': urlImagen.trim(),
        'location': {
          'lat': latitud,
          'lng': longitud,
        },
        'address': direccion.trim(),
        'schedule': horario.trim(),
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));

      final actualizado = await _safeGetDoc(_lugares.doc(idLugar));
      if (actualizado == null || !actualizado.exists) {
        throw const ServerException('Error al actualizar lugar');
      }
      return LugarModel.fromFirestore(actualizado);
    } catch (_) {
      throw const ServerException('Error al actualizar lugar');
    }
  }

  @override
  Future<void> eliminarLugar(String idLugar) async {
    try {
      await _lugares.doc(idLugar).delete();
    } catch (_) {
      throw const ServerException('Error al eliminar lugar');
    }
  }

  @override
  Future<void> alternarActivoLugar(String idLugar, bool estaActivo) async {
    await _lugares.doc(idLugar).update({
      'isActive': estaActivo,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }

  @override
  Future<void> alternarDestacadoLugar(String idLugar, bool esDestacado) async {
    await _lugares.doc(idLugar).update({
      'isHighlighted': esDestacado,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
