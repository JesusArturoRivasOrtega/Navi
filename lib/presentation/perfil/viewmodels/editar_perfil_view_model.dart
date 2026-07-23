import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../domain/entities/perfil_entity.dart';
import '../../providers/auth_provider.dart' show usuarioActualProvider;
import '../../providers/otros_providers.dart' show editarPerfilNotifierProvider;

final editarPerfilViewModelProvider = ChangeNotifierProvider.autoDispose
    .family<EditarPerfilViewModel, PerfilEntity>((ref, profile) {
  return EditarPerfilViewModel(profile);
});

class EditarPerfilViewModel extends ChangeNotifier {
  EditarPerfilViewModel(this.profile)
      : fullNameCtrl = TextEditingController(text: profile.nombreCompleto),
        usernameCtrl = TextEditingController(text: profile.nombreUsuario),
        bioCtrl = TextEditingController(text: profile.biografia ?? '');

  final PerfilEntity profile;
  final formKey = GlobalKey<FormState>();
  final TextEditingController fullNameCtrl;
  final TextEditingController usernameCtrl;
  final TextEditingController bioCtrl;
  final ImagePicker _picker = ImagePicker();

  File? _pickedImage;
  bool _disposed = false;

  File? get pickedImage => _pickedImage;

  Future<void> pickImage() async {
    final xFile = await _picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 80,
    );

    if (xFile == null) return;

    _pickedImage = File(xFile.path);
    _notifySafely();
  }

  Future<void> handleSave(BuildContext context, WidgetRef ref) async {
    if (!formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    final user = ref.read(usuarioActualProvider);
    if (user == null) return;

    final notifier = ref.read(editarPerfilNotifierProvider.notifier);

    if (_pickedImage != null) {
      final uploaded = await notifier.subirFoto(
        idUsuario: user.id,
        archivoImagen: _pickedImage!,
      );
      if (!uploaded) return;
    }

    await notifier.guardar(
      idUsuario: user.id,
      nombreCompleto: fullNameCtrl.text.trim(),
      nombreUsuario: usernameCtrl.text.trim(),
      biografia: bioCtrl.text.trim().isEmpty ? '' : bioCtrl.text.trim(),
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
    fullNameCtrl.dispose();
    usernameCtrl.dispose();
    bioCtrl.dispose();
    super.dispose();
  }
}
