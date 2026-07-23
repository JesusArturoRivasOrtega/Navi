import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_text_field.dart';
import '../providers/auth_provider.dart' show usuarioActualProvider;
import '../providers/mapa_provider.dart' show lugaresDisponiblesStreamProvider;
import 'viewmodels/crear_publicacion_view_model.dart';

class CrearPublicacionSheet extends ConsumerWidget {
  const CrearPublicacionSheet({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(usuarioActualProvider);
    final viewModel = ref.watch(crearPublicacionViewModelProvider);

    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.sheetRadius),
        ),
      ),
      child: Column(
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
              vertical: AppDimensions.spaceXS,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Nueva publicación', style: AppTextStyles.h4),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(AppDimensions.spaceLG),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      CircleAvatar(
                        radius: 20,
                        backgroundColor: AppColors.primaryLight,
                        child: Text(
                          user?.nombreCompleto.isNotEmpty == true
                              ? user!.nombreCompleto[0].toUpperCase()
                              : '?',
                          style: AppTextStyles.labelLG
                              .copyWith(color: AppColors.primary),
                        ),
                      ),
                      const SizedBox(width: AppDimensions.spaceMD),
                      Text(
                        user?.nombreUsuario ?? '@usuario',
                        style: AppTextStyles.labelLG,
                      ),
                    ],
                  ),
                  const SizedBox(height: AppDimensions.spaceLG),
                  _buildImageSection(context, viewModel),
                  const SizedBox(height: AppDimensions.spaceLG),
                  _buildPlaceSelector(ref, viewModel),
                  const SizedBox(height: AppDimensions.spaceLG),
                  NaviTextField(
                    controller: viewModel.captionCtrl,
                    label: 'DESCRIPCIÓN',
                    hint: 'Escribe algo sobre tu visita...',
                    maxLines: 3,
                    maxLength: 500,
                  ),
                  const SizedBox(height: AppDimensions.spaceLG),
                  NaviTextField(
                    controller: viewModel.hashtagsCtrl,
                    label: 'HASHTAGS',
                    hint: '#México #Turismo #Viajes',
                  ),
                  const SizedBox(height: AppDimensions.space2XL),
                  NaviButton(
                    label: 'Publicar',
                    icon: Icons.send_rounded,
                    onPressed: () => viewModel.handleSubmit(context),
                    isLoading: viewModel.isSubmitting,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImageSection(
    BuildContext context,
    CrearPublicacionViewModel viewModel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('FOTO *', style: AppTextStyles.label),
        const SizedBox(height: AppDimensions.spaceXS),
        GestureDetector(
          onTap: () => viewModel.showImageSourcePicker(context),
          child: viewModel.selectedImage != null
              ? Stack(
                  children: [
                    ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusMD),
                      child: Image.file(
                        viewModel.selectedImage!,
                        height: 250,
                        width: double.infinity,
                        fit: BoxFit.cover,
                      ),
                    ),
                    Positioned(
                      top: AppDimensions.spaceSM,
                      right: AppDimensions.spaceSM,
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.black54,
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                        ),
                        child: const Icon(
                          Icons.edit_rounded,
                          color: Colors.white,
                          size: 18,
                        ),
                      ),
                    ),
                  ],
                )
              : Container(
                  height: 200,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGrey,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 56,
                        height: 56,
                        decoration: const BoxDecoration(
                          color: AppColors.primaryLight,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.add_a_photo_rounded,
                          color: AppColors.primary,
                          size: 28,
                        ),
                      ),
                      const SizedBox(height: AppDimensions.spaceMD),
                      Text(
                        'Toca para seleccionar imagen',
                        style: AppTextStyles.bodySM.copyWith(
                          color: AppColors.textSecondary,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      Text('Galería o cámara', style: AppTextStyles.caption),
                    ],
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildPlaceSelector(
    WidgetRef ref,
    CrearPublicacionViewModel viewModel,
  ) {
    final placesAsync = ref.watch(lugaresDisponiblesStreamProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('LUGAR TURÍSTICO *', style: AppTextStyles.label),
        const SizedBox(height: AppDimensions.spaceXS),
        if (viewModel.selectedPlace != null && !viewModel.showPlaceSearch)
          GestureDetector(
            onTap: viewModel.openPlaceSearch,
            child: Container(
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.location_on_rounded,
                    color: AppColors.primary,
                    size: 20,
                  ),
                  const SizedBox(width: AppDimensions.spaceSM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          viewModel.selectedPlace!.nombre,
                          style: AppTextStyles.labelLG,
                        ),
                        Text(
                          viewModel.selectedPlace!.categoria,
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.edit_outlined,
                    color: AppColors.primary,
                    size: 18,
                  ),
                ],
              ),
            ),
          )
        else
          Column(
            children: [
              Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceGrey,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                  border: Border.all(color: AppColors.border),
                ),
                child: TextField(
                  controller: viewModel.searchCtrl,
                  onChanged: viewModel.updateSearchQuery,
                  style: AppTextStyles.body,
                  decoration: const InputDecoration(
                    hintText: 'Buscar lugar turístico...',
                    prefixIcon: Icon(
                      Icons.search_rounded,
                      color: AppColors.textTertiary,
                      size: 20,
                    ),
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                    contentPadding: EdgeInsets.symmetric(
                      horizontal: AppDimensions.spaceLG,
                      vertical: AppDimensions.spaceMD,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              placesAsync.when(
                loading: () => const Padding(
                  padding: EdgeInsets.all(AppDimensions.spaceLG),
                  child: Center(
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.primary),
                    ),
                  ),
                ),
                error: (error, _) => Container(
                  padding: const EdgeInsets.all(AppDimensions.spaceLG),
                  decoration: BoxDecoration(
                    color: AppColors.surfaceGrey,
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
                    border: Border.all(color: AppColors.borderLight),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.wifi_off_rounded,
                        color: AppColors.textTertiary,
                        size: 32,
                      ),
                      const SizedBox(height: AppDimensions.spaceSM),
                      Text(
                        'No se pudieron cargar los lugares',
                        style: AppTextStyles.bodySM,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimensions.spaceSM),
                      TextButton.icon(
                        onPressed: () =>
                            ref.refresh(lugaresDisponiblesStreamProvider),
                        icon: const Icon(Icons.refresh_rounded, size: 16),
                        label: const Text('Reintentar'),
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
                data: (places) {
                  final filtered = viewModel.filteredPlaces(places);

                  if (filtered.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.all(AppDimensions.spaceLG),
                      child: Text(
                        viewModel.searchQuery.isEmpty
                            ? 'No hay lugares registrados'
                            : 'No se encontraron lugares',
                        style: AppTextStyles.bodySM,
                      ),
                    );
                  }

                  return Container(
                    constraints: const BoxConstraints(maxHeight: 220),
                    decoration: BoxDecoration(
                      color: AppColors.background,
                      borderRadius: BorderRadius.circular(
                        AppDimensions.radiusSM,
                      ),
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (_, i) {
                        final place = filtered[i];
                        return ListTile(
                          dense: true,
                          leading: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: AppColors.categoryColor(place.categoria),
                              shape: BoxShape.circle,
                            ),
                          ),
                          title: Text(
                            place.nombre,
                            style: AppTextStyles.labelLG,
                          ),
                          subtitle: Text(
                            place.categoria,
                            style: AppTextStyles.caption,
                          ),
                          onTap: () => viewModel.selectPlace(place),
                        );
                      },
                    ),
                  );
                },
              ),
            ],
          ),
      ],
    );
  }
}
