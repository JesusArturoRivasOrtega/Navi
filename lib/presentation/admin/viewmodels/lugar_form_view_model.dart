import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/utils/base64_image_helper.dart';
import '../../../domain/entities/lugar_entity.dart';
import '../map_coord_picker_sheet.dart';
import '../../providers/otros_providers.dart'
    show formularioLugarNotifierProvider;

final lugarFormViewModelProvider = ChangeNotifierProvider.autoDispose
    .family<LugarFormViewModel, LugarEntity?>((ref, existingPlace) {
  return LugarFormViewModel(ref, existingPlace);
});

class LugarFormViewModel extends ChangeNotifier {
  LugarFormViewModel(this._ref, this.existingPlace)
      : nameCtrl = TextEditingController(text: existingPlace?.nombre ?? ''),
        descriptionCtrl =
            TextEditingController(text: existingPlace?.descripcion ?? ''),
        historiaCtrl =
            TextEditingController(text: existingPlace?.contextoHistorico ?? ''),
        addressCtrl =
            TextEditingController(text: existingPlace?.direccion ?? ''),
        scheduleCtrl =
            TextEditingController(text: existingPlace?.horario ?? ''),
        _selectedCategory = existingPlace?.categoria ?? 'Iglesias',
        _existingBase64 = existingPlace?.urlImagen,
        _selectedCoords = existingPlace != null
            ? LatLng(existingPlace.latitud, existingPlace.longitud)
            : const LatLng(19.4326, -99.1332) {
    if (existingPlace == null) {
      _initUserLocation();
    }
  }

  final Ref _ref;
  final LugarEntity? existingPlace;
  final formKey = GlobalKey<FormState>();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController nameCtrl;
  final TextEditingController descriptionCtrl;
  final TextEditingController historiaCtrl;
  final TextEditingController addressCtrl;
  final TextEditingController scheduleCtrl;

  static const List<String> categories = [
    'Iglesias',
    'Museos',
    'Parques',
    'Restaurantes',
    'Playas',
    'Arqueología',
  ];

  String _selectedCategory;
  File? _pickedImageFile;
  String? _existingBase64;
  LatLng _selectedCoords;
  bool _disposed = false;

  bool get isEditMode => existingPlace != null;
  String get selectedCategory => _selectedCategory;
  File? get pickedImageFile => _pickedImageFile;
  String? get existingBase64 => _existingBase64;
  LatLng get selectedCoords => _selectedCoords;

  void updateCategory(String value) {
    _selectedCategory = value;
    _notifySafely();
  }

  Future<LocationPermission> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      return LocationPermission.denied;
    }

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission;
  }

  Future<LatLng?> _getCurrentCoords() async {
    try {
      final permission = await _ensureLocationPermission();
      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        return null;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        return LatLng(lastKnown.latitude, lastKnown.longitude);
      }

      final pos = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      return LatLng(pos.latitude, pos.longitude);
    } catch (_) {
      return null;
    }
  }

  Future<void> _initUserLocation() async {
    final coords = await _getCurrentCoords();
    if (coords == null) return;

    _selectedCoords = coords;
    _notifySafely();
  }

  Future<void> pickMainImage({
    ImageSource source = ImageSource.gallery,
  }) async {
    final xFile = await _picker.pickImage(
      source: source,
      imageQuality: 80,
      maxWidth: 1200,
      maxHeight: 1200,
    );

    if (xFile == null) return;

    _pickedImageFile = File(xFile.path);
    _existingBase64 = null;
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
                pickMainImage(source: ImageSource.gallery);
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
                pickMainImage(source: ImageSource.camera);
              },
            ),
          ],
        ),
      ),
    );
  }

  Future<void> showMapPicker(BuildContext context) async {
    final currentCoords = await _getCurrentCoords();
    if (!context.mounted) return;

    final result = await showModalBottomSheet<LatLng>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (ctx) => MapCoordPickerSheet(
        initialCoords: currentCoords ?? _selectedCoords,
      ),
    );

    if (result == null) return;

    _selectedCoords = result;
    _notifySafely();
  }

  Future<void> handleSubmit(BuildContext context) async {
    if (!formKey.currentState!.validate()) return;

    if (_pickedImageFile == null && _existingBase64 == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona una imagen para el lugar'),
          backgroundColor: AppColors.error,
        ),
      );
      return;
    }

    FocusScope.of(context).unfocus();

    String imageData;
    if (_pickedImageFile != null) {
      imageData = await Base64ImageHelper.fileToBase64(
        _pickedImageFile!,
        quality: 55,
        minWidth: 1080,
        minHeight: 1080,
      );
    } else {
      imageData = _existingBase64!;
    }
    if (!context.mounted) return;

    final notifier = _ref.read(formularioLugarNotifierProvider.notifier);

    if (isEditMode) {
      await notifier.actualizar(
        idLugar: existingPlace!.id,
        nombre: nameCtrl.text.trim(),
        categoria: _selectedCategory,
        descripcion: descriptionCtrl.text.trim(),
        contextoHistorico:
            historiaCtrl.text.trim().isEmpty ? null : historiaCtrl.text.trim(),
        urlImagen: imageData,
        latitud: _selectedCoords.latitude,
        longitud: _selectedCoords.longitude,
        direccion: addressCtrl.text.trim(),
        horario: scheduleCtrl.text.trim(),
      );
    } else {
      await notifier.agregar(
        nombre: nameCtrl.text.trim(),
        categoria: _selectedCategory,
        descripcion: descriptionCtrl.text.trim(),
        contextoHistorico:
            historiaCtrl.text.trim().isEmpty ? null : historiaCtrl.text.trim(),
        urlImagen: imageData,
        latitud: _selectedCoords.latitude,
        longitud: _selectedCoords.longitude,
        direccion: addressCtrl.text.trim(),
        horario: scheduleCtrl.text.trim(),
      );
    }
  }

  void _notifySafely() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    nameCtrl.dispose();
    descriptionCtrl.dispose();
    historiaCtrl.dispose();
    addressCtrl.dispose();
    scheduleCtrl.dispose();
    super.dispose();
  }
}
