import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_text_field.dart';
import '../../domain/entities/lugar_entity.dart';
import '../providers/mapa_provider.dart' show lugaresStreamProvider;
import '../providers/otros_providers.dart'
    show FormularioLugarState, formularioLugarNotifierProvider, lugaresAdminStreamProvider;
import 'viewmodels/lugar_form_view_model.dart';

class LugarFormWidget extends ConsumerWidget {
  final LugarEntity? existingPlace;
  final VoidCallback? onSuccess;

  const LugarFormWidget({
    super.key,
    this.existingPlace,
    this.onSuccess,
  });

  bool get isEditMode => existingPlace != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final formState = ref.watch(formularioLugarNotifierProvider);
    final viewModel = ref.watch(lugarFormViewModelProvider(existingPlace));

    ref.listen<FormularioLugarState>(
      formularioLugarNotifierProvider,
      (prev, next) {
        if (next.exitoso && !(prev?.exitoso ?? false)) {
          final msg = isEditMode
              ? 'Lugar actualizado correctamente'
              : 'Lugar agregado correctamente';
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(msg), backgroundColor: AppColors.primary),
          );
          ref.read(formularioLugarNotifierProvider.notifier).reiniciar();
          ref.invalidate(lugaresStreamProvider);
          ref.invalidate(lugaresAdminStreamProvider);
          onSuccess?.call();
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

    final existingBytes = Base64ImageHelper.tryDecode(viewModel.existingBase64);

    Widget imageWidget;
    if (viewModel.pickedImageFile != null) {
      imageWidget = Image.file(
        viewModel.pickedImageFile!,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
      );
    } else if (existingBytes != null) {
      imageWidget = Image.memory(
        existingBytes,
        height: 180,
        width: double.infinity,
        fit: BoxFit.cover,
        gaplessPlayback: true,
      );
    } else {
      imageWidget = Container(
        height: 180,
        width: double.infinity,
        color: AppColors.surfaceGrey,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            Text(
              'Toca para agregar imagen',
              style: AppTextStyles.bodySM.copyWith(
                color: AppColors.textTertiary,
              ),
            ),
          ],
        ),
      );
    }

    return Form(
      key: viewModel.formKey,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildImagePicker(context, viewModel, imageWidget, existingBytes),
            const SizedBox(height: AppDimensions.spaceLG),
            NaviTextField(
              controller: viewModel.nameCtrl,
              label: AppStrings.nombreDelLugar,
              hint: AppStrings.ejCatedral,
              validator: (v) => Validators.required(v, 'El nombre'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            Text(AppStrings.categoria, style: AppTextStyles.label),
            const SizedBox(height: AppDimensions.spaceXS),
            _CategoryDropdown(
              value: viewModel.selectedCategory,
              categories: LugarFormViewModel.categories,
              onChanged: (v) {
                if (v != null) {
                  viewModel.updateCategory(v);
                }
              },
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            NaviTextField(
              controller: viewModel.descriptionCtrl,
              label: AppStrings.descripcion,
              hint: AppStrings.descripcionPlaceholder,
              maxLines: 4,
              validator: (v) => Validators.required(v, 'La descripción'),
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            NaviTextField(
              controller: viewModel.historiaCtrl,
              label: AppStrings.historiaContexto,
              hint: AppStrings.historiaPlaceholder,
              maxLines: 4,
              textInputAction: TextInputAction.next,
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: NaviTextField(
                    controller: viewModel.addressCtrl,
                    label: AppStrings.direccion,
                    hint: 'Calle, número, colonia',
                    textInputAction: TextInputAction.next,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceMD),
                Expanded(
                  child: NaviTextField(
                    controller: viewModel.scheduleCtrl,
                    label: AppStrings.horario,
                    hint: 'Lun-Dom: 9:00 - 18:00',
                    textInputAction: TextInputAction.next,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            _buildMapCoordPicker(context, viewModel),
            const SizedBox(height: AppDimensions.space2XL),
            Row(
              children: [
                Expanded(
                  child: NaviButton(
                    label: AppStrings.cancelar,
                    variant: NaviButtonVariant.outline,
                    onPressed: () => Navigator.pop(context),
                    height: AppDimensions.buttonHeightSM,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceMD),
                Expanded(
                  flex: 2,
                  child: NaviButton(
                    label: isEditMode
                        ? AppStrings.guardarCambios
                        : AppStrings.agregarLugar,
                    onPressed: () => viewModel.handleSubmit(context),
                    isLoading: formState.estaCargando,
                    height: AppDimensions.buttonHeightSM,
                    icon: Icons.save_rounded,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppDimensions.spaceLG),
          ],
        ),
      ),
    );
  }

  Widget _buildImagePicker(
    BuildContext context,
    LugarFormViewModel viewModel,
    Widget imageWidget,
    Uint8List? existingBytes,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('IMAGEN DEL LUGAR *', style: AppTextStyles.label),
        const SizedBox(height: AppDimensions.spaceXS),
        GestureDetector(
          onTap: () => viewModel.showImageSourcePicker(context),
          child: Stack(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                child: imageWidget,
              ),
              if (viewModel.pickedImageFile != null || existingBytes != null)
                Positioned(
                  top: AppDimensions.spaceSM,
                  right: AppDimensions.spaceSM,
                  child: GestureDetector(
                    onTap: () => viewModel.showImageSourcePicker(context),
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
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMapCoordPicker(
    BuildContext context,
    LugarFormViewModel viewModel,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('UBICACIÓN EN MAPA *', style: AppTextStyles.label),
            Text(
              '${viewModel.selectedCoords.latitude.toStringAsFixed(4)}, '
              '${viewModel.selectedCoords.longitude.toStringAsFixed(4)}',
              style: AppTextStyles.caption.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: AppDimensions.spaceXS),
        GestureDetector(
          onTap: () => viewModel.showMapPicker(context),
          child: Container(
            height: 160,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              border: Border.all(color: AppColors.border),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              child: Stack(
                children: [
                  AbsorbPointer(
                    child: FlutterMap(
                      options: MapOptions(
                        initialCenter: viewModel.selectedCoords,
                        initialZoom: 15.0,
                      ),
                      children: [
                        TileLayer(
                          urlTemplate:
                              'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                          userAgentPackageName: 'com.navi.turisticamx',
                        ),
                        MarkerLayer(
                          markers: [
                            Marker(
                              point: viewModel.selectedCoords,
                              width: 40,
                              height: 40,
                              child: const Icon(
                                Icons.location_on_rounded,
                                color: AppColors.error,
                                size: 40,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    bottom: AppDimensions.spaceSM,
                    right: AppDimensions.spaceSM,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceMD,
                        vertical: AppDimensions.spaceXS,
                      ),
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        borderRadius: BorderRadius.circular(
                          AppDimensions.radiusFull,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(
                            Icons.edit_location_rounded,
                            color: Colors.white,
                            size: 14,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            'Cambiar ubicación',
                            style: AppTextStyles.labelSM.copyWith(
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _CategoryDropdown extends StatelessWidget {
  final String value;
  final List<String> categories;
  final void Function(String?) onChanged;

  const _CategoryDropdown({
    required this.value,
    required this.categories,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceMD,
        vertical: 2,
      ),
      decoration: BoxDecoration(
        border: Border.all(color: AppColors.border),
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        color: AppColors.background,
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<String>(
          value: value,
          isExpanded: true,
          icon: const Icon(
            Icons.keyboard_arrow_down_rounded,
            color: AppColors.textSecondary,
            size: 20,
          ),
          style: AppTextStyles.body,
          items: categories
              .map(
                (c) => DropdownMenuItem(
                  value: c,
                  child: Row(
                    children: [
                      Container(
                        width: 10,
                        height: 10,
                        decoration: BoxDecoration(
                          color: AppColors.categoryColor(c),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(c, style: AppTextStyles.body),
                    ],
                  ),
                ),
              )
              .toList(),
          onChanged: onChanged,
        ),
      ),
    );
  }
}
