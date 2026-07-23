import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/navi_image.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../providers/otros_providers.dart';
import 'publicaciones_lugar_sheet.dart';

class TendenciasGrid extends ConsumerWidget {
  const TendenciasGrid({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final trendingAsync = ref.watch(tendenciasProvider);
    return trendingAsync.when(
      loading: _buildLoading,
      error: (_, __) => const Center(child: Text('Error al cargar tendencias')),
      data: (trending) => _buildContent(context, trending),
    );
  }

  Widget _buildLoading() {
    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      children: [
        const ShimmerCard(height: 100, borderRadius: AppDimensions.radiusMD),
        const SizedBox(height: AppDimensions.spaceLG),
        const ShimmerCard(height: 24, width: 120),
        const SizedBox(height: AppDimensions.spaceMD),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: AppDimensions.spaceSM,
          crossAxisSpacing: AppDimensions.spaceSM,
          children: List.generate(4, (_) => const ShimmerCard(height: 140)),
        ),
      ],
    );
  }

  Widget _buildContent(BuildContext ctx, List<LugarTendenciaEntity> trending) {
    if (trending.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                color: AppColors.primaryLight,
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.trending_up_rounded,
                  size: 40, color: AppColors.primary),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
            Text('No hay tendencias disponibles', style: AppTextStyles.bodySM),
          ],
        ),
      );
    }

    final topTrending = trending.first;
    return ListView(
      padding: EdgeInsets.zero,
      children: [
        _TopTrendingBanner(place: topTrending),
        Padding(
          padding: const EdgeInsets.fromLTRB(
              AppDimensions.spaceLG,
              AppDimensions.spaceLG,
              AppDimensions.spaceLG,
              AppDimensions.spaceMD),
          child: Text(AppStrings.lugaresPopulares, style: AppTextStyles.h4),
        ),
        Padding(
          padding:
              const EdgeInsets.symmetric(horizontal: AppDimensions.spaceLG),
          child: GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: trending.length,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: AppDimensions.spaceSM,
              mainAxisSpacing: AppDimensions.spaceSM,
              childAspectRatio: 1.0,
            ),
            itemBuilder: (_, i) => _TrendingCard(place: trending[i]),
          ),
        ),
        const SizedBox(height: AppDimensions.space3XL),
      ],
    );
  }
}

class _TopTrendingBanner extends StatelessWidget {
  final LugarTendenciaEntity place;
  const _TopTrendingBanner({required this.place});

  void _abrirPublicaciones(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PublicacionesLugarSheet(
        placeId: place.idLugar,
        placeName: place.nombreLugar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _abrirPublicaciones(context),
      child: Container(
        margin: const EdgeInsets.fromLTRB(AppDimensions.spaceLG,
            AppDimensions.spaceLG, AppDimensions.spaceLG, 0),
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        decoration: BoxDecoration(
          color: AppColors.primary,
          borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    const Icon(Icons.local_fire_department_rounded,
                        color: Colors.amber, size: 16),
                    const SizedBox(width: 6),
                    Text(AppStrings.tendenciaEstaSemana,
                        style: AppTextStyles.labelSM.copyWith(
                            color: Colors.white70, letterSpacing: 0.3)),
                  ]),
                  const SizedBox(height: AppDimensions.spaceXS),
                  Text(place.nombreLugar,
                      style:
                          AppTextStyles.h3.copyWith(color: AppColors.textWhite),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: AppDimensions.spaceXS),
                  Text(
                      '+${DateFormatter.formatNumber(place.totalPublicaciones)} ${AppStrings.publicaciones}',
                      style: AppTextStyles.caption.copyWith(
                          color: Colors.white70, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            if (place.urlImagen.isNotEmpty)
              NaviImage(
                imageData: place.urlImagen,
                width: 70,
                height: 70,
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              ),
          ],
        ),
      ), // closes GestureDetector child
    ); // closes GestureDetector
  }
}

class _TrendingCard extends StatelessWidget {
  final LugarTendenciaEntity place;
  const _TrendingCard({required this.place});

  void _abrirPublicaciones(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PublicacionesLugarSheet(
        placeId: place.idLugar,
        placeName: place.nombreLugar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _abrirPublicaciones(context),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        child: Stack(
          fit: StackFit.expand,
          children: [
            NaviImage(imageData: place.urlImagen),
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Colors.transparent, Colors.black54],
                  stops: [0.4, 1.0],
                ),
              ),
            ),
            Positioned(
              left: AppDimensions.spaceSM,
              right: AppDimensions.spaceSM,
              bottom: AppDimensions.spaceSM,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(place.nombreLugar,
                      style: AppTextStyles.labelLG
                          .copyWith(color: AppColors.textWhite, fontSize: 12),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Row(children: [
                    const Icon(Icons.favorite_rounded,
                        size: 10, color: AppColors.error),
                    const SizedBox(width: 3),
                    Text(DateFormatter.formatNumber(place.totalPublicaciones),
                        style: AppTextStyles.labelSM
                            .copyWith(color: Colors.white70, fontSize: 10)),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ), // closes ClipRRect
    ); // closes GestureDetector
  }
}
