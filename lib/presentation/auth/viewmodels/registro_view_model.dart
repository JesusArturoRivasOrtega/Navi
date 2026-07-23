import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../providers/auth_provider.dart' show authNotifierProvider;

final registroViewModelProvider =
    ChangeNotifierProvider.autoDispose<RegistroViewModel>((ref) {
  return RegistroViewModel();
});

class RegistroViewModel extends ChangeNotifier {
  final formKey = GlobalKey<FormState>();
  final fullNameCtrl = TextEditingController();
  final usernameCtrl = TextEditingController();
  final emailCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmPasswordCtrl = TextEditingController();

  Future<void> handleRegister(BuildContext context, WidgetRef ref) async {
    if (!formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();

    await ref.read(authNotifierProvider.notifier).registro(
          correo: emailCtrl.text.trim(),
          contrasena: passwordCtrl.text,
          nombreCompleto: fullNameCtrl.text.trim(),
          nombreUsuario: usernameCtrl.text.trim(),
        );
  }

  @override
  void dispose() {
    fullNameCtrl.dispose();
    usernameCtrl.dispose();
    emailCtrl.dispose();
    passwordCtrl.dispose();
    confirmPasswordCtrl.dispose();
    super.dispose();
  }
}
