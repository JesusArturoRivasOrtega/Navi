import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/todos_models.dart';
import '../../../data/sources/perfil_datasource.dart';
import 'legacy_pages_view_models.dart';

final perfilUsuarioViewModelProvider =
    ChangeNotifierProvider.autoDispose.family<PerfilUsuarioViewModel, String>(
  (ref, idUsuario) {
    return PerfilUsuarioViewModel(
      dataSource: ref.read(legacyPerfilDataSourceProvider),
      idUsuario: idUsuario,
      myUid: FirebaseAuth.instance.currentUser?.uid,
    );
  },
);

class PerfilUsuarioViewModel extends ChangeNotifier {
  PerfilUsuarioViewModel({
    required this.dataSource,
    required this.idUsuario,
    required this.myUid,
  }) {
    load();
  }

  final PerfilDataSourceImpl dataSource;
  final String idUsuario;
  final String? myUid;

  PerfilModel? _perfil;
  bool _loading = true;
  bool _isFollowing = false;
  bool _loadingFollow = false;
  bool _disposed = false;

  PerfilModel? get perfil => _perfil;
  bool get loading => _loading;
  bool get isFollowing => _isFollowing;
  bool get loadingFollow => _loadingFollow;
  bool get isMyProfile => myUid == idUsuario;

  Future<void> load() async {
    try {
      final perfil = await dataSource.obtenerPerfilPorId(idUsuario);
      final isFollowing = await dataSource.estaSiguiendo(idUsuario);

      if (_disposed) return;

      _perfil = perfil;
      _isFollowing = isFollowing;
      _loading = false;
      notifyListeners();
    } catch (_) {
      if (_disposed) return;
      _loading = false;
      notifyListeners();
    }
  }

  Future<void> toggleFollow(BuildContext context) async {
    if (_perfil == null) return;

    _loadingFollow = true;
    notifyListeners();

    try {
      if (_isFollowing) {
        await dataSource.dejarDeSeguir(_perfil!.id);
      } else {
        await dataSource.seguirUsuario(_perfil!.id);
      }
      await load();
    } catch (_) {
      if (!_disposed && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo actualizar el seguimiento'),
          ),
        );
      }
    } finally {
      if (!_disposed) {
        _loadingFollow = false;
        notifyListeners();
      }
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
