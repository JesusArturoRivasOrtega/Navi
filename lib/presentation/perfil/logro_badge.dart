import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../domain/entities/perfil_entity.dart';

class LogroBadge extends StatelessWidget {
  final LogroEntity achievement;
  final bool compact;

  const LogroBadge({
    super.key,
    required this.achievement,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final unlocked = achievement.desbloqueado;

    return GestureDetector(
      onTap: () => _showTooltip(context),
      child: Container(
        width: compact ? 58 : 72,
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        decoration: BoxDecoration(
          color: unlocked ? Colors.white : AppColors.surfaceGrey,
          borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          border: Border.all(
            color: unlocked ? AppColors.border : AppColors.borderLight,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              width: compact ? 34 : 40,
              height: compact ? 34 : 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    unlocked ? AppColors.primaryLight : AppColors.borderLight,
              ),
              child: Center(
                child: Text(
                  achievement.emoji,
                  style: TextStyle(fontSize: compact ? 16 : 18),
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              achievement.titulo,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: AppTextStyles.labelSM.copyWith(
                fontSize: 10,
                fontWeight: FontWeight.w600,
                color:
                    unlocked ? AppColors.textPrimary : AppColors.textTertiary,
              ),
            ),
            if (achievement.conteo > 0 && !compact)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  '${achievement.conteo}',
                  style: AppTextStyles.labelSM.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _showTooltip(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          achievement.desbloqueado
              ? '✅ ${achievement.titulo}: ${achievement.descripcion}'
              : '🔒 ${achievement.descripcion}',
        ),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}

class LogrosRow extends StatelessWidget {
  final List<LogroEntity> achievements;

  const LogrosRow({
    super.key,
    required this.achievements,
  });

  @override
  Widget build(BuildContext context) {
    if (achievements.isEmpty) {
      return const SizedBox.shrink();
    }

    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceLG,
        ),
        itemCount: achievements.length,
        separatorBuilder: (_, __) =>
            const SizedBox(width: AppDimensions.spaceSM),
        itemBuilder: (_, i) => LogroBadge(
          achievement: achievements[i],
          compact: false,
        ),
      ),
    );
  }
}
