import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../../core/errors/exceptions.dart';
import '../../core/utils/base64_image_helper.dart';
import '../models/todos_models.dart';

abstract class PerfilDataSource {
  Stream<PerfilModel?> observarPerfilActual();
  Stream<PerfilModel?> observarPerfilPorId(String idUsuario);
  Future<PerfilModel> obtenerPerfilPorId(String idUsuario);
  Future<PerfilModel> actualizarPerfil({
    required String idUsuario,
    required String nombreCompleto,
    required String nombreUsuario,
    required String? biografia,
  });
  Future<String> subirFotoPerfil({
    required String idUsuario,
    required File archivoImagen,
  });
  Future<bool> estaSiguiendo(String idUsuario);
  Future<void> seguirUsuario(String idUsuario);
  Future<void> dejarDeSeguir(String idUsuario);
  Future<List<PerfilModel>> obtenerSeguidores(String idUsuario);
  Future<List<PerfilModel>> obtenerSiguiendo(String idUsuario);
}

class PerfilDataSourceImpl implements PerfilDataSource {
  final FirebaseFirestore _firestore;
  final FirebaseAuth _auth;

  const PerfilDataSourceImpl({
    required FirebaseFirestore firestore,
    required FirebaseAuth auth,
  })  : _firestore = firestore,
        _auth = auth;

  DocumentReference<Map<String, dynamic>> _docUsuario(String uid) =>
      _firestore.collection('users').doc(uid);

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

  @override
  Stream<PerfilModel?> observarPerfilActual() {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return Stream.value(null);
    return _docUsuario(uid)
        .snapshots()
        .map((s) => s.exists ? PerfilModel.fromFirestore(s) : null);
  }

  @override
  Stream<PerfilModel?> observarPerfilPorId(String idUsuario) {
    return _docUsuario(idUsuario)
        .snapshots()
        .map((s) => s.exists ? PerfilModel.fromFirestore(s) : null);
  }

  @override
  Future<PerfilModel> obtenerPerfilPorId(String idUsuario) async {
    try {
      final doc = await _getDocPreferCache(_docUsuario(idUsuario));
      if (doc == null || !doc.exists) {
        throw const NotFoundException('Perfil no encontrado');
      }
      return PerfilModel.fromFirestore(doc);
    } on NotFoundException {
      rethrow;
    } catch (_) {
      throw const ServerException();
    }
  }

  @override
  Future<PerfilModel> actualizarPerfil({
    required String idUsuario,
    required String nombreCompleto,
    required String nombreUsuario,
    required String? biografia,
  }) async {
    try {
      final usernameNormalizado = nombreUsuario.trim().toLowerCase();
      final existente = await _getQueryPreferCache(
        _firestore
            .collection('users')
            .where('username', isEqualTo: usernameNormalizado)
            .limit(1),
      );

      if (existente != null && existente.docs.any((d) => d.id != idUsuario)) {
        throw const AuthException('El nombre de usuario ya esta en uso');
      }

      final updates = PerfilModel(
        id: idUsuario,
        correo: '',
        nombreCompleto: nombreCompleto,
        nombreUsuario: nombreUsuario,
        fechaCreacion: DateTime.now(),
      ).toUpdateMap(
        nombreCompleto: nombreCompleto.trim(),
        nombreUsuario: usernameNormalizado,
        biografia: biografia?.trim(),
      );

      await _docUsuario(idUsuario).set(updates, SetOptions(merge: true));
      await _auth.currentUser?.updateDisplayName(nombreCompleto.trim());

      final updated = await _getDocPreferCache(_docUsuario(idUsuario));
      if (updated == null || !updated.exists) {
        throw const NotFoundException('Perfil no encontrado');
      }
      return PerfilModel.fromFirestore(updated);
    } on AuthException {
      rethrow;
    } on NotFoundException {
      rethrow;
    } catch (_) {
      throw const ServerException();
    }
  }

  @override
  Future<String> subirFotoPerfil({
    required String idUsuario,
    required File archivoImagen,
  }) async {
    try {
      final base64 = await Base64ImageHelper.fileToBase64(archivoImagen);
      await _docUsuario(idUsuario).set({
        'photoUrl': base64,
        'updatedAt': FieldValue.serverTimestamp(),
      }, SetOptions(merge: true));
      return base64;
    } catch (_) {
      throw const StorageException('No se pudo subir la foto de perfil');
    }
  }

  @override
  Future<bool> estaSiguiendo(String idUsuario) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) return false;
    try {
      final doc = await _docUsuario(uid).get();
      final following = List<String>.from(doc.data()?['followingIds'] ?? []);
      return following.contains(idUsuario);
    } catch (_) {
      final doc = await _getDocPreferCache(_docUsuario(uid));
      final following = List<String>.from(doc?.data()?['followingIds'] ?? []);
      return following.contains(idUsuario);
    }
  }

  @override
  Future<void> seguirUsuario(String idUsuario) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('No autenticado');
    if (uid == idUsuario) return;


    try {
      final batch = _firestore.batch();

      batch.set(
        _docUsuario(uid),
        {
          'followingIds': FieldValue.arrayUnion([idUsuario]),
          'followingCount': FieldValue.increment(1),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        _docUsuario(idUsuario),
        {
          'followersIds': FieldValue.arrayUnion([uid]),
          'followersCount': FieldValue.increment(1),
        },
        SetOptions(merge: true),
      );

      await batch.commit();
    } catch (e) {
      throw AuthException('Error al seguir usuario: $e');
    }
  }

  @override
  Future<void> dejarDeSeguir(String idUsuario) async {
    final uid = _auth.currentUser?.uid;
    if (uid == null) throw const AuthException('No autenticado');
    if (uid == idUsuario) return;

    try {
      final batch = _firestore.batch();

      batch.set(
        _docUsuario(uid),
        {
          'followingIds': FieldValue.arrayRemove([idUsuario]),
          'followingCount': FieldValue.increment(-1),
          'updatedAt': FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );

      batch.set(
        _docUsuario(idUsuario),
        {
          'followersIds': FieldValue.arrayRemove([uid]),
          'followersCount': FieldValue.increment(-1),
        },
        SetOptions(merge: true),
      );

      await batch.commit();
    } catch (e) {
      throw AuthException('Error al dejar de seguir: $e');
    }
  }

  Future<List<PerfilModel>> _obtenerPerfilesPorIds(List<String> ids) async {
    if (ids.isEmpty) return [];
    final resultados = <PerfilModel>[];
    const chunkSize = 10;
    for (int i = 0; i < ids.length; i += chunkSize) {
      final chunk = ids.sublist(
        i,
        i + chunkSize > ids.length ? ids.length : i + chunkSize,
      );
      final snap = await _getQueryPreferCache(
        _firestore
            .collection('users')
            .where(FieldPath.documentId, whereIn: chunk),
      );
      if (snap != null) {
        resultados.addAll(snap.docs.map(PerfilModel.fromFirestore));
      }
    }
    resultados.sort(
          (a, b) =>
          a.nombreUsuario.toLowerCase().compareTo(b.nombreUsuario.toLowerCase()),
    );
    return resultados;
  }

  @override
  Future<List<PerfilModel>> obtenerSeguidores(String idUsuario) async {
    try {
      final doc = await _getDocPreferCache(_docUsuario(idUsuario));
      if (doc == null || !doc.exists) {
        throw const NotFoundException('Perfil no encontrado');
      }
      final ids = List<String>.from(doc.data()?['followersIds'] ?? []);
      return _obtenerPerfilesPorIds(ids);
    } on NotFoundException {
      rethrow;
    } catch (_) {
      throw const ServerException('No se pudieron cargar los seguidores');
    }
  }

  @override
  Future<List<PerfilModel>> obtenerSiguiendo(String idUsuario) async {
    try {
      final doc = await _getDocPreferCache(_docUsuario(idUsuario));
      if (doc == null || !doc.exists) {
        throw const NotFoundException('Perfil no encontrado');
      }
      final ids = List<String>.from(doc.data()?['followingIds'] ?? []);
      return _obtenerPerfilesPorIds(ids);
    } on NotFoundException {
      rethrow;
    } catch (_) {
      throw const ServerException('No se pudo cargar la lista de seguidos');
    }
  }
}