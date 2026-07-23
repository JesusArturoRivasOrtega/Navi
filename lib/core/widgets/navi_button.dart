import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_dimensions.dart';
import '../theme/app_text_styles.dart';

enum NaviButtonVariant { primary, secondary, outline, ghost, danger }

class NaviButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final NaviButtonVariant variant;
  final bool isLoading;
  final bool fullWidth;
  final double? height;
  final IconData? icon;
  final double? fontSize;

  const NaviButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = NaviButtonVariant.primary,
    this.isLoading = false,
    this.fullWidth = true,
    this.height,
    this.icon,
    this.fontSize,
  });

  @override
  Widget build(BuildContext context) {
    final buttonHeight = height ?? AppDimensions.buttonHeight;

    switch (variant) {
      case NaviButtonVariant.primary:
        return _buildElevated(buttonHeight);
      case NaviButtonVariant.secondary:
        return _buildSecondary(buttonHeight);
      case NaviButtonVariant.outline:
        return _buildOutlined(buttonHeight);
      case NaviButtonVariant.ghost:
        return _buildGhost(buttonHeight);
      case NaviButtonVariant.danger:
        return _buildDanger(buttonHeight);
    }
  }

  Widget _buildContent() {
    if (isLoading) {
      return const SizedBox(
        width: 20,
        height: 20,
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(AppColors.textWhite),
        ),
      );
    }
    if (icon != null) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18),
          const SizedBox(width: AppDimensions.spaceSM),
          Text(label),
        ],
      );
    }
    return Text(label);
  }

  Widget _buildElevated(double h) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.textWhite,
          textStyle: AppTextStyles.button.copyWith(
            fontSize: fontSize ?? 16,
          ),
        ),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildSecondary(double h) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryLight,
          foregroundColor: AppColors.primary,
          elevation: 0,
          textStyle: AppTextStyles.button.copyWith(
            color: AppColors.primary,
            fontSize: fontSize ?? 16,
          ),
        ),
        child: _buildContent(),
      ),
    );
  }

  Widget _buildOutlined(double h) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: h,
      child: OutlinedButton(
        onPressed: isLoading ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primary,
          side: const BorderSide(color: AppColors.primary, width: 1.5),
          textStyle: AppTextStyles.button.copyWith(
            color: AppColors.primary,
            fontSize: fontSize ?? 16,
          ),
        ),
        child: isLoading
            ? const SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation(AppColors.primary),
                ),
              )
            : _buildContent(),
      ),
    );
  }

  Widget _buildGhost(double h) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: h,
      child: TextButton(
        onPressed: isLoading ? null : onPressed,
        child: Text(
          label,
          style: AppTextStyles.labelLG.copyWith(
            color: AppColors.textSecondary,
            fontSize: fontSize ?? 14,
          ),
        ),
      ),
    );
  }

  Widget _buildDanger(double h) {
    return SizedBox(
      width: fullWidth ? double.infinity : null,
      height: h,
      child: ElevatedButton(
        onPressed: isLoading ? null : onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.error,
          foregroundColor: AppColors.textWhite,
          textStyle: AppTextStyles.button.copyWith(fontSize: fontSize ?? 16),
        ),
        child: _buildContent(),
      ),
    );
  }
}
