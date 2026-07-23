import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_image.dart';
import '../../domain/entities/lugar_entity.dart';

class LugarDetectadoMiniCard extends StatefulWidget {
  final LugarEntity place;
  final double confidence;
  final VoidCallback onViewInfo;

  const LugarDetectadoMiniCard({
    super.key,
    required this.place,
    required this.confidence,
    required this.onViewInfo,
  });

  @override
  State<LugarDetectadoMiniCard> createState() => _LugarDetectadoMiniCardState();
}

class _LugarDetectadoMiniCardState extends State<LugarDetectadoMiniCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _ctrl;
  late Animation<Offset> _slide;
  late Animation<double> _fade;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 260),
    );
    _slide = Tween<Offset>(
      begin: const Offset(0, 0.10),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _fade = CurvedAnimation(parent: _ctrl, curve: Curves.easeInOut);
    _ctrl.forward();
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _fade,
      child: SlideTransition(
        position: _slide,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
            onTap: widget.onViewInfo,
            child: Ink(
              width: double.infinity,
              padding: const EdgeInsets.all(AppDimensions.spaceMD),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.16),
                    blurRadius: 16,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                    child: widget.place.urlImagen.isNotEmpty
                        ? NaviImage(
                            imageData: widget.place.urlImagen,
                            width: 54,
                            height: 54,
                          )
                        : Container(
                            width: 54,
                            height: 54,
                            color: AppColors.primaryLight,
                            child: const Icon(
                              Icons.place_rounded,
                              color: AppColors.primary,
                            ),
                          ),
                  ),
                  const SizedBox(width: AppDimensions.spaceMD),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.place.nombre,
                          style: AppTextStyles.labelLG,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Confianza ${(widget.confidence * 100).toStringAsFixed(0)}%',
                          style: AppTextStyles.caption.copyWith(
                            color: AppColors.primary,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: AppDimensions.spaceSM),
                  Container(
                    width: 38,
                    height: 38,
                    decoration: BoxDecoration(
                      color: AppColors.primaryLight,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.chevron_right_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class LugarDetectadoResultSheet extends ConsumerWidget {
  final LugarEntity place;
  final double confidence;
  final VoidCallback onTakePhoto;
  final VoidCallback onRescan;

  const LugarDetectadoResultSheet({
    super.key,
    required this.place,
    required this.confidence,
    required this.onTakePhoto,
    required this.onRescan,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final hasRating = ((place.totalResenas as num?)?.toInt() ?? 0) > 0 &&
        ((place.calificacion as num?)?.toDouble() ?? 0) > 0;

    final maxHeight = MediaQuery.of(context).size.height * 0.82;

    return FractionallySizedBox(
      heightFactor: 0.82,
      child: Container(
        constraints: BoxConstraints(maxHeight: maxHeight),
        decoration: const BoxDecoration(
          color: AppColors.background,
          borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius),
          ),
        ),
        child: SafeArea(
          top: false,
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
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceLG,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius:
                                BorderRadius.circular(AppDimensions.radiusMD),
                            child: place.urlImagen.isNotEmpty
                                ? NaviImage(
                                    imageData: place.urlImagen,
                                    width: 68,
                                    height: 68,
                                  )
                                : Container(
                                    width: 68,
                                    height: 68,
                                    color: AppColors.primaryLight,
                                    child: const Icon(
                                      Icons.place_rounded,
                                      color: AppColors.primary,
                                    ),
                                  ),
                          ),
                          const SizedBox(width: AppDimensions.spaceMD),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppDimensions.spaceSM,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: AppColors.primaryLight,
                                    borderRadius: BorderRadius.circular(
                                      AppDimensions.radiusFull,
                                    ),
                                  ),
                                  child: Text(
                                    '${AppStrings.reconocido} ${(confidence * 100).toStringAsFixed(0)}%',
                                    style: AppTextStyles.labelSM.copyWith(
                                      color: AppColors.primary,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  place.nombre,
                                  style: AppTextStyles.h4,
                                ),
                                const SizedBox(height: 4),
                                if (hasRating)
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.star_rounded,
                                        size: 14,
                                        color: AppColors.warning,
                                      ),
                                      const SizedBox(width: 4),
                                      Text(
                                        '${((place.calificacion as num?)?.toDouble() ?? 0).toStringAsFixed(1)}',
                                        style: AppTextStyles.caption.copyWith(
                                          color: AppColors.warning,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      Text(
                                        ' (${((place.totalResenas as num?)?.toInt() ?? 0)})',
                                        style: AppTextStyles.caption,
                                      ),
                                    ],
                                  )
                                else
                                  Text(
                                    place.categoria,
                                    style: AppTextStyles.bodySM.copyWith(
                                      color: AppColors.textSecondary,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                          IconButton(
                            icon: const Icon(
                              Icons.close_rounded,
                              color: AppColors.textSecondary,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceMD),
                      if (place.direccion.isNotEmpty)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                place.direccion,
                                style: AppTextStyles.body.copyWith(
                                  color: AppColors.primary,
                                  height: 1.4,
                                ),
                              ),
                            ),
                          ],
                        ),
                      if (place.descripcion.trim().isNotEmpty) ...[
                        const SizedBox(height: AppDimensions.spaceMD),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppDimensions.spaceMD),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF8FAFC),
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMD,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Descripción', style: AppTextStyles.labelLG),
                              const SizedBox(height: AppDimensions.spaceXS),
                              Text(
                                place.descripcion,
                                style: AppTextStyles.body.copyWith(height: 1.5),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (place.contextoHistorico != null &&
                          place.contextoHistorico!.trim().isNotEmpty) ...[
                        const SizedBox(height: AppDimensions.spaceMD),
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.all(AppDimensions.spaceMD),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFFF8E1),
                            borderRadius: BorderRadius.circular(
                              AppDimensions.radiusMD,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.datosHistoricos,
                                style: AppTextStyles.labelLG.copyWith(
                                  color: const Color(0xFF92400E),
                                ),
                              ),
                              const SizedBox(height: AppDimensions.spaceXS),
                              Text(
                                place.contextoHistorico!,
                                style: AppTextStyles.body.copyWith(
                                  color: const Color(0xFF78350F),
                                  height: 1.5,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                      if (place.horario.isNotEmpty) ...[
                        const SizedBox(height: AppDimensions.spaceMD),
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Padding(
                              padding: EdgeInsets.only(top: 2),
                              child: Icon(
                                Icons.schedule_rounded,
                                size: 16,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                place.horario,
                                style: AppTextStyles.bodySM,
                              ),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: AppDimensions.spaceLG),
                    ],
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppDimensions.spaceLG,
                  AppDimensions.spaceSM,
                  AppDimensions.spaceLG,
                  AppDimensions.spaceLG,
                ),
                child: Column(
                  children: [
                    NaviButton(
                      label: AppStrings.tomarFoto,
                      icon: Icons.camera_alt_rounded,
                      onPressed: () {
                        Navigator.pop(context);
                        onTakePhoto();
                      },
                    ),
                    const SizedBox(height: AppDimensions.spaceSM),
                    OutlinedButton.icon(
                      onPressed: () {
                        Navigator.pop(context);
                        onRescan();
                      },
                      icon: const Icon(Icons.refresh_rounded),
                      label: const Text('Escanear otra vez'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primary,
                        side: const BorderSide(color: AppColors.primary),
                        minimumSize: const Size(double.infinity, 52),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(
                            AppDimensions.radiusFull,
                          ),
                        ),
                      ),
                    ),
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

class NoDetectadoResultSheet extends StatelessWidget {
  final String message;
  final VoidCallback onRetry;

  const NoDetectadoResultSheet({
    super.key,
    required this.message,
    required this.onRetry,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.sheetRadius),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceLG),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.only(bottom: 16),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(
                  color: AppColors.error.withOpacity(0.08),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.image_not_supported_outlined,
                  color: AppColors.error,
                  size: 34,
                ),
              ),
              const SizedBox(height: AppDimensions.spaceMD),
              Text(
                'No se detectó un lugar válido',
                style: AppTextStyles.h4,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceSM),
              Text(
                message,
                style: AppTextStyles.body.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.5,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppDimensions.spaceLG),
              NaviButton(
                label: 'Tomar otra foto',
                icon: Icons.refresh_rounded,
                onPressed: onRetry,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
