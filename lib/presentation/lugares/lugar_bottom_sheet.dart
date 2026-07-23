import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_image.dart';
import '../../data/sources/lugares_datasource.dart';
import '../../domain/entities/lugar_entity.dart';
import '../providers/mapa_provider.dart';

class LugarBottomSheet extends ConsumerStatefulWidget {
  final LugarEntity place;

  const LugarBottomSheet({
    super.key,
    required this.place,
  });

  @override
  ConsumerState<LugarBottomSheet> createState() => _LugarBottomSheetState();
}

class _LugarBottomSheetState extends ConsumerState<LugarBottomSheet> {
  bool _isVisited = false;
  double _miCalificacion = 0.0;
  double _calificacionPromedioActual = 0.0;
  int _totalResenasActual = 0;
  bool _loadingCalificacion = false;
  bool _updatingVisited = false;

  late final LugaresDataSourceImpl _lugaresDataSource;

  @override
  void initState() {
    super.initState();
    _lugaresDataSource = LugaresDataSourceImpl(
      firestore: FirebaseFirestore.instance,
      auth: FirebaseAuth.instance,
    );
    _calificacionPromedioActual = widget.place.calificacion;
    _totalResenasActual = widget.place.totalResenas;
    _sincronizarEstadoLugar();
  }


  Future<DocumentSnapshot<Map<String, dynamic>>?> _getDocFromServer(
      DocumentReference<Map<String, dynamic>> ref,
      ) async {
    try {
      return await ref.get(const GetOptions(source: Source.server));
    } catch (_) {
      try {
        return await ref.get(const GetOptions(source: Source.cache));
      } catch (_) {
        return null;
      }
    }
  }

  Future<void> _sincronizarEstadoLugar() async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    if (mounted) setState(() => _loadingCalificacion = true);

    try {
      final userDoc = await _getDocFromServer(
        FirebaseFirestore.instance.collection('users').doc(uid),
      );

      final visitedIds =
      List<String>.from(userDoc?.data()?['visitedPlaceIds'] ?? []);
      final isVisited = visitedIds.contains(widget.place.id);

      double miCalificacion = 0.0;
      if (isVisited) {
        miCalificacion = await _lugaresDataSource
            .obtenerMiCalificacion(widget.place.id) ??
            0.0;
      }

      LugarEntity lugarActualizado;
      try {
        lugarActualizado =
        await _lugaresDataSource.obtenerLugarPorId(widget.place.id);
      } catch (_) {
        lugarActualizado = widget.place;
      }

      if (!mounted) return;
      setState(() {
        _isVisited = isVisited;
        _miCalificacion = miCalificacion;
        _calificacionPromedioActual = lugarActualizado.calificacion;
        _totalResenasActual = lugarActualizado.totalResenas;
        _loadingCalificacion = false;
      });
    } catch (_) {
      if (mounted) setState(() => _loadingCalificacion = false);
    }
  }


  Future<void> _handleVisited() async {
    if (_updatingVisited) return;

    setState(() => _updatingVisited = true);

    try {
      if (_isVisited) {
        final confirmar = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
            ),
            title: const Text('¿No lo has visitado?'),
            content: Text(
              '¿Quieres quitar "${widget.place.nombre}" de tus lugares visitados?',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                style: TextButton.styleFrom(foregroundColor: AppColors.error),
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text('Sí, quitar'),
              ),
            ],
          ),
        );

        if (confirmar != true) {
          if (mounted) setState(() => _updatingVisited = false);
          return;
        }

        if (mounted) {
          setState(() {
            _isVisited = false;
            _miCalificacion = 0.0;
          });
        }

        await _lugaresDataSource.desmarcarVisitado(widget.place.id);
      } else {
        if (mounted) setState(() => _isVisited = true);

        await _lugaresDataSource.marcarComoVisitado(widget.place.id);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                  '¡${widget.place.nombre} marcado como visitado!'),
              backgroundColor: AppColors.primary,
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }

      await _sincronizarEstadoLugar();
    } catch (e) {
      if (!mounted) return;
      await _sincronizarEstadoLugar();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('No se pudo actualizar el estado de visita: $e'),
          backgroundColor: AppColors.error,
        ),
      );
    } finally {
      if (mounted) setState(() => _updatingVisited = false);
    }
  }

  Future<void> _handleCalificacion(double valor) async {
    if (!_isVisited) return; // Guard: only allow rating after visit.

    try {
      if (mounted) setState(() => _loadingCalificacion = true);

      await _lugaresDataSource.calificarLugar(widget.place.id, valor);

      if (mounted) setState(() => _miCalificacion = valor);

      LugarEntity lugarActualizado;
      try {
        lugarActualizado =
        await _lugaresDataSource.obtenerLugarPorId(widget.place.id);
      } catch (_) {
        lugarActualizado = widget.place;
      }

      if (!mounted) return;
      setState(() {
        _calificacionPromedioActual = lugarActualizado.calificacion;
        _totalResenasActual = lugarActualizado.totalResenas;
        _loadingCalificacion = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Calificación guardada correctamente'),
          backgroundColor: AppColors.primary,
        ),
      );
    } catch (_) {
      if (mounted) setState(() => _loadingCalificacion = false);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar la calificación'),
          backgroundColor: AppColors.error,
        ),
      );
    }
  }

  void _handleNavigation() {
    Navigator.pop(context);
    ref.read(mapaNotifierProvider.notifier).iniciarNavegacion(widget.place);
  }


  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.6,
      minChildSize: 0.35,
      maxChildSize: 0.95,
      expand: false,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimensions.sheetRadius),
            ),
          ),
          child: SingleChildScrollView(
            controller: scrollController,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHandle(),
                _buildImage(),
                _buildContent(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHandle() {
    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: AppDimensions.spaceMD),
        width: AppDimensions.sheetHandleWidth,
        height: AppDimensions.sheetHandleHeight,
        decoration: BoxDecoration(
          color: AppColors.border,
          borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        ),
      ),
    );
  }

  Widget _buildImage() {
    return Stack(
      children: [
        NaviImage(
          imageData: widget.place.urlImagen,
          height: 200,
          width: double.infinity,
          fit: BoxFit.cover,
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(AppDimensions.radiusLG),
            topRight: Radius.circular(AppDimensions.radiusLG),
          ),
        ),
        Positioned(
          top: AppDimensions.spaceMD,
          right: AppDimensions.spaceMD,
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceSM,
              vertical: AppDimensions.spaceXS,
            ),
            decoration: BoxDecoration(
              color: AppColors.background.withValues(alpha: 0.95),
              borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.star_rounded,
                  color: AppColors.warning,
                  size: 16,
                ),
                const SizedBox(width: 4),
                Text(
                  _calificacionPromedioActual.toStringAsFixed(1),
                  style: AppTextStyles.labelLG,
                ),
                const SizedBox(width: 4),
                Text(
                  '($_totalResenasActual)',
                  style: AppTextStyles.bodySM,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildContent() {
    final mostrarHistoria = widget.place.contextoHistorico != null &&
        widget.place.contextoHistorico!.trim().isNotEmpty &&
        widget.place.contextoHistorico!.trim() !=
            widget.place.descripcion.trim();

    return Padding(
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  widget.place.nombre,
                  style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSM),
              _CategoryBadge(label: widget.place.categoria),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Row(
            children: [
              Expanded(
                child: Text(widget.place.direccion, style: AppTextStyles.bodySM),
              ),
              const SizedBox(width: AppDimensions.spaceMD),
              _RatingDisplay(rating: _calificacionPromedioActual),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceXS),
          Text(
            '$_totalResenasActual ${AppStrings.resenas}',
            style: AppTextStyles.bodySM,
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          if (widget.place.etiquetas.isNotEmpty) ...[
            Wrap(
              spacing: AppDimensions.spaceSM,
              runSpacing: AppDimensions.spaceSM,
              children: widget.place.etiquetas
                  .map((t) => _TagChip(label: t))
                  .toList(),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
          ],
          Text(
            widget.place.descripcion,
            style: AppTextStyles.body.copyWith(height: 1.6),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          if (mostrarHistoria) ...[
            _InfoSection(
              icon: Icons.history_edu_outlined,
              title: AppStrings.historia,
              content: widget.place.contextoHistorico!,
              backgroundColor: const Color(0xFFFFF8E1),
              titleColor: const Color(0xFF92400E),
            ),
            const SizedBox(height: AppDimensions.spaceLG),
          ],
          _InfoSection(
            icon: Icons.schedule_rounded,
            title: AppStrings.horario,
            content: widget.place.horario,
            backgroundColor: AppColors.primaryLight,
            titleColor: AppColors.primaryDark,
          ),
          const SizedBox(height: AppDimensions.space2XL),

          NaviButton(
            label: _isVisited ? '✓ Visitado' : 'Visité',
            variant: _isVisited
                ? NaviButtonVariant.secondary
                : NaviButtonVariant.outline,
            onPressed: _updatingVisited ? null : _handleVisited,
            isLoading: _updatingVisited,
            height: 48,
            icon: _isVisited
                ? Icons.check_circle_rounded
                : Icons.check_circle_outline_rounded,
          ),

          AnimatedSize(
            duration: const Duration(milliseconds: 300),
            curve: Curves.easeInOut,
            child: _isVisited
                ? (_loadingCalificacion
                ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
                : _buildRatingPanel())
                : const SizedBox.shrink(),
          ),

          const SizedBox(height: AppDimensions.spaceMD),
          NaviButton(
            label: AppStrings.comoLlegar,
            onPressed: _handleNavigation,
            icon: Icons.navigation_rounded,
          ),
          const SizedBox(height: AppDimensions.spaceLG),
        ],
      ),
    );
  }

  Widget _buildRatingPanel() {
    return Container(
      margin: const EdgeInsets.only(top: AppDimensions.spaceMD),
      padding: const EdgeInsets.all(AppDimensions.spaceMD),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
        border: Border.all(color: AppColors.primary.withValues(alpha: 0.2)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            _miCalificacion > 0
                ? '¡Gracias por calificar!'
                : 'Califica este lugar',
            style: AppTextStyles.labelLG.copyWith(color: AppColors.primaryDark),
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (i) {
              final estrella = i + 1;
              return GestureDetector(
                onTap: () => _handleCalificacion(estrella.toDouble()),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  child: Icon(
                    estrella <= _miCalificacion
                        ? Icons.star_rounded
                        : Icons.star_border_rounded,
                    color: AppColors.warning,
                    size: 36,
                  ),
                ),
              );
            }),
          ),
          if (_miCalificacion > 0) ...[
            const SizedBox(height: AppDimensions.spaceXS),
            Center(
              child: Text(
                _labelCalificacion(_miCalificacion),
                style:
                AppTextStyles.bodySM.copyWith(color: AppColors.primaryDark),
              ),
            ),
          ],
        ],
      ),
    );
  }

  String _labelCalificacion(double v) {
    if (v <= 1) return 'Muy malo';
    if (v <= 2) return 'Malo';
    if (v <= 3) return 'Regular';
    if (v <= 4) return 'Bueno';
    return '¡Excelente!';
  }
}


class _CategoryBadge extends StatelessWidget {
  final String label;
  const _CategoryBadge({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceSM,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.primaryLight,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSM.copyWith(
          color: AppColors.primaryDark,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _RatingDisplay extends StatelessWidget {
  final double rating;
  const _RatingDisplay({required this.rating});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(Icons.star_rounded, color: AppColors.warning, size: 16),
        const SizedBox(width: 4),
        Text(rating.toStringAsFixed(1), style: AppTextStyles.labelLG),
      ],
    );
  }
}

class _InfoSection extends StatelessWidget {
  final IconData icon;
  final String title;
  final String content;
  final Color backgroundColor;
  final Color titleColor;

  const _InfoSection({
    required this.icon,
    required this.title,
    required this.content,
    required this.backgroundColor,
    required this.titleColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 20, color: titleColor),
              const SizedBox(width: AppDimensions.spaceSM),
              Text(
                title,
                style: AppTextStyles.labelLG.copyWith(color: titleColor),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            content,
            style: AppTextStyles.body.copyWith(
              height: 1.6,
              color: titleColor.withValues(alpha: 0.85),
            ),
          ),
        ],
      ),
    );
  }
}

class _TagChip extends StatelessWidget {
  final String label;
  const _TagChip({required this.label});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceSM,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: AppColors.surfaceGrey,
        borderRadius: BorderRadius.circular(AppDimensions.radiusFull),
        border: Border.all(color: AppColors.border),
      ),
      child: Text(
        label,
        style: AppTextStyles.labelSM.copyWith(
          color: AppColors.textSecondary,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}