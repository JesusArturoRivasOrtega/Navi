import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/otros_providers.dart'
    show CamaraState, EstadoCamara, camaraNotifierProvider;
import 'lugar_detectado_card.dart';
import 'viewmodels/camara_page_view_model.dart';

class CamaraPage extends ConsumerStatefulWidget {
  const CamaraPage({super.key});

  @override
  ConsumerState<CamaraPage> createState() => _CamaraPageState();
}

class _CamaraPageState extends ConsumerState<CamaraPage>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(camaraPageViewModelProvider).initCamera();
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    ref.read(camaraPageViewModelProvider).handleLifecycleState(state);
  }

  @override
  Widget build(BuildContext context) {
    final camState = ref.watch(camaraNotifierProvider);
    final viewModel = ref.watch(camaraPageViewModelProvider);

    return Scaffold(
      backgroundColor: Colors.black,
      body: viewModel.hasError
          ? _buildError(viewModel)
          : !viewModel.isInitialized
              ? _buildLoading()
              : _buildCamera(viewModel, camState),
    );
  }

  Widget _buildLoading() => const Center(
        child: CircularProgressIndicator(
          valueColor: AlwaysStoppedAnimation(AppColors.primary),
        ),
      );

  Widget _buildError(CamaraPageViewModel viewModel) => Center(
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.space3XL),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.no_photography_outlined,
                color: Colors.white54,
                size: 64,
              ),
              const SizedBox(height: AppDimensions.spaceLG),
              Text(
                viewModel.errorMessage,
                style: const TextStyle(color: Colors.white70, fontSize: 14),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceLG),
              TextButton(
                onPressed: viewModel.retryCamera,
                child: const Text(
                  'Reintentar',
                  style: TextStyle(color: AppColors.primary),
                ),
              ),
            ],
          ),
        ),
      );

  Widget _buildCamera(CamaraPageViewModel viewModel, CamaraState camState) {
    final detected = camState.detecto && camState.lugarDetectado != null;

    return Stack(
      fit: StackFit.expand,
      children: [
        CameraPreview(viewModel.controller!),
        Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withOpacity(0.28),
                Colors.transparent,
                Colors.transparent,
                Colors.black.withOpacity(0.45),
              ],
              stops: const [0.0, 0.12, 0.72, 1.0],
            ),
          ),
        ),
        SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
              vertical: AppDimensions.spaceMD,
            ),
            child: _buildTopBar(viewModel, camState),
          ),
        ),
        Positioned(
          top: 96,
          left: 0,
          right: 0,
          child: Center(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              child: _buildStatusChip(viewModel, camState),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: _buildBottomPanel(viewModel, camState, detected),
        ),
      ],
    );
  }

  Widget _buildTopBar(CamaraPageViewModel viewModel, CamaraState camState) {
    return Row(
      children: [
        _CameraIconButton(
          icon: camState.linternaPrendida
              ? Icons.flash_on_rounded
              : Icons.flash_off_rounded,
          onTap: viewModel.toggleTorch,
          isActive: camState.linternaPrendida,
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceMD,
            vertical: 8,
          ),
          decoration: BoxDecoration(
            color: Colors.black.withOpacity(0.34),
            borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          ),
          child: Text(
            AppStrings.camaraInteligente,
            style: AppTextStyles.labelSM.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        const Spacer(),
        _CameraIconButton(
          icon: Icons.cameraswitch_rounded,
          onTap: viewModel.toggleCamera,
        ),
      ],
    );
  }

  Widget _buildStatusChip(CamaraPageViewModel viewModel, CamaraState camState) {
    if (viewModel.isProcessingScan) {
      return Container(
        key: const ValueKey('processing'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: Colors.black.withOpacity(0.48),
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 16,
              height: 16,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                valueColor: AlwaysStoppedAnimation(AppColors.primary),
              ),
            ),
            const SizedBox(width: 10),
            Text(
              'Analizando imagen...',
              style: AppTextStyles.bodySM.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (camState.detecto) {
      return Container(
        key: const ValueKey('detected'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.primary.withOpacity(0.92),
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.check_circle_rounded,
              color: Colors.white,
              size: 16,
            ),
            const SizedBox(width: 8),
            Text(
              'Lugar reconocido',
              style: AppTextStyles.bodySM.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      );
    }

    if (camState.estado == EstadoCamara.sinResultado) {
      return Container(
        key: const ValueKey('error'),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: AppColors.error.withOpacity(0.92),
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
        child: Text(
          'No reconocido · intenta otra vez',
          style: AppTextStyles.bodySM.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      );
    }

    return Container(
      key: const ValueKey('idle'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.42),
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Text(
        'Apunta al lugar y toca escanear',
        style: AppTextStyles.bodySM.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildBottomPanel(
    CamaraPageViewModel viewModel,
    CamaraState camState,
    bool detected,
  ) {
    return SafeArea(
      top: false,
      child: Container(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spaceLG,
          AppDimensions.spaceMD,
          AppDimensions.spaceLG,
          AppDimensions.spaceXL,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.transparent,
              Colors.black.withOpacity(0.12),
              Colors.black.withOpacity(0.34),
            ],
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (detected) ...[
              LugarDetectadoMiniCard(
                place: camState.lugarDetectado!,
                confidence: camState.confianza,
                onViewInfo: () => viewModel.showResultSheet(context),
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              Text(
                'Toca la tarjeta para ver la información',
                textAlign: TextAlign.center,
                style: AppTextStyles.caption.copyWith(
                  color: Colors.white70,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMD),
            ],
            _CameraPrimaryButton(
              icon: detected
                  ? Icons.camera_alt_rounded
                  : viewModel.isProcessingScan
                      ? Icons.hourglass_top_rounded
                      : Icons.search_rounded,
              label: detected ? 'Tomar foto' : 'Escanear',
              enabled: !viewModel.isProcessingScan,
              onTap: detected
                  ? () => viewModel.takeAndSharePhoto(context)
                  : () => viewModel.handleScan(context),
            ),
            if (detected) ...[
              const SizedBox(height: AppDimensions.spaceSM),
              TextButton.icon(
                onPressed: viewModel.resetScan,
                icon: const Icon(Icons.refresh_rounded, color: Colors.white),
                label: Text(
                  'Escanear de nuevo',
                  style: AppTextStyles.bodySM.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _CameraPrimaryButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool enabled;

  const _CameraPrimaryButton({
    required this.icon,
    required this.label,
    required this.onTap,
    this.enabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        GestureDetector(
          onTap: enabled ? onTap : null,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 220),
            width: 82,
            height: 82,
            decoration: BoxDecoration(
              color: enabled
                  ? AppColors.primary
                  : AppColors.primary.withOpacity(0.55),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: AppColors.primary.withOpacity(0.38),
                  blurRadius: 18,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              icon,
              color: Colors.white,
              size: 32,
            ),
          ),
        ),
        const SizedBox(height: AppDimensions.spaceSM),
        Text(
          label,
          style: AppTextStyles.bodySM.copyWith(
            color: Colors.white,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CameraIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;
  final bool isActive;

  const _CameraIconButton({
    required this.icon,
    required this.onTap,
    this.isActive = false,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 42,
        height: 42,
        decoration: BoxDecoration(
          color: isActive ? Colors.white.withOpacity(0.22) : Colors.black38,
          shape: BoxShape.circle,
          border: Border.all(
            color: Colors.white.withOpacity(0.10),
          ),
        ),
        child: Icon(
          icon,
          color: isActive ? Colors.amber : Colors.white,
          size: 21,
        ),
      ),
    );
  }
}
