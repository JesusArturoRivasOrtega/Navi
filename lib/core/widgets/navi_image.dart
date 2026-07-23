import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../utils/base64_image_helper.dart';

class NaviImage extends StatelessWidget {
  final String imageData;
  final double? width;
  final double? height;
  final BoxFit fit;
  final BorderRadius? borderRadius;
  final Widget? placeholder;
  final Widget? errorWidget;

  const NaviImage({
    super.key,
    required this.imageData,
    this.width,
    this.height,
    this.fit = BoxFit.cover,
    this.borderRadius,
    this.placeholder,
    this.errorWidget,
  });

  @override
  Widget build(BuildContext context) {
    final bytes = Base64ImageHelper.tryDecode(imageData);

    Widget image;

    if (bytes != null) {
      // Base64
      image = Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
        gaplessPlayback: true,
        errorBuilder: (_, __, ___) =>
        errorWidget ?? _defaultError(),
      );
    } else if (imageData.startsWith('http')) {
      image = CachedNetworkImage(
        imageUrl: imageData,
        width: width,
        height: height,
        fit: fit,
        placeholder: (_, __) =>
        placeholder ?? _defaultPlaceholder(),
        errorWidget: (_, __, ___) =>
        errorWidget ?? _defaultError(),
      );
    } else {
      image = errorWidget ?? _defaultError();
    }

    if (borderRadius != null) {
      return ClipRRect(borderRadius: borderRadius!, child: image);
    }

    return image;
  }

  Widget _defaultPlaceholder() {
    return Container(
      width: width,
      height: height,
      color: AppColors.borderLight,
      child: const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          valueColor: AlwaysStoppedAnimation(AppColors.primary),
        ),
      ),
    );
  }

  Widget _defaultError() {
    return Container(
      width: width,
      height: height,
      color: AppColors.borderLight,
      child: const Icon(
        Icons.image_not_supported_outlined,
        color: AppColors.textTertiary,
        size: 32,
      ),
    );
  }
}
