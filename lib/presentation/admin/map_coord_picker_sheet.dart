import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/navi_button.dart';

class MapCoordPickerSheet extends StatefulWidget {
  final LatLng initialCoords;

  const MapCoordPickerSheet({
    super.key,
    required this.initialCoords,
  });

  @override
  State<MapCoordPickerSheet> createState() => _MapCoordPickerSheetState();
}

class _MapCoordPickerSheetState extends State<MapCoordPickerSheet> {
  late LatLng _pin;
  late final MapController _mapCtrl;
  bool _locating = false;

  @override
  void initState() {
    super.initState();
    _pin = widget.initialCoords;
    _mapCtrl = MapController();
  }

  @override
  void dispose() {
    _mapCtrl.dispose();
    super.dispose();
  }

  Future<void> _goToMyLocation() async {
    setState(() => _locating = true);

    try {
      final serviceEnabled = await Geolocator.isLocationServiceEnabled();
      if (!serviceEnabled) {
        setState(() => _locating = false);
        return;
      }

      var permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }

      if (permission == LocationPermission.denied ||
          permission == LocationPermission.deniedForever) {
        setState(() => _locating = false);
        return;
      }

      final lastKnown = await Geolocator.getLastKnownPosition();
      LatLng target;

      if (lastKnown != null) {
        target = LatLng(lastKnown.latitude, lastKnown.longitude);
      } else {
        final pos = await Geolocator.getCurrentPosition(
          desiredAccuracy: LocationAccuracy.high,
        );
        target = LatLng(pos.latitude, pos.longitude);
      }

      if (!mounted) return;

      setState(() {
        _pin = target;
        _locating = false;
      });

      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) {
          _mapCtrl.move(target, 16.5);
        }
      });
    } catch (_) {
      if (mounted) {
        setState(() => _locating = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.75,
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
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
              vertical: AppDimensions.spaceXS,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Seleccionar ubicación', style: AppTextStyles.h4),
                IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textSecondary,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    'Toca en el mapa para mover el pin a la ubicación del lugar',
                    style: AppTextStyles.bodySM,
                  ),
                ),
                TextButton.icon(
                  onPressed: _locating ? null : _goToMyLocation,
                  icon: Icon(
                    _locating
                        ? Icons.hourglass_top_rounded
                        : Icons.my_location_rounded,
                    size: 16,
                    color: AppColors.primary,
                  ),
                  label: Text(
                    _locating ? 'Ubicando...' : 'Mi ubicación',
                    style: AppTextStyles.labelSM.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Expanded(
            child: FlutterMap(
              mapController: _mapCtrl,
              options: MapOptions(
                initialCenter: _pin,
                initialZoom: 16.0,
                onTap: (_, latLng) {
                  setState(() => _pin = latLng);
                },
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.navi.turisticamx',
                ),
                MarkerLayer(
                  markers: [
                    Marker(
                      point: _pin,
                      width: 50,
                      height: 50,
                      child: const Icon(
                        Icons.location_on_rounded,
                        color: AppColors.error,
                        size: 50,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(AppDimensions.spaceLG),
            decoration: BoxDecoration(
              color: AppColors.background,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 8,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Column(
              children: [
                Text(
                  'Lat: ${_pin.latitude.toStringAsFixed(6)}, '
                  'Lng: ${_pin.longitude.toStringAsFixed(6)}',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: AppDimensions.spaceMD),
                SizedBox(
                  width: double.infinity,
                  child: NaviButton(
                    label: 'Confirmar ubicación',
                    icon: Icons.check_rounded,
                    onPressed: () => Navigator.pop(context, _pin),
                    height: AppDimensions.buttonHeightSM,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
