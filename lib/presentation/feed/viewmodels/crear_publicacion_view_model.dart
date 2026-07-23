import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/base64_image_helper.dart';
import '../../../domain/entities/lugar_entity.dart';
import '../../providers/otros_providers.dart' show feedRepositoryProvider;

final crearPublicacionViewModelProvider =
    ChangeNotifierProvider.autoDispose<CrearPublicacionViewModel>((ref) {
  return CrearPublicacionViewModel(ref);
});

class CrearPublicacionViewModel extends ChangeNotifier {
  CrearPublicacionViewModel(this._ref);

  final Ref _ref;
  final captionCtrl = TextEditingController();
  final hashtagsCtrl = TextEditingController();
  final searchCtrl = TextEditingController();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;
  LugarEntity? _selectedPlace;
  bool _isSubmitting = false;
  bool _showPlaceSearch = false;
  String _searchQuery = '';
  bool _disposed = false;

  File? get selectedImage => _selectedImage;
  LugarEntity? get selectedPlace => _selectedPlace;
  bool get isSubmitting => _isSubmitting;
  bool get showPlaceSearch => _showPlaceSearch;
  String get searchQuery => _searchQuery;

  Future<void> pickImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );

    if (xFile == null) return;

    _selectedImage = File(xFile.path);
    _notifySafely();
  }

  void showImageSourcePicker(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.sheetRadius),
        ),
      ),
      builder: (ctx) => SafeArea(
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
            ListTile(
              leading: const Icon(
                Icons.photo_library_rounded,
                color: AppColors.primary,
              ),
              title: const Text('Galería'),
              onTap: () {
                Navigator.pop(ctx);
                pickImage(source: ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(
                Icons.camera_alt_rounded,
                color: AppColors.primary,
              ),
              title: const Text('Cámara'),
              onTap: () {
                Navigator.pop(ctx);
                pickImage(source: ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  void openPlaceSearch() {
    _showPlaceSearch = true;
    _notifySafely();
  }

  void updateSearchQuery(String value) {
    _searchQuery = value;
    _notifySafely();
  }

  void selectPlace(LugarEntity place) {
    _selectedPlace = place;
    _showPlaceSearch = false;
    searchCtrl.clear();
    _searchQuery = '';
    _notifySafely();
  }

  Future<void> handleSubmit(BuildContext context) async {
    if (_selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una imagen'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    if (_selectedPlace == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona un lugar turístico'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    _isSubmitting = true;
    _notifySafely();

    try {
      final base64Image = await Base64ImageHelper.fileToBase64(
        _selectedImage!,
        quality: 60,
        minWidth: 1080,
        minHeight: 1080,
      );

      final hashtags = hashtagsCtrl.text
          .split(RegExp(r'[,\s]+'))
          .where((h) => h.trim().isNotEmpty)
          .map((h) => h.startsWith('#') ? h : '#$h')
          .toList();

      final feedRepo = _ref.read(feedRepositoryProvider);
      final result = await feedRepo.crearPublicacion(
        idLugar: _selectedPlace!.id,
        nombreLugar: _selectedPlace!.nombre,
        categoriaLugar: _selectedPlace!.categoria,
        urlImagen: base64Image,
        descripcion:
            captionCtrl.text.trim().isEmpty ? null : captionCtrl.text.trim(),
        etiquetas: hashtags,
      );

      if (!context.mounted) return;

      result.fold(
        (failure) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(failure.message),
              backgroundColor: AppColors.error,
            ),
          );
        },
        (_) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('¡Publicación creada exitosamente!'),
              backgroundColor: AppColors.primary,
            ),
          );
          Navigator.pop(context);
        },
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      _isSubmitting = false;
      _notifySafely();
    }
  }

  List<LugarEntity> filteredPlaces(List<LugarEntity> places) {
    if (_searchQuery.isEmpty) {
      return places.take(8).toList();
    }

    return places
        .where(
          (p) =>
              p.nombre.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              p.categoria.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .take(12)
        .toList();
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    captionCtrl.dispose();
    hashtagsCtrl.dispose();
    searchCtrl.dispose();
    super.dispose();
  }
}
