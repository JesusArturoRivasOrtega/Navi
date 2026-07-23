import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../domain/repositories/otros_repositories.dart';
import '../../router/app_router.dart';
import '../providers/auth_provider.dart';
import '../providers/otros_providers.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(estadisticasProvider);
    final usuario = ref.watch(usuarioActualProvider);

    return Scaffold(
      backgroundColor: AppColors.surfaceGrey,
      appBar: AppBar(
        backgroundColor: AppColors.adminDark,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => context.go(Rutas.mapa),
        ),
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.panelAdministracion,
              style: AppTextStyles.h4.copyWith(color: Colors.white),
            ),
            Text(
              'Secretaría de Turismo · México',
              style: AppTextStyles.caption.copyWith(color: Colors.white60),
            ),
          ],
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: AppDimensions.spaceLG),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: AppColors.primary,
              child: Text(
                usuario?.nombreCompleto.isNotEmpty == true
                    ? usuario!.nombreCompleto[0].toUpperCase()
                    : 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
      body: statsAsync.when(
        loading: () => const NaviLoadingIndicator(),
        error: (e, _) => NaviErrorWidget(
          message: 'Error al cargar estadísticas',
          onRetry: () => ref.refresh(estadisticasProvider),
        ),
        data: (stats) => _DashboardContent(stats: stats),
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
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.2),
            blurRadius: 8,
          ),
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
                    top: BorderSide(
                      color: AppColors.primary,
                      width: 2,
                    ),
                  )
                : null,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                icon,
                color: isActive ? AppColors.primary : Colors.white38,
                size: 22,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: AppTextStyles.labelSM.copyWith(
                  color: isActive ? AppColors.primary : Colors.white38,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashboardContent extends StatelessWidget {
  final EstadisticasAdmin stats;

  const _DashboardContent({required this.stats});

  String _trendText(List<double> values) {
    if (values.length < 2) return 'Sin histórico';

    final actual = values.isNotEmpty ? values.last : 0;
    final previo = values.length >= 2 ? values[values.length - 2] : 0;

    if (previo == 0 && actual == 0) return 'Sin cambios';
    if (previo == 0 && actual > 0) return 'Nuevo crecimiento';

    final delta = ((actual - previo) / previo) * 100;
    final sign = delta >= 0 ? '+' : '';
    return '$sign${delta.toStringAsFixed(0)}% vs mes anterior';
  }

  @override
  Widget build(BuildContext context) {
    final visitasData =
        stats.visitasMensuales.map((m) => m.visitas.toDouble()).toList();
    final visitasLabels = stats.visitasMensuales.map((m) => m.mes).toList();

    final publicacionesData = stats.publicacionesMensuales
        .map((m) => m.publicaciones.toDouble())
        .toList();
    final publicacionesLabels =
        stats.publicacionesMensuales.map((m) => m.mes).toList();

    return ListView(
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      children: [
        _WelcomeBanner(stats: stats),
        const SizedBox(height: AppDimensions.spaceLG),
        LayoutBuilder(
          builder: (context, constraints) {
            final isCompact = constraints.maxWidth < 380;

            return GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 2,
              mainAxisSpacing: AppDimensions.spaceMD,
              crossAxisSpacing: AppDimensions.spaceMD,
              childAspectRatio: isCompact ? 1.08 : 1.22,
              children: [
                _KpiCard(
                  icon: Icons.location_on_rounded,
                  value: stats.lugaresActivos.toString(),
                  label: AppStrings.lugaresActivos,
                  trend: 'Activos actualmente',
                  color: AppColors.primary,
                ),
                _KpiCard(
                  icon: Icons.people_rounded,
                  value: DateFormatter.formatNumber(stats.usuariosRegistrados),
                  label: AppStrings.usuariosRegistrados,
                  trend: 'Registros acumulados',
                  color: AppColors.info,
                ),
                _KpiCard(
                  icon: Icons.photo_library_rounded,
                  value: DateFormatter.formatNumber(stats.totalPublicaciones),
                  label: 'Publicaciones',
                  trend: '${stats.nuevasPublicaciones} hoy',
                  color: AppColors.catArqueologia,
                ),
                _KpiCard(
                  icon: Icons.visibility_rounded,
                  value: DateFormatter.formatNumber(stats.visitasTotales),
                  label: AppStrings.visitasTotales,
                  trend: '${stats.visitasHoy} hoy',
                  color: AppColors.catIglesias,
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppDimensions.spaceLG),
        _ChartCard(
          title: 'Visitas mensuales',
          badge: _trendText(visitasData),
          badgeColor: AppColors.primary,
          child: _LineChartWidget(
            data: visitasData,
            labels: visitasLabels,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: AppDimensions.spaceLG),
        _ChartCard(
          title: 'Publicaciones de usuarios',
          badge: _trendText(publicacionesData),
          badgeColor: AppColors.catIglesias,
          child: _BarChartWidget(
            data: publicacionesData,
            labels: publicacionesLabels,
          ),
        ),
      ],
    );
  }
}

class _WelcomeBanner extends StatelessWidget {
  final EstadisticasAdmin stats;

  const _WelcomeBanner({required this.stats});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      decoration: BoxDecoration(
        color: AppColors.adminDark,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Resumen general',
            style: AppTextStyles.h3.copyWith(color: Colors.white),
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            'Hoy van ${stats.visitasHoy} visitas y ${stats.nuevasPublicaciones} publicaciones nuevas.',
            style: AppTextStyles.bodyWhite,
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          Text(
            'Calificación promedio: ${stats.calificacionPromedio.toStringAsFixed(1)} ★',
            style: AppTextStyles.captionWhite,
          ),
        ],
      ),
    );
  }
}

class _KpiCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final String trend;
  final Color color;

  const _KpiCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.trend,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: const BoxConstraints(minHeight: 152),
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 22),
          const SizedBox(height: AppDimensions.spaceMD),
          Text(
            value,
            style: AppTextStyles.h2.copyWith(fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 2),
          Text(
            label,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.bodySM.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            trend,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.labelSM.copyWith(
              color: AppColors.primary,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _ChartCard extends StatelessWidget {
  final String title;
  final String badge;
  final Color badgeColor;
  final Widget child;

  const _ChartCard({
    required this.title,
    required this.badge,
    required this.badgeColor,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppDimensions.spaceLG),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppTextStyles.h3.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: AppDimensions.spaceSM),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppDimensions.spaceMD,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(alpha: 0.12),
                    borderRadius:
                        BorderRadius.circular(AppDimensions.radiusFull),
                  ),
                  child: Text(
                    badge,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: AppTextStyles.labelSM.copyWith(
                      color: badgeColor,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          child,
        ],
      ),
    );
  }
}

class _LineChartWidget extends StatelessWidget {
  final List<double> data;
  final List<String> labels;
  final Color color;

  const _LineChartWidget({
    required this.data,
    required this.labels,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox(height: 160);

    final maxY = (data.reduce((a, b) => a > b ? a : b) * 1.2).clamp(5, 999999);

    final spots = data.asMap().entries.map((e) {
      return FlSpot(e.key.toDouble(), e.value);
    }).toList();

    return SizedBox(
      height: 160,
      child: LineChart(
        LineChartData(
          minY: 0,
          maxY: maxY.toDouble(),
          gridData: FlGridData(
            show: true,
            drawVerticalLine: false,
            horizontalInterval: maxY.toDouble() / 4,
            getDrawingHorizontalLine: (_) => const FlLine(
              color: AppColors.borderLight,
              strokeWidth: 1,
            ),
          ),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, meta) {
                  final i = value.toInt();
                  if (i >= 0 && i < labels.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(labels[i], style: AppTextStyles.labelSM),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          lineBarsData: [
            LineChartBarData(
              spots: spots,
              isCurved: true,
              color: color,
              barWidth: 2.5,
              dotData: const FlDotData(show: false),
              belowBarData: BarAreaData(
                show: true,
                color: color.withValues(alpha: 0.10),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BarChartWidget extends StatelessWidget {
  final List<double> data;
  final List<String> labels;

  const _BarChartWidget({
    required this.data,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    if (data.isEmpty) return const SizedBox(height: 120);

    final maxY = (data.reduce((a, b) => a > b ? a : b) * 1.2).clamp(5, 999999);

    return SizedBox(
      height: 140,
      child: BarChart(
        BarChartData(
          minY: 0,
          maxY: maxY.toDouble(),
          gridData: const FlGridData(show: false),
          borderData: FlBorderData(show: false),
          titlesData: FlTitlesData(
            leftTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            topTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            rightTitles:
                const AxisTitles(sideTitles: SideTitles(showTitles: false)),
            bottomTitles: AxisTitles(
              sideTitles: SideTitles(
                showTitles: true,
                interval: 1,
                getTitlesWidget: (value, _) {
                  final i = value.toInt();
                  if (i >= 0 && i < labels.length) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Text(labels[i], style: AppTextStyles.labelSM),
                    );
                  }
                  return const SizedBox.shrink();
                },
              ),
            ),
          ),
          barGroups: data.asMap().entries.map((e) {
            return BarChartGroupData(
              x: e.key,
              barRods: [
                BarChartRodData(
                  toY: e.value,
                  color: AppColors.catIglesias,
                  width: 16,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(4),
                  ),
                ),
              ],
            );
          }).toList(),
        ),
      ),
    );
  }
}
