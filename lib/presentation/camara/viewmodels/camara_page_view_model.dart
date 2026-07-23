import 'package:camera/camera.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/constants/app_colors.dart';
import '../../providers/mapa_provider.dart' show lugaresStreamProvider;
import '../../providers/otros_providers.dart' show camaraNotifierProvider;
import '../lugar_detectado_card.dart';

final camaraPageViewModelProvider =
    ChangeNotifierProvider.autoDispose<CamaraPageViewModel>((ref) {
  return CamaraPageViewModel(ref);
});

class CamaraPageViewModel extends ChangeNotifier {
  CamaraPageViewModel(this._ref);

  final Ref _ref;
  CameraController? _controller;
  List<CameraDescription> _cameras = [];
  bool _isInitialized = false;
  bool _hasError = false;
  bool _isInitializingCamera = false;
  bool _isProcessingScan = false;
  bool _disposed = false;
  String _errorMessage = '';

  CameraController? get controller => _controller;
  bool get isInitialized => _isInitialized;
  bool get hasError => _hasError;
  bool get isProcessingScan => _isProcessingScan;
  String get errorMessage => _errorMessage;

  CameraDescription _pickCamera(bool useFront) {
    final desiredDirection =
        useFront ? CameraLensDirection.front : CameraLensDirection.back;

    try {
      return _cameras.firstWhere(
        (camera) => camera.lensDirection == desiredDirection,
      );
    } catch (_) {
      return _cameras.first;
    }
  }

  Future<void> initCamera() async {
    if (_isInitializingCamera || _disposed) return;

    _isInitializingCamera = true;

    try {
      _cameras = await availableCameras();

      if (_cameras.isEmpty) {
        _hasError = true;
        _errorMessage = 'No se encontraron camaras disponibles.';
        _notifySafely();
        return;
      }

      final camState = _ref.read(camaraNotifierProvider);
      final description = _pickCamera(camState.camaraFrontal);

      final oldController = _controller;
      _controller = null;
      _isInitialized = false;
      await oldController?.dispose();

      final newController = CameraController(
        description,
        ResolutionPreset.medium,
        enableAudio: false,
        imageFormatGroup: ImageFormatGroup.jpeg,
      );

      await newController.initialize();

      if (_disposed) {
        await newController.dispose();
        return;
      }

      _controller = newController;
      _isInitialized = true;
      _hasError = false;
      _errorMessage = '';
      _notifySafely();
    } on CameraException catch (e) {
      _hasError = true;
      _errorMessage = e.description ?? 'Error al inicializar la camara.';
      _notifySafely();
    } catch (e) {
      _hasError = true;
      _errorMessage = 'Error inesperado al abrir la camara: $e';
      _notifySafely();
    } finally {
      _isInitializingCamera = false;
    }
  }

  void handleLifecycleState(AppLifecycleState state) {
    if (_disposed) return;

    if (state == AppLifecycleState.inactive ||
        state == AppLifecycleState.paused) {
      final ctrl = _controller;
      _controller = null;
      _isInitialized = false;
      ctrl?.dispose();
      _notifySafely();
    } else if (state == AppLifecycleState.resumed) {
      initCamera();
    }
  }

  Future<void> handleScan(BuildContext context) async {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;
    if (_isProcessingScan || controller.value.isTakingPicture) return;

    _isProcessingScan = true;
    _notifySafely();

    try {
      final places = _ref.read(lugaresStreamProvider).valueOrNull ?? [];
      final xFile = await controller.takePicture();

      await _ref.read(camaraNotifierProvider.notifier).escanearDesdeImagen(
            imagePath: xFile.path,
            places: places,
          );

      if (!context.mounted || _disposed) return;

      final camState = _ref.read(camaraNotifierProvider);

      if (!(camState.detecto && camState.lugarDetectado != null)) {
        showNoDetectionSheet(
          context,
          message: camState.mensaje,
        );
      }
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al escanear: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      _isProcessingScan = false;
      _notifySafely();
    }
  }

  void resetScan() {
    _ref.read(camaraNotifierProvider.notifier).reiniciar();
    _notifySafely();
  }

  Future<void> toggleTorch() async {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;

    final state = _ref.read(camaraNotifierProvider);

    try {
      await controller.setFlashMode(
        state.linternaPrendida ? FlashMode.off : FlashMode.torch,
      );
      _ref.read(camaraNotifierProvider.notifier).alternarLinterna();
    } catch (_) {}
  }

  Future<void> toggleCamera() async {
    if (_cameras.length < 2 || _isInitializingCamera) return;

    _ref.read(camaraNotifierProvider.notifier).alternarCamara();
    _isInitialized = false;
    _notifySafely();

    await initCamera();
  }

  void retryCamera() {
    _hasError = false;
    _isInitialized = false;
    _notifySafely();
    initCamera();
  }

  void showResultSheet(BuildContext context) {
    final camState = _ref.read(camaraNotifierProvider);
    final place = camState.lugarDetectado;
    if (place == null) return;

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => LugarDetectadoResultSheet(
        place: place,
        confidence: camState.confianza,
        onTakePhoto: () => takeAndSharePhoto(context),
        onRescan: resetScan,
      ),
    );
  }

  void showNoDetectionSheet(BuildContext context, {String? message}) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (_) => NoDetectadoResultSheet(
        message: message ??
            'No se detecto ninguno de los lugares. Toma otra foto con mejor luz y centrando el sitio.',
        onRetry: () {
          Navigator.pop(context);
          resetScan();
        },
      ),
    );
  }

  Future<void> takeAndSharePhoto(BuildContext context) async {
    final controller = _controller;
    if (controller == null || !_isInitialized) return;
    if (controller.value.isTakingPicture) return;

    try {
      final xFile = await controller.takePicture();
      final camState = _ref.read(camaraNotifierProvider);

      await Share.shareXFiles(
        [XFile(xFile.path)],
        text:
            'Visite ${camState.lugarDetectado?.nombre ?? 'este lugar'} con TuristicaMX! #TuristicaMX #Mexico',
      );
    } catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al tomar foto: $e'),
          backgroundColor: AppColors.error,
        ),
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
    final ctrl = _controller;
    _controller = null;
    ctrl?.dispose();
    super.dispose();
  }
}
