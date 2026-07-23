import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../../domain/entities/lugar_entity.dart';
import '../../providers/mapa_provider.dart'
    show MapaState, mapaNotifierProvider;
import '../lugar_bottom_sheet.dart';

final mapaPageViewModelProvider =
    ChangeNotifierProvider.autoDispose<MapaPageViewModel>((ref) {
  return MapaPageViewModel(ref);
});

class MapaPageViewModel extends ChangeNotifier {
  MapaPageViewModel(this._ref);

  static const double desviacionMaxMetros = 40.0;

  final Ref _ref;
  final MapController mapController = MapController();
  final TextEditingController searchCtrl = TextEditingController();
  final FocusNode searchFocus = FocusNode();

  bool _showSearchResults = false;
  LatLng? _userPosition;
  bool _loadingLocation = false;
  StreamSubscription<Position>? _positionSub;
  bool _initialized = false;
  bool _disposed = false;

  bool get showSearchResults => _showSearchResults;
  LatLng? get userPosition => _userPosition;
  bool get loadingLocation => _loadingLocation;

  void initialize() {
    if (_initialized) return;
    _initialized = true;
    getUserLocation();
  }

  Future<bool> _ensureLocationPermission() async {
    final serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return false;

    var permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    return permission != LocationPermission.denied &&
        permission != LocationPermission.deniedForever;
  }

  Future<void> getUserLocation() async {
    _loadingLocation = true;
    _notifySafely();

    try {
      final hasPermission = await _ensureLocationPermission();
      if (!hasPermission) {
        _loadingLocation = false;
        _notifySafely();
        return;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      if (lastKnown != null) {
        final lastPos = LatLng(lastKnown.latitude, lastKnown.longitude);
        _userPosition = lastPos;
        _notifySafely();
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!_disposed) {
            mapController.move(lastPos, 15.5);
          }
        });
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      if (_disposed) return;

      final newPos = LatLng(position.latitude, position.longitude);
      _userPosition = newPos;
      _loadingLocation = false;
      _notifySafely();

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!_disposed) {
          mapController.move(newPos, 16.0);
        }
      });
    } catch (_) {
      _loadingLocation = false;
      _notifySafely();
    }
  }

  void startFollowing() {
    _positionSub?.cancel();
    _positionSub = Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 8,
      ),
    ).listen((position) async {
      if (_disposed) return;

      final newPos = LatLng(position.latitude, position.longitude);
      _userPosition = newPos;
      _notifySafely();

      final navState = _ref.read(mapaNotifierProvider);
      if (navState.navegando) {
        mapController.move(newPos, mapController.camera.zoom);

        if (navState.rutaActiva.isNotEmpty &&
            _estaDesviado(newPos, navState.rutaActiva)) {
          await _ref
              .read(mapaNotifierProvider.notifier)
              .recalcularDesde(newPos);
        }
      }
    });
  }

  void stopFollowing() {
    _positionSub?.cancel();
    _positionSub = null;
  }

  bool _estaDesviado(LatLng pos, List<LatLng> ruta) {
    for (final punto in ruta) {
      final dist = Geolocator.distanceBetween(
        pos.latitude,
        pos.longitude,
        punto.latitude,
        punto.longitude,
      );
      if (dist < desviacionMaxMetros) return false;
    }
    return true;
  }

  void handleNavigationStateChange(MapaState? prev, MapaState next) {
    final prevNavegando = prev?.navegando ?? false;

    if (!prevNavegando && next.navegando) {
      startFollowing();
      if (_userPosition != null) {
        mapController.move(_userPosition!, 16.5);
      }
    } else if (prevNavegando && !next.navegando) {
      stopFollowing();
    }
  }

  void onBackgroundTap(BuildContext context) {
    _ref.read(mapaNotifierProvider.notifier).limpiarLugarSeleccionado();
    FocusScope.of(context).unfocus();
    _showSearchResults = false;
    _notifySafely();
  }

  void onMarkerTap(BuildContext context, LugarEntity place) {
    _ref.read(mapaNotifierProvider.notifier).seleccionarLugar(place);
    FocusScope.of(context).unfocus();
    _showSearchResults = false;
    _notifySafely();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.transparent,
      builder: (_) => LugarBottomSheet(place: place),
    ).then((_) {
      _ref.read(mapaNotifierProvider.notifier).limpiarLugarSeleccionado();
    });

    mapController.move(LatLng(place.latitud - 0.002, place.longitud), 15.5);
  }

  void onSearchChanged(String value) {
    _ref.read(mapaNotifierProvider.notifier).actualizarConsulta(value);
    _showSearchResults = value.isNotEmpty;
    _notifySafely();
  }

  void onSearchTap() {
    if (searchCtrl.text.isNotEmpty) {
      _showSearchResults = true;
      _notifySafely();
    }
  }

  void clearSearch(BuildContext context) {
    searchCtrl.clear();
    _ref.read(mapaNotifierProvider.notifier).limpiarBusqueda();
    _showSearchResults = false;
    FocusScope.of(context).unfocus();
    _notifySafely();
  }

  void onSearchResultTap(BuildContext context, LugarEntity place) {
    searchCtrl.text = place.nombre;
    _ref.read(mapaNotifierProvider.notifier).actualizarConsulta(place.nombre);
    _showSearchResults = false;
    FocusScope.of(context).unfocus();
    _notifySafely();
    onMarkerTap(context, place);
  }

  Future<void> goToMyLocation() async {
    await getUserLocation();
    if (_userPosition != null) {
      mapController.move(_userPosition!, 16.0);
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
    _positionSub?.cancel();
    mapController.dispose();
    searchCtrl.dispose();
    searchFocus.dispose();
    super.dispose();
  }
}
