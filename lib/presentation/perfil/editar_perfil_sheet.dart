import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_text_field.dart';
import '../../domain/entities/perfil_entity.dart';
import '../providers/otros_providers.dart'
    show EditarPerfilState, editarPerfilNotifierProvider;
import 'viewmodels/editar_perfil_view_model.dart';

class EditarPerfilSheet extends ConsumerWidget {
  final PerfilEntity profile;

  const EditarPerfilSheet({
    super.key,
    required this.profile,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final editState = ref.watch(editarPerfilNotifierProvider);
    final viewModel = ref.watch(editarPerfilViewModelProvider(profile));
    final existingBytes = Base64ImageHelper.tryDecode(profile.urlFoto);

    final ImageProvider<Object>? avatarProvider = viewModel.pickedImage != null
        ? FileImage(viewModel.pickedImage!) as ImageProvider<Object>
        : (existingBytes != null
            ? MemoryImage(existingBytes) as ImageProvider<Object>
            : null);

    ref.listen<EditarPerfilState>(
      editarPerfilNotifierProvider,
      (prev, next) {
        if (next.exitoso && !(prev?.exitoso ?? false)) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Perfil actualizado correctamente'),
              backgroundColor: AppColors.primary,
            ),
          );
          ref.read(editarPerfilNotifierProvider.notifier).reiniciar();
        }

        if (next.mensajeError != null &&
            next.mensajeError != prev?.mensajeError) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(next.mensajeError!),
              backgroundColor: AppColors.error,
            ),
          );
        }
      },
    );

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.sheetRadius),
        ),
      ),
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: viewModel.formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      AppStrings.editarPerfil,
                      style: AppTextStyles.h4,
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        AppStrings.cancelar,
                        style: AppTextStyles.labelLG.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              const SizedBox(height: AppDimensions.space2XL),
              Center(
                child: Stack(
                  children: [
                    GestureDetector(
                      onTap: viewModel.pickImage,
                      child: CircleAvatar(
                        radius: AppDimensions.avatarLG / 2,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: avatarProvider,
                        child: avatarProvider == null
                            ? Text(
                                profile.nombreCompleto.isNotEmpty
                                    ? profile.nombreCompleto[0].toUpperCase()
                                    : '?',
                                style: AppTextStyles.h1.copyWith(
                                  color: AppColors.primary,
                                ),
                              )
                            : null,
                      ),
                    ),
                    if (editState.subiendoFoto)
                      Positioned.fill(
                        child: Container(
                          decoration: const BoxDecoration(
                            color: Colors.black38,
                            shape: BoxShape.circle,
                          ),
                          child: const Center(
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation(
                                Colors.white,
                              ),
                            ),
                          ),
                        ),
                      ),
                    Positioned(
                      right: 0,
                      bottom: 0,
                      child: GestureDetector(
                        onTap: viewModel.pickImage,
                        child: Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: AppColors.primary,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white,
                              width: 2,
                            ),
                          ),
                          child: const Icon(
                            Icons.camera_alt_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppDimensions.space2XL),
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                ),
                child: Column(
                  children: [
                    NaviTextField(
                      controller: viewModel.fullNameCtrl,
                      label: AppStrings.nombreCompleto,
                      hint: 'María González',
                      validator: (v) => Validators.required(v, 'El nombre'),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: AppDimensions.spaceLG),
                    NaviTextField(
                      controller: viewModel.usernameCtrl,
                      label: AppStrings.nombreUsuario,
                      hint: 'maria_viajera',
                      validator: Validators.username,
                      textInputAction: TextInputAction.next,
                      prefix: const Padding(
                        padding: EdgeInsets.only(
                          left: AppDimensions.spaceMD,
                          right: 4,
                        ),
                        child: Text(
                          '@',
                          style: TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: AppDimensions.spaceLG),
                    NaviTextField(
                      controller: viewModel.bioCtrl,
                      label: AppStrings.bio,
                      hint: 'Cuéntanos sobre ti...',
                      maxLines: 3,
                      maxLength: 150,
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: AppDimensions.space2XL),
                    NaviButton(
                      label: AppStrings.guardarCambios,
                      onPressed: () => viewModel.handleSave(context, ref),
                      isLoading: editState.estaCargando,
                    ),
                    const SizedBox(height: AppDimensions.spaceLG),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
