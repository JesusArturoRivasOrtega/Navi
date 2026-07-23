import 'dart:ui' as ui;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/widgets/navi_category_chip.dart';
import '../../domain/entities/lugar_entity.dart';
import '../providers/auth_provider.dart' show esAdminProvider;
import '../providers/mapa_provider.dart'
    show
        MapaState,
        lugaresStreamProvider,
        mapaNotifierProvider,
        resultadosBusquedaProvider;
import 'viewmodels/mapa_page_view_model.dart';

class MapaPage extends ConsumerStatefulWidget {
  const MapaPage({super.key});

  @override
  ConsumerState<MapaPage> createState() => _MapaPageState();
}

class _MapaPageState extends ConsumerState<MapaPage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mapaPageViewModelProvider).initialize();
    });
  }

  @override
  Widget build(BuildContext context) {
    final viewModel = ref.watch(mapaPageViewModelProvider);
    final consulta = ref.watch(mapaNotifierProvider.select((s) => s.consulta));
    final navState = ref.watch(
      mapaNotifierProvider.select(
        (s) => (navegando: s.navegando, cargandoRuta: s.cargandoRuta),
      ),
    );
    final isAdmin = ref.watch(esAdminProvider);

    ref.listen<MapaState>(mapaNotifierProvider, (prev, next) {
      ref
          .read(mapaPageViewModelProvider)
          .handleNavigationStateChange(prev, next);
    });

    return Scaffold(
      body: Stack(
        children: [
          _MapView(
            mapController: viewModel.mapController,
            userPosition: viewModel.userPosition,
            onMarkerTap: (place) => viewModel.onMarkerTap(context, place),
            onTapBackground: () => viewModel.onBackgroundTap(context),
          ),
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            height: 160,
            child: IgnorePointer(
              child: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [
                      Colors.white.withOpacity(0.95),
                      Colors.transparent,
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (navState.navegando)
            _NavHeader(
              onCancel: () {
                ref.read(mapaNotifierProvider.notifier).cancelarNavegacion();
              },
            )
          else
            SafeArea(
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppDimensions.spaceLG,
                      AppDimensions.spaceMD,
                      AppDimensions.spaceLG,
                      0,
                    ),
                    child: _buildSearchBar(viewModel, consulta),
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  Consumer(
                    builder: (_, ref, __) {
                      final cat = ref.watch(
                        mapaNotifierProvider.select(
                          (s) => s.categoriaSeleccionada,
                        ),
                      );
                      return NaviCategoryFilterBar(
                        categories: AppStrings.categories,
                        selectedCategory: cat,
                        onCategorySelected: (c) => ref
                            .read(mapaNotifierProvider.notifier)
                            .seleccionarCategoria(c),
                      );
                    },
                  ),
                ],
              ),
            ),
          if (viewModel.showSearchResults && consulta.isNotEmpty)
            _buildSearchResultsOverlay(viewModel, consulta),
          if (navState.cargandoRuta)
            const Positioned(
              bottom: 120,
              left: 0,
              right: 0,
              child: Center(
                child: _NavLoadingChip(),
              ),
            ),
          if (!navState.navegando)
            Positioned(
              bottom: AppDimensions.spaceLG,
              left: AppDimensions.spaceLG,
              child: Consumer(
                builder: (_, ref, __) {
                  final placesAsync = ref.watch(lugaresStreamProvider);
                  return placesAsync.maybeWhen(
                    data: (p) => _PlaceCountBadge(count: p.length),
                    orElse: () => const SizedBox.shrink(),
                  );
                },
              ),
            ),
          Positioned(
            bottom: AppDimensions.spaceLG,
            right: AppDimensions.spaceLG,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (isAdmin && !navState.navegando) ...[
                  _MapFab(
                    label: AppStrings.admin,
                    icon: Icons.admin_panel_settings_rounded,
                    color: AppColors.adminDark,
                    onTap: () => context.push('/admin'),
                  ),
                  const SizedBox(height: AppDimensions.spaceSM),
                ],
                _MapIconFab(
                  icon: viewModel.loadingLocation
                      ? Icons.hourglass_top_rounded
                      : Icons.my_location_rounded,
                  onTap: viewModel.goToMyLocation,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(MapaPageViewModel viewModel, String consulta) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.08),
            blurRadius: 12,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: TextField(
        controller: viewModel.searchCtrl,
        focusNode: viewModel.searchFocus,
        onChanged: viewModel.onSearchChanged,
        onTap: viewModel.onSearchTap,
        style: AppTextStyles.body,
        decoration: InputDecoration(
          hintText: AppStrings.searchPlaces,
          prefixIcon: const Icon(
            Icons.search_rounded,
            color: AppColors.textTertiary,
            size: AppDimensions.iconMD,
          ),
          suffixIcon: consulta.isNotEmpty
              ? IconButton(
                  icon: const Icon(
                    Icons.close_rounded,
                    color: AppColors.textTertiary,
                    size: 18,
                  ),
                  onPressed: () => viewModel.clearSearch(context),
                )
              : const Icon(
                  Icons.tune_rounded,
                  color: AppColors.textTertiary,
                  size: AppDimensions.iconMD,
                ),
          border: InputBorder.none,
          enabledBorder: InputBorder.none,
          focusedBorder: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceLG,
            vertical: AppDimensions.spaceMD,
          ),
        ),
      ),
    );
  }

  Widget _buildSearchResultsOverlay(
    MapaPageViewModel viewModel,
    String query,
  ) {
    final searchAsync = ref.watch(resultadosBusquedaProvider(query));
    return Positioned(
      top: 130,
      left: AppDimensions.spaceLG,
      right: AppDimensions.spaceLG,
      child: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        child: Container(
          constraints: const BoxConstraints(maxHeight: 280),
          decoration: BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
          ),
          child: searchAsync.when(
            loading: () => const Padding(
              padding: EdgeInsets.all(AppDimensions.space2XL),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            error: (_, __) => const Padding(
              padding: EdgeInsets.all(AppDimensions.spaceLG),
              child: Text('Error al buscar'),
            ),
            data: (places) {
              if (places.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(AppDimensions.spaceLG),
                  child: Text('No se encontraron resultados'),
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                padding:
                    const EdgeInsets.symmetric(vertical: AppDimensions.spaceSM),
                itemCount: places.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final place = places[index];
                  final bytes = Base64ImageHelper.tryDecode(place.urlImagen);
                  return ListTile(
                    dense: true,
                    leading: ClipRRect(
                      borderRadius:
                          BorderRadius.circular(AppDimensions.radiusSM),
                      child: bytes != null
                          ? Image.memory(
                              bytes,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              gaplessPlayback: true,
                            )
                          : CachedNetworkImage(
                              imageUrl: place.urlImagen,
                              width: 40,
                              height: 40,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                width: 40,
                                height: 40,
                                color: AppColors.borderLight,
                                child: const Icon(
                                  Icons.image_not_supported_outlined,
                                  size: 18,
                                  color: AppColors.textTertiary,
                                ),
                              ),
                            ),
                    ),
                    title: Text(place.nombre, style: AppTextStyles.labelLG),
                    subtitle:
                        Text(place.categoria, style: AppTextStyles.caption),
                    onTap: () => viewModel.onSearchResultTap(context, place),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class _NavHeader extends ConsumerWidget {
  final VoidCallback onCancel;

  const _NavHeader({required this.onCancel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(
      mapaNotifierProvider.select(
        (s) => (
          nombre: s.destinoNavegacion?.nombre ?? '',
          distancia: s.distanciaMetros,
          duracion: s.duracionSegundos,
        ),
      ),
    );

    String info = '';
    if (state.distancia != null) {
      final km = state.distancia! / 1000;
      final mins = ((state.duracion ?? 0) / 60).ceil();
      info = km >= 1
          ? '${km.toStringAsFixed(1)} km · $mins min'
          : '${state.distancia!.toInt()} m · $mins min';
    }

    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppDimensions.spaceMD,
          AppDimensions.spaceMD,
          AppDimensions.spaceMD,
          0,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: AppDimensions.spaceMD,
            vertical: AppDimensions.spaceSM,
          ),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
            boxShadow: [
              BoxShadow(
                color: AppColors.primary.withOpacity(0.4),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const Icon(
                Icons.navigation_rounded,
                color: Colors.white,
                size: 20,
              ),
              const SizedBox(width: AppDimensions.spaceSM),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Navegando a ${state.nombre}',
                      style:
                          AppTextStyles.labelLG.copyWith(color: Colors.white),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (info.isNotEmpty)
                      Text(
                        info,
                        style: AppTextStyles.labelSM.copyWith(
                          color: Colors.white70,
                        ),
                      ),
                  ],
                ),
              ),
              IconButton(
                icon: const Icon(
                  Icons.close_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                onPressed: onCancel,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavLoadingChip extends StatelessWidget {
  const _NavLoadingChip();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(
            width: 14,
            height: 14,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          ),
          SizedBox(width: 8),
          Text(
            'Calculando ruta...',
            style: TextStyle(color: Colors.white, fontSize: 13),
          ),
        ],
      ),
    );
  }
}

class _MapView extends ConsumerStatefulWidget {
  final MapController mapController;
  final LatLng? userPosition;
  final void Function(LugarEntity) onMarkerTap;
  final VoidCallback onTapBackground;

  static const LatLng _defaultCenter = LatLng(19.4326, -99.1332);

  const _MapView({
    required this.mapController,
    required this.userPosition,
    required this.onMarkerTap,
    required this.onTapBackground,
  });

  @override
  ConsumerState<_MapView> createState() => _MapViewState();
}

class _MapViewState extends ConsumerState<_MapView>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pulseCtrl;
  late final Animation<double> _pulseAnim;

  @override
  void initState() {
    super.initState();
    _pulseCtrl = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat();
    _pulseAnim = CurvedAnimation(parent: _pulseCtrl, curve: Curves.easeOut);
  }

  @override
  void dispose() {
    _pulseCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final placesAsync = ref.watch(lugaresStreamProvider);
    final mapaState = ref.watch(mapaNotifierProvider);
    final selectedId = mapaState.lugarSeleccionado?.id;
    final ruta = mapaState.rutaActiva;
    final places = placesAsync.valueOrNull ?? [];

    return FlutterMap(
      mapController: widget.mapController,
      options: MapOptions(
        initialCenter: widget.userPosition ?? _MapView._defaultCenter,
        initialZoom: 14.0,
        onTap: (_, __) => widget.onTapBackground(),
      ),
      children: [
        TileLayer(
          urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
          userAgentPackageName: 'com.navi.turisticamx',
        ),
        if (ruta.isNotEmpty)
          PolylineLayer(
            polylines: [
              Polyline(
                points: ruta,
                color: AppColors.primary,
                strokeWidth: 5.0,
                borderColor: Colors.white,
                borderStrokeWidth: 1.5,
              ),
            ],
          ),
        MarkerLayer(
          markers: [
            if (widget.userPosition != null)
              Marker(
                point: widget.userPosition!,
                width: 54,
                height: 54,
                child: _UserLocationMarker(
                  animation: _pulseAnim,
                  navegando: mapaState.navegando,
                ),
              ),
            if (mapaState.destinoNavegacion != null)
              Marker(
                point: LatLng(
                  mapaState.destinoNavegacion!.latitud,
                  mapaState.destinoNavegacion!.longitud,
                ),
                width: 44,
                height: 52,
                child: const _DestinoPinMarker(),
              ),
            if (!mapaState.navegando)
              ...places.map((place) => _buildMarker(place, selectedId)),
          ],
        ),
      ],
    );
  }

  Marker _buildMarker(LugarEntity place, String? selectedId) {
    final color = AppColors.categoryColor(place.categoria);
    final isSelected = selectedId == place.id;

    return Marker(
      point: LatLng(place.latitud, place.longitud),
      width: isSelected ? 56 : AppDimensions.markerSize,
      height: isSelected ? 56 : AppDimensions.markerSize,
      child: GestureDetector(
        onTap: () => widget.onMarkerTap(place),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: isSelected ? 3 : 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.4),
                blurRadius: isSelected ? 12 : 6,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Icon(
            _categoryIcon(place.categoria),
            color: Colors.white,
            size: isSelected
                ? AppDimensions.markerIconSize + 4
                : AppDimensions.markerIconSize,
          ),
        ),
      ),
    );
  }

  IconData _categoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'iglesias':
        return Icons.church_rounded;
      case 'museos':
        return Icons.museum_rounded;
      case 'parques':
        return Icons.park_rounded;
      case 'restaurantes':
        return Icons.restaurant_rounded;
      case 'playas':
        return Icons.beach_access_rounded;
      case 'arqueología':
      case 'arqueologia':
        return Icons.account_balance_rounded;
      default:
        return Icons.place_rounded;
    }
  }
}

class _UserLocationMarker extends StatelessWidget {
  final Animation<double> animation;
  final bool navegando;

  const _UserLocationMarker({
    required this.animation,
    required this.navegando,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (_, __) {
        final pulseSize = 54.0 * animation.value;
        final pulseOpacity = (0.35 * (1 - animation.value)).clamp(0.0, 1.0);
        return Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: pulseSize,
              height: pulseSize,
              decoration: BoxDecoration(
                color: (navegando ? AppColors.primary : AppColors.primary)
                    .withOpacity(pulseOpacity),
                shape: BoxShape.circle,
              ),
            ),
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.18),
                shape: BoxShape.circle,
                border: Border.all(
                  color: AppColors.primary.withOpacity(0.35),
                  width: 1.5,
                ),
              ),
            ),
            Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 2.5),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withOpacity(0.5),
                    blurRadius: 6,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DestinoPinMarker extends StatelessWidget {
  const _DestinoPinMarker();

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: AppColors.error,
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.error.withOpacity(0.5),
                blurRadius: 8,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: const Icon(
            Icons.flag_rounded,
            color: Colors.white,
            size: 18,
          ),
        ),
        CustomPaint(
          size: const Size(12, 8),
          painter: _PinTrianglePainter(color: AppColors.error),
        ),
      ],
    );
  }
}

class _PinTrianglePainter extends CustomPainter {
  final Color color;

  const _PinTrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final path = ui.Path();
    path.moveTo(size.width / 2, size.height);
    path.lineTo(0, 0);
    path.lineTo(size.width, 0);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_PinTrianglePainter old) => old.color != color;
}

class _PlaceCountBadge extends StatelessWidget {
  final int count;

  const _PlaceCountBadge({required this.count});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceMD,
        vertical: AppDimensions.spaceSM,
      ),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        '$count ${AppStrings.lugares}',
        style: AppTextStyles.label.copyWith(
          color: AppColors.textPrimary,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MapFab extends StatelessWidget {
  final String label;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _MapFab({
    required this.label,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMD,
          vertical: AppDimensions.spaceSM,
        ),
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
          boxShadow: [
            BoxShadow(
              color: color.withOpacity(0.4),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: Colors.white, size: 16),
            const SizedBox(width: 6),
            Text(
              label,
              style: AppTextStyles.labelSM.copyWith(
                color: Colors.white,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MapIconFab extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const _MapIconFab({required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          color: AppColors.background,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.12),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Icon(icon, color: AppColors.primary, size: 22),
      ),
    );
  }
}
