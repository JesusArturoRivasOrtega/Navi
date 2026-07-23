import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/navi_logo.dart';
import '../providers/auth_provider.dart';
import '../providers/otros_providers.dart';
import '../search/search_page.dart';
import 'crear_publicacion_sheet.dart';
import 'publicacion_card.dart';
import 'tendencias_grid.dart';

class FeedPage extends ConsumerWidget {
  const FeedPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedTab = ref.watch(feedTabProvider);
    final isAuth = ref.watch(estaAutenticadoProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      floatingActionButton: isAuth
          ? FloatingActionButton(
              onPressed: () => _showCreatePost(context),
              backgroundColor: AppColors.primary,
              elevation: 4,
              child:
                  const Icon(Icons.add_rounded, color: Colors.white, size: 28),
            )
          : null,
      body: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          SliverAppBar(
            backgroundColor: AppColors.background,
            elevation: 0,
            floating: true,
            snap: true,
            pinned: false,
            titleSpacing: AppDimensions.spaceLG,
            title: Row(
              children: [
                const NaviLogo(size: 36),
                const SizedBox(width: AppDimensions.spaceSM),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(AppStrings.appName,
                        style: AppTextStyles.h3
                            .copyWith(color: AppColors.primary)),
                    Text(AppStrings.appTagline, style: AppTextStyles.caption),
                  ],
                ),
              ],
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.search_rounded,
                    color: AppColors.textPrimary),
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => const SearchPage()),
                  );
                },
              ),
            ],
            bottom: _FeedTabBar(
              selectedTab: selectedTab,
              onTabChanged: (tab) =>
                  ref.read(feedTabProvider.notifier).state = tab,
            ),
          ),
        ],
        body: selectedTab == FeedTab.paraTi
            ? const _ParaTiTab()
            : const TendenciasGrid(),
      ),
    );
  }

  void _showCreatePost(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const CrearPublicacionSheet(),
    );
  }
}


class _FeedTabBar extends StatelessWidget implements PreferredSizeWidget {
  final FeedTab selectedTab;
  final void Function(FeedTab) onTabChanged;

  const _FeedTabBar({
    required this.selectedTab,
    required this.onTabChanged,
  });

  @override
  Size get preferredSize => const Size.fromHeight(44);

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 44,
      color: AppColors.background,
      child: Row(
        children: [
          const SizedBox(width: AppDimensions.spaceLG),
          _TabItem(
            label: AppStrings.paraTi,
            isSelected: selectedTab == FeedTab.paraTi,
            onTap: () => onTabChanged(FeedTab.paraTi),
          ),
          const SizedBox(width: AppDimensions.spaceLG),
          _TabItem(
            label: AppStrings.tendencias,
            isSelected: selectedTab == FeedTab.tendencias,
            onTap: () => onTabChanged(FeedTab.tendencias),
          ),
        ],
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _TabItem({
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceMD,
          vertical: AppDimensions.spaceSM,
        ),
        decoration: BoxDecoration(
          border: isSelected
              ? const Border(
                  bottom: BorderSide(color: AppColors.primary, width: 2.5),
                )
              : null,
        ),
        child: Text(
          label,
          style: AppTextStyles.labelLG.copyWith(
            color: isSelected ? AppColors.primary : AppColors.textSecondary,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }
}


class _ParaTiTab extends ConsumerStatefulWidget {
  const _ParaTiTab();

  @override
  ConsumerState<_ParaTiTab> createState() => _ParaTiTabState();
}

class _ParaTiTabState extends ConsumerState<_ParaTiTab> {
  Timer? _retryTimer;

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  void _retry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    ref.invalidate(feedStreamProvider);
  }

  void _scheduleAutoRetry() {
    if (_retryTimer != null) return;
    _retryTimer = Timer(const Duration(seconds: 3), _retry);
  }

  @override
  Widget build(BuildContext context) {
    final feedAsync = ref.watch(feedStreamProvider);

    if (!feedAsync.hasError) {
      _retryTimer?.cancel();
      _retryTimer = null;
    }

    return feedAsync.when(
      loading: () => ListView.builder(
        itemCount: 3,
        itemBuilder: (_, __) => const _PostShimmer(),
      ),
      error: (error, _) {
        _scheduleAutoRetry();
        return NaviErrorWidget(
          message: 'No se pudo cargar el feed.\n$error',
          onRetry: _retry,
        );
      },
      data: (posts) {
        if (posts.isEmpty) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: AppColors.primaryLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(Icons.camera_alt_outlined,
                      size: 40, color: AppColors.primary),
                ),
                const SizedBox(height: AppDimensions.spaceLG),
                Text(
                  'No hay publicaciones aún',
                  style: AppTextStyles.h4,
                ),
                const SizedBox(height: AppDimensions.spaceSM),
                Text(
                  '¡Sé el primero en compartir!\nToca el botón + para publicar',
                  style: AppTextStyles.bodySM,
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          );
        }
        return ListView.builder(
          padding: EdgeInsets.zero,
          itemCount: posts.length,
          itemBuilder: (_, index) => PublicacionCard(post: posts[index]),
        );
      },
    );
  }
}


class _PostShimmer extends StatelessWidget {
  const _PostShimmer();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceLG),
          child: Row(
            children: [
              const ShimmerCard(height: 40, width: 40, borderRadius: 20),
              const SizedBox(width: AppDimensions.spaceMD),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: const [
                  ShimmerCard(height: 13, width: 120),
                  SizedBox(height: 5),
                  ShimmerCard(height: 11, width: 80),
                ],
              ),
            ],
          ),
        ),
        const AspectRatio(
          aspectRatio: 1.0,
          child: ShimmerCard(height: double.infinity, borderRadius: 0),
        ),
        Padding(
          padding: const EdgeInsets.all(AppDimensions.spaceLG),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              ShimmerCard(height: 12, width: 160),
              SizedBox(height: AppDimensions.spaceSM),
              ShimmerCard(height: 12, width: 240),
            ],
          ),
        ),
        const Divider(height: 1),
      ],
    );
  }
}
