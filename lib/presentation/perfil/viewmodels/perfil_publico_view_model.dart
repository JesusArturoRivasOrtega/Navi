import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/otros_providers.dart'
    show dejarDeSeguirProvider, estaSiguiendoProvider, seguirUsuarioProvider;

final perfilPublicoViewModelProvider = ChangeNotifierProvider.autoDispose
    .family<PerfilPublicoViewModel, String>((ref, userId) {
  return PerfilPublicoViewModel(userId);
});

class PerfilPublicoViewModel extends ChangeNotifier {
  PerfilPublicoViewModel(this.userId);

  final String userId;
  bool _siguiendo = false;
  bool _cargandoFollow = false;
  bool _initialized = false;
  bool _disposed = false;

  bool get siguiendo => _siguiendo;
  bool get cargandoFollow => _cargandoFollow;

  Future<void> ensureInitialized(WidgetRef ref) async {
    if (_initialized) return;
    _initialized = true;

    final value = await ref.read(estaSiguiendoProvider).call(userId);
    if (_disposed) return;

    _siguiendo = value;
    _notifySafely();
  }

  Future<void> toggleFollow(BuildContext context, WidgetRef ref) async {
    if (_cargandoFollow) return;

    _cargandoFollow = true;
    _notifySafely();

    final eraFollowing = _siguiendo;
    final resultado = eraFollowing
        ? await ref.read(dejarDeSeguirProvider).call(userId)
        : await ref.read(seguirUsuarioProvider).call(userId);

    if (_disposed) return;

    resultado.fold(
      (_) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('No se pudo actualizar el seguimiento'),
            ),
          );
        }
        _cargandoFollow = false;
        _notifySafely();
      },
      (_) {
        _siguiendo = !eraFollowing;
        _cargandoFollow = false;
        _notifySafely();
      },
    );
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
