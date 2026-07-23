import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../domain/entities/perfil_entity.dart';
import '../../../domain/entities/publicacion_entity.dart';
import '../../providers/auth_provider.dart';

final buscarUsuariosProvider =
    FutureProvider.family<List<PerfilEntity>, String>((ref, query) async {
  if (query.trim().length < 2) return [];
  final firestore = ref.read(firestoreProvider);
  final q = query.trim().toLowerCase();
  try {
    final snap = await firestore
        .collection('users')
        .where('username', isGreaterThanOrEqualTo: q)
        .where('username', isLessThan: '$q\uf8ff')
        .limit(10)
        .get();
    return snap.docs.map((doc) {
      final d = doc.data();
      return PerfilEntity(
        id: doc.id,
        correo: d['email'] as String? ?? '',
        nombreCompleto: d['fullName'] as String? ?? '',
        nombreUsuario: d['username'] as String? ?? '',
        urlFoto: d['photoUrl'] as String?,
        biografia: d['bio'] as String?,
        totalFotos: d['photosCount'] as int? ?? 0,
        totalSeguidores: d['followersCount'] as int? ?? 0,
        totalSiguiendo: d['followingCount'] as int? ?? 0,
        totalLikes: d['likesCount'] as int? ?? 0,
        fechaCreacion:
            (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    }).toList();
  } catch (_) {
    return [];
  }
});

final buscarPublicacionesProvider =
    FutureProvider.family<List<PublicacionEntity>, String>((ref, query) async {
  if (query.trim().length < 2) return [];
  final firestore = ref.read(firestoreProvider);
  final auth = ref.read(firebaseAuthProvider);
  final uid = auth.currentUser?.uid;
  final q = query.trim();
  try {
    final snap = await firestore
        .collection('posts')
        .where('placeName', isGreaterThanOrEqualTo: q)
        .where('placeName', isLessThan: '$q\uf8ff')
        .limit(10)
        .get();
    return snap.docs.map((doc) {
      final d = doc.data();
      final likeDe = List<String>.from(d['likedBy'] ?? []);
      final guardadaPor = List<String>.from(d['savedBy'] ?? []);
      return PublicacionEntity(
        id: doc.id,
        idUsuario: d['userId'] as String? ?? '',
        nombreUsuario: d['username'] as String? ?? '',
        urlFotoUsuario: d['userPhotoUrl'] as String?,
        idLugar: d['placeId'] as String? ?? '',
        nombreLugar: d['placeName'] as String? ?? '',
        categoriaLugar: d['placeCategory'] as String?,
        urlImagen: d['imageUrl'] as String? ?? '',
        descripcion: d['caption'] as String?,
        etiquetas: List<String>.from(d['hashtags'] ?? []),
        totalLikes: d['likesCount'] as int? ?? 0,
        totalComentarios: d['commentsCount'] as int? ?? 0,
        meGustaAlUsuario: uid != null && likeDe.contains(uid),
        guardadaPorUsuario: uid != null && guardadaPor.contains(uid),
        fechaCreacion:
            (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    }).toList();
  } catch (_) {
    return [];
  }
});

final searchViewModelProvider =
    ChangeNotifierProvider.autoDispose<SearchViewModel>((ref) {
  return SearchViewModel();
});

class SearchViewModel extends ChangeNotifier {
  final ctrl = TextEditingController();
  String _query = '';
  bool _disposed = false;

  String get query => _query;

  void onChanged(String value) {
    _query = value.trim();
    _notifySafely();
  }

  void clear() {
    ctrl.clear();
    _query = '';
    _notifySafely();
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    ctrl.dispose();
    super.dispose();
  }
}
