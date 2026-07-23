import '../../router/app_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/navi_category_chip.dart';
import '../../core/widgets/navi_image.dart';
import '../../domain/entities/lugar_entity.dart';
import '../providers/otros_providers.dart';
import 'lugar_form.dart';

class AdminMapaPage extends ConsumerWidget {
  const AdminMapaPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.adminDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded,
              color: Colors.white, size: 20),
          onPressed: () => context.go(Rutas.admin),
        ),
        title: Text(AppStrings.mapaGestion,
            style: AppTextStyles.h4.copyWith(color: Colors.white)),
      ),
      body: Column(
        children: const [
          _SearchAndFilters(),
          _AddPlaceButton(),
          Expanded(child: _PlacesList()),
        ],
      ),
      bottomNavigationBar: const _AdminBottomNav(),
    );
  }
}

class _AdminBottomNav extends ConsumerWidget {
  const _AdminBottomNav();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final location = GoRouterState.of(context).matchedLocation;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.adminDark,
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.2), blurRadius: 8),
        ],
      ),
      child: SafeArea(
        child: Row(
          children: [
            _AdminNavItem(
              icon: Icons.dashboard_rounded,
              label: AppStrings.dashboard,
              isActive: location == Rutas.admin,
              onTap: () => context.go(Rutas.admin),
            ),
            _AdminNavItem(
              icon: Icons.map_rounded,
              label: AppStrings.mapaGestion,
              isActive: location == Rutas.adminMapa,
              onTap: () => context.go(Rutas.adminMapa),
            ),
          ],
        ),
      ),
    );
  }
}

class _AdminNavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool isActive;
  final VoidCallback onTap;
  const _AdminNavItem({
    required this.icon,
    required this.label,
    required this.isActive,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            border: isActive
                ? const Border(
                    top: BorderSide(color: AppColors.primary, width: 2))
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon,
                  color: isActive ? AppColors.primary : Colors.white38,
                  size: 22),
              const SizedBox(height: 4),
              Text(label,
                  style: AppTextStyles.labelSM.copyWith(
                      color: isActive ? AppColors.primary : Colors.white38)),
            ],
          ),
        ),
      ),
    );
  }
}

class _SearchAndFilters extends ConsumerWidget {
  const _SearchAndFilters();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(AppDimensions.spaceLG,
          AppDimensions.spaceMD, AppDimensions.spaceLG, 0),
      child: Column(
        children: [
          Container(
            decoration: BoxDecoration(
              color: AppColors.surfaceGrey,
              borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
              border: Border.all(color: AppColors.border),
            ),
            child: TextField(
              onChanged: (v) =>
                  ref.read(consultaAdminProvider.notifier).state = v,
              style: AppTextStyles.body,
              decoration: const InputDecoration(
                hintText: 'Buscar lugar...',
                prefixIcon: Icon(Icons.search_rounded,
                    color: AppColors.textTertiary, size: 20),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                contentPadding: EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceLG,
                    vertical: AppDimensions.spaceMD),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Builder(builder: (_) {
            final selectedCat = ref.watch(categoriaAdminProvider);
            return NaviCategoryFilterBar(
              categories: AppStrings.categories,
              selectedCategory: selectedCat,
              onCategorySelected: (cat) =>
                  ref.read(categoriaAdminProvider.notifier).state = cat,
            );
          }),
          const SizedBox(height: AppDimensions.spaceMD),
        ],
      ),
    );
  }
}

class _AddPlaceButton extends ConsumerWidget {
  const _AddPlaceButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      color: AppColors.background,
      padding: const EdgeInsets.fromLTRB(AppDimensions.spaceLG, 0,
          AppDimensions.spaceLG, AppDimensions.spaceMD),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton.icon(
          onPressed: () => _showAddForm(context, ref),
          icon: const Icon(Icons.add_rounded, size: 18),
          label: const Text(AppStrings.agregarLugar),
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            padding:
                const EdgeInsets.symmetric(vertical: AppDimensions.spaceMD),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
          ),
        ),
      ),
    );
  }

  void _showAddForm(BuildContext context, WidgetRef ref) {
    ref.read(formularioLugarNotifierProvider.notifier).reiniciar();
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PlaceFormSheet(
        title: AppStrings.agregarNuevoLugar,
        child: LugarFormWidget(onSuccess: () => Navigator.pop(context)),
      ),
    );
  }
}

class _PlacesList extends ConsumerWidget {
  const _PlacesList();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final places = ref.watch(lugaresAdminFiltradosProvider);
    final placesAsync = ref.watch(lugaresAdminStreamProvider);

    return placesAsync.when(
      loading: () => ListView.builder(
        padding: const EdgeInsets.all(AppDimensions.spaceLG),
        itemCount: 4,
        itemBuilder: (_, __) => const Padding(
          padding: EdgeInsets.only(bottom: AppDimensions.spaceMD),
          child: ShimmerCard(height: 100),
        ),
      ),
      error: (e, _) => NaviErrorWidget(
        message: 'Error al cargar lugares',
        onRetry: () => ref.refresh(lugaresAdminStreamProvider),
      ),
      data: (_) {
        if (places.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.location_off_rounded,
                    size: 48, color: AppColors.textTertiary),
                const SizedBox(height: AppDimensions.spaceLG),
                Text('No hay lugares registrados', style: AppTextStyles.bodySM),
              ],
            ),
          );
        }
        return ListView.separated(
          padding: const EdgeInsets.all(AppDimensions.spaceLG),
          itemCount: places.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppDimensions.spaceSM),
          itemBuilder: (_, i) => _PlaceListTile(place: places[i]),
        );
      },
    );
  }
}

class _PlaceListTile extends ConsumerWidget {
  final LugarEntity place;
  const _PlaceListTile({required this.place});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        boxShadow: [
          BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 6,
              offset: const Offset(0, 2)),
        ],
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(AppDimensions.radiusMD),
              bottomLeft: Radius.circular(AppDimensions.radiusMD),
            ),
            child: NaviImage(
              imageData: place.urlImagen,
              width: 88,
              height: 88,
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceMD,
                  vertical: AppDimensions.spaceMD),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: place.estaActivo
                            ? AppColors.success
                            : AppColors.error,
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text(
                      place.estaActivo ? 'Activo' : 'Inactivo',
                      style: AppTextStyles.labelSM.copyWith(
                          color: place.estaActivo
                              ? AppColors.success
                              : AppColors.error),
                    ),
                    if (place.esDestacado) ...[
                      const SizedBox(width: 6),
                      const Icon(Icons.star_rounded,
                          size: 12, color: AppColors.warning),
                    ],
                  ]),
                  const SizedBox(height: 3),
                  Text(place.nombre,
                      style: AppTextStyles.labelLG,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
                  Text(place.categoria,
                      style: AppTextStyles.caption.copyWith(
                          color: AppColors.categoryColor(place.categoria),
                          fontWeight: FontWeight.w600)),
                  const SizedBox(height: 6),
                  Row(children: [
                    _ActionIconBtn(
                      icon: Icons.edit_outlined,
                      color: AppColors.primary,
                      onTap: () => _showEditForm(context, ref, place),
                    ),
                    const SizedBox(width: AppDimensions.spaceSM),
                    _ActionIconBtn(
                      icon: place.estaActivo
                          ? Icons.visibility_off_outlined
                          : Icons.visibility_outlined,
                      color: AppColors.textSecondary,
                      onTap: () => ref
                          .read(formularioLugarNotifierProvider.notifier)
                          .cambiarActivo(place.id, !place.estaActivo),
                    ),
                    const SizedBox(width: AppDimensions.spaceSM),
                    _ActionIconBtn(
                      icon: place.esDestacado
                          ? Icons.star_rounded
                          : Icons.star_border_rounded,
                      color: AppColors.warning,
                      onTap: () => ref
                          .read(formularioLugarNotifierProvider.notifier)
                          .cambiarDestacado(place.id, !place.esDestacado),
                    ),
                    const SizedBox(width: AppDimensions.spaceSM),
                    _ActionIconBtn(
                      icon: Icons.delete_outline_rounded,
                      color: AppColors.error,
                      onTap: () => _confirmDelete(context, ref, place),
                    ),
                  ]),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showEditForm(BuildContext ctx, WidgetRef ref, LugarEntity place) {
    ref.read(formularioLugarNotifierProvider.notifier).reiniciar();
    showModalBottomSheet(
      context: ctx,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => _PlaceFormSheet(
        title: AppStrings.editarLugar,
        child: LugarFormWidget(
            existingPlace: place, onSuccess: () => Navigator.pop(ctx)),
      ),
    );
  }

  Future<void> _confirmDelete(
      BuildContext ctx, WidgetRef ref, LugarEntity place) async {
    final confirmed = await showDialog<bool>(
      context: ctx,
      builder: (c) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
        title: const Text('Eliminar lugar'),
        content: Text(
            '¿Estás seguro de que quieres eliminar "${place.nombre}"? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(c, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      final ok = await ref
          .read(formularioLugarNotifierProvider.notifier)
          .eliminar(place.id);
      if (ctx.mounted) {
        ScaffoldMessenger.of(ctx).showSnackBar(SnackBar(
          content: Text(ok ? '${place.nombre} eliminado' : 'Error al eliminar'),
          backgroundColor: ok ? AppColors.primary : AppColors.error,
        ));
      }
    }
  }
}

class _ActionIconBtn extends StatelessWidget {
  final IconData icon;
  final Color color;
  final VoidCallback onTap;
  const _ActionIconBtn(
      {required this.icon, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
        ),
        child: Icon(icon, size: 16, color: color),
      ),
    );
  }
}

class _PlaceFormSheet extends StatelessWidget {
  final String title;
  final Widget child;
  const _PlaceFormSheet({required this.title, required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: MediaQuery.of(context).size.height * 0.92,
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius)),
      ),
      child: Column(
        children: [
          Container(
            margin: const EdgeInsets.symmetric(vertical: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
                color: AppColors.border,
                borderRadius: BorderRadius.circular(2)),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceLG,
                vertical: AppDimensions.spaceXS),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(title, style: AppTextStyles.h4),
                IconButton(
                  icon: const Icon(Icons.close_rounded,
                      color: AppColors.textSecondary),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          const Divider(height: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}
