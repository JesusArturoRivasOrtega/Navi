import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../providers/otros_providers.dart';
import 'publicacion_card.dart';

class PublicacionesLugarSheet extends ConsumerWidget {
  final String placeId;
  final String placeName;

  const PublicacionesLugarSheet({
    super.key,
    required this.placeId,
    required this.placeName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(publicacionesLugarProvider(placeId));

    return DraggableScrollableSheet(
      initialChildSize: 0.90,
      maxChildSize: 0.95,
      minChildSize: 0.4,
      expand: false,
      builder: (_, ctrl) => Container(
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
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spaceLG,
                0,
                AppDimensions.spaceLG,
                AppDimensions.spaceMD,
              ),
              child: Row(
                children: [
                  const Icon(Icons.location_on_rounded,
                      color: AppColors.primary, size: 20),
                  const SizedBox(width: AppDimensions.spaceXS),
                  Expanded(
                    child: Text(
                      placeName,
                      style: AppTextStyles.h4.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close_rounded,
                        color: AppColors.textSecondary),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: postsAsync.when(
                loading: () => const Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2, color: AppColors.primary),
                ),
                error: (e, _) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline_rounded,
                          size: 48, color: AppColors.textTertiary),
                      const SizedBox(height: AppDimensions.spaceMD),
                      Text('Error al cargar publicaciones',
                          style: AppTextStyles.bodySM),
                      const SizedBox(height: AppDimensions.spaceMD),
                      TextButton.icon(
                        onPressed: () => ref.invalidate(
                            publicacionesLugarProvider(placeId)),
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Reintentar'),
                      ),
                    ],
                  ),
                ),
                data: (posts) {
                  if (posts.isEmpty) {
                    return Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 72,
                            height: 72,
                            decoration: BoxDecoration(
                              color: AppColors.primaryLight,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.photo_library_outlined,
                                size: 36, color: AppColors.primary),
                          ),
                          const SizedBox(height: AppDimensions.spaceLG),
                          Text('No hay publicaciones para\neste lugar',
                              style: AppTextStyles.bodySM,
                              textAlign: TextAlign.center),
                        ],
                      ),
                    );
                  }

                  return ListView.builder(
                    controller: ctrl,
                    itemCount: posts.length,
                    itemBuilder: (_, i) => PublicacionCard(post: posts[i]),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
