import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_text_field.dart';
import '../providers/auth_provider.dart' show AuthState, authNotifierProvider;
import 'viewmodels/registro_view_model.dart';

class RegistroPage extends ConsumerWidget {
  const RegistroPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final viewModel = ref.watch(registroViewModelProvider);

    ref.listen<AuthState>(authNotifierProvider, (prev, next) {
      if (next.mensajeError != null &&
          next.mensajeError != prev?.mensajeError) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(next.mensajeError!),
            backgroundColor: AppColors.error,
          ),
        );
      }
    });

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => context.pop(),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.space2XL,
          ),
          child: Form(
            key: viewModel.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Crear\ncuenta', style: AppTextStyles.display),
                const SizedBox(height: AppDimensions.spaceSM),
                Text(
                  'Únete a la comunidad de exploradores de México',
                  style: AppTextStyles.bodySM,
                ),
                const SizedBox(height: AppDimensions.space3XL),
                NaviTextField(
                  controller: viewModel.fullNameCtrl,
                  label: AppStrings.fullName.toUpperCase(),
                  hint: 'María González',
                  validator: (v) => Validators.required(v, 'El nombre'),
                  textInputAction: TextInputAction.next,
                  prefix: const Icon(
                    Icons.person_outline_rounded,
                    size: AppDimensions.iconMD,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLG),
                NaviTextField(
                  controller: viewModel.usernameCtrl,
                  label: AppStrings.username.toUpperCase(),
                  hint: 'maria_viajera',
                  validator: Validators.username,
                  textInputAction: TextInputAction.next,
                  prefix: const Icon(
                    Icons.alternate_email_rounded,
                    size: AppDimensions.iconMD,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLG),
                NaviTextField(
                  controller: viewModel.emailCtrl,
                  label: AppStrings.email.toUpperCase(),
                  hint: 'correo@ejemplo.com',
                  keyboardType: TextInputType.emailAddress,
                  validator: Validators.email,
                  textInputAction: TextInputAction.next,
                  prefix: const Icon(
                    Icons.mail_outline_rounded,
                    size: AppDimensions.iconMD,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLG),
                NaviTextField(
                  controller: viewModel.passwordCtrl,
                  label: AppStrings.password.toUpperCase(),
                  hint: '••••••••',
                  obscureText: true,
                  validator: Validators.password,
                  textInputAction: TextInputAction.next,
                  prefix: const Icon(
                    Icons.lock_outline_rounded,
                    size: AppDimensions.iconMD,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceLG),
                NaviTextField(
                  controller: viewModel.confirmPasswordCtrl,
                  label: AppStrings.confirmPassword.toUpperCase(),
                  hint: '••••••••',
                  obscureText: true,
                  validator: (v) => Validators.confirmPassword(
                      v, viewModel.passwordCtrl.text),
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) =>
                      viewModel.handleRegister(context, ref),
                  prefix: const Icon(
                    Icons.lock_outline_rounded,
                    size: AppDimensions.iconMD,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppDimensions.space3XL),
                NaviButton(
                  label: AppStrings.register,
                  onPressed: () => viewModel.handleRegister(context, ref),
                  isLoading: authState.estaCargando,
                ),
                const SizedBox(height: AppDimensions.spaceLG),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceLG,
                  ),
                  child: Text(
                    'Al registrarte aceptas nuestros Términos de Servicio y Política de Privacidad.',
                    style: AppTextStyles.caption,
                    textAlign: TextAlign.center,
                  ),
                ),
                const SizedBox(height: AppDimensions.space2XL),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppStrings.hasAccount, style: AppTextStyles.body),
                    GestureDetector(
                      onTap: () => context.pop(),
                      child: Text(
                        AppStrings.signIn,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppDimensions.space3XL),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
