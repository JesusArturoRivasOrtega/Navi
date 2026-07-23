import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_logo.dart';
import '../../core/widgets/navi_text_field.dart';
import '../providers/auth_provider.dart' show AuthState, authNotifierProvider;
import '../../router/app_router.dart';
import 'viewmodels/login_view_model.dart';

class LoginPage extends ConsumerWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);
    final viewModel = ref.watch(loginViewModelProvider);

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
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.space2XL,
            vertical: AppDimensions.space3XL,
          ),
          child: Form(
            key: viewModel.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: AppDimensions.space5XL),
                _buildHeader(),
                const SizedBox(height: AppDimensions.space5XL),
                Text('Bienvenido de\nvuelta', style: AppTextStyles.display),
                const SizedBox(height: AppDimensions.spaceSM),
                Text(
                  'Inicia sesión para continuar explorando México',
                  style: AppTextStyles.bodySM,
                ),
                const SizedBox(height: AppDimensions.space3XL),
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
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => viewModel.handleLogin(context, ref),
                  prefix: const Icon(
                    Icons.lock_outline_rounded,
                    size: AppDimensions.iconMD,
                    color: AppColors.textTertiary,
                  ),
                ),
                const SizedBox(height: AppDimensions.space2XL),
                NaviButton(
                  label: AppStrings.login,
                  onPressed: () => viewModel.handleLogin(context, ref),
                  isLoading: authState.estaCargando,
                ),
                const SizedBox(height: AppDimensions.space2XL),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(AppStrings.noAccount, style: AppTextStyles.body),
                    GestureDetector(
                      onTap: () => context.push(Rutas.registro),
                      child: Text(
                        AppStrings.signUp,
                        style: AppTextStyles.body.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      children: [
        const NaviLogo(size: 48),
        const SizedBox(width: AppDimensions.spaceMD),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.appName,
              style: AppTextStyles.h3.copyWith(color: AppColors.primary),
            ),
            Text(
              AppStrings.appTagline,
              style: AppTextStyles.caption.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
          ],
        ),
      ],
    );
  }
}
