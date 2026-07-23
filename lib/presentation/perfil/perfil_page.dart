import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/constants/app_strings.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/navi_image.dart';
import '../../domain/entities/perfil_entity.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../feed/publicacion_card.dart';
import '../pages/seguidores_siguiendo_page.dart';
import '../providers/mapa_provider.dart' show lugaresStreamProvider;
import '../providers/otros_providers.dart'
    show
        perfilConLogrosProvider,
        perfilStreamProvider,
        publicacionesGuardadasProvider,
        publicacionesUsuarioProvider;
import 'logro_badge.dart';
import 'viewmodels/perfil_page_view_model.dart';

class PerfilPage extends ConsumerWidget {
  const PerfilPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(perfilConLogrosProvider);

    if (profileAsync == null) {
      final loading = ref.watch(perfilStreamProvider);
      return loading.when(
        loading: () => const Scaffold(body: NaviLoadingIndicator()),
        error: (e, _) => Scaffold(
          body: NaviErrorWidget(message: 'Error al cargar perfil: $e'),
        ),
        data: (profile) {
          if (profile == null) {
            return const Scaffold(
              body: Center(child: Text('Perfil no disponible')),
            );
          }
          return _ProfileView(profile: profile);
        },
      );
    }

    return _ProfileView(profile: profileAsync);
  }
}

class _ProfileView extends ConsumerWidget {
  final PerfilEntity profile;

  const _ProfileView({required this.profile});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: NestedScrollView(
          headerSliverBuilder: (_, __) => [
            _buildSliverHeader(context, ref),
          ],
          body: _buildBody(),
        ),
      ),
    );
  }

  Widget _buildSliverHeader(BuildContext context, WidgetRef ref) {
    final bio = (profile.biografia ?? '').trim();
    final ubicacion = (profile.ubicacion ?? '').trim();
    final avatarBytes = Base64ImageHelper.tryDecode(profile.urlFoto);
    final viewModel = ref.watch(perfilPageViewModelProvider);

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spaceLG,
                AppDimensions.spaceMD,
                AppDimensions.spaceLG,
                AppDimensions.spaceSM,
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      profile.nombreUsuario.isNotEmpty
                          ? profile.nombreUsuario
                          : '@usuario',
                      style: AppTextStyles.h3.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: AppColors.surfaceGrey,
                      shape: BoxShape.circle,
                      border: Border.all(color: AppColors.borderLight),
                    ),
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(
                        Icons.settings_outlined,
                        size: 18,
                        color: AppColors.textSecondary,
                      ),
                      onPressed: () => viewModel.handleLogout(context, ref),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.primary,
                          width: 2,
                        ),
                      ),
                      child: CircleAvatar(
                        radius: 36,
                        backgroundColor: AppColors.primaryLight,
                        backgroundImage: avatarBytes != null
                            ? MemoryImage(avatarBytes)
                            : null,
                        child: avatarBytes == null
                            ? Text(
                                profile.nombreCompleto.isNotEmpty
                                    ? profile.nombreCompleto[0].toUpperCase()
                                    : '?',
                                style: AppTextStyles.h2.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w800,
                                ),
                              )
                            : null,
                      ),
                    ),
                    Positioned(
                      right: -2,
                      bottom: -2,
                      child: Container(
                        width: 22,
                        height: 22,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.white, width: 2),
                        ),
                        child: const Icon(
                          Icons.check_rounded,
                          size: 12,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(width: AppDimensions.spaceLG),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.nombreCompleto.isNotEmpty
                            ? profile.nombreCompleto
                            : 'Nombre no disponible',
                        style: AppTextStyles.labelLG.copyWith(
                          fontSize: 15,
                          color: AppColors.textPrimary,
                        ),
                      ),
                      if (ubicacion.isNotEmpty) ...[
                        const SizedBox(height: 2),
                        Row(
                          children: [
                            const Icon(
                              Icons.location_on_outlined,
                              size: 14,
                              color: AppColors.primary,
                            ),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                ubicacion,
                                style: AppTextStyles.bodySM.copyWith(
                                  color: AppColors.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                      if (bio.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          bio,
                          style: AppTextStyles.bodySM.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Container(
              padding: const EdgeInsets.symmetric(
                vertical: AppDimensions.spaceLG,
                horizontal: AppDimensions.spaceMD,
              ),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _StatColumn(
                      value: DateFormatter.formatNumber(profile.totalFotos),
                      label: AppStrings.fotos,
                    ),
                  ),
                  Expanded(
                    child: _StatColumn(
                      value:
                          DateFormatter.formatNumber(profile.totalSeguidores),
                      label: AppStrings.seguidores,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SeguidoresSiguiendoPage(
                              idUsuario: profile.id,
                              tipo: TipoListaSocial.seguidores,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: _StatColumn(
                      value: DateFormatter.formatNumber(profile.totalSiguiendo),
                      label: AppStrings.siguiendo,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SeguidoresSiguiendoPage(
                              idUsuario: profile.id,
                              tipo: TipoListaSocial.siguiendo,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: _StatColumn(
                      value: DateFormatter.formatNumber(profile.totalLikes),
                      label: AppStrings.likes,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: SizedBox(
              width: double.infinity,
              height: 42,
              child: OutlinedButton.icon(
                onPressed: () => viewModel.showEditSheet(context, profile),
                icon: const Icon(Icons.edit_outlined, size: 16),
                label: const Text(AppStrings.editarPerfil),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.textPrimary,
                  backgroundColor: Colors.white,
                  side: const BorderSide(color: AppColors.border),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
                  ),
                  textStyle: AppTextStyles.labelLG.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Text(
              AppStrings.logros,
              style: AppTextStyles.label.copyWith(
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          LogrosRow(achievements: profile.logros),
          const SizedBox(height: AppDimensions.spaceLG),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  AppStrings.lugaresVisitados,
                  style: AppTextStyles.h3.copyWith(
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                TextButton(
                  onPressed: () {},
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.zero,
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  child: Text(
                    AppStrings.verTodos,
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppDimensions.spaceSM),
          _VisitedPlacesList(
            visitedIds: profile.idsLugaresVisitados,
          ),
          const SizedBox(height: AppDimensions.spaceLG),
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Container(
              height: 46,
              decoration: BoxDecoration(
                color: AppColors.surfaceGrey,
                borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
              ),
              child: TabBar(
                dividerColor: Colors.transparent,
                indicator: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppDimensions.radiusLG),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textTertiary,
                tabs: const [
                  Tab(icon: Icon(Icons.grid_on_rounded, size: 20)),
                  Tab(icon: Icon(Icons.bookmark_border_rounded, size: 20)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
        ],
      ),
    );
  }

  Widget _buildBody() {
    return TabBarView(
      children: [
        _UploadedPostsGrid(userId: profile.id),
        _SavedPostsGrid(userId: profile.id),
      ],
    );
  }
}

class _StatColumn extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatColumn({
    required this.value,
    required this.label,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: AppTextStyles.h3.copyWith(
            fontSize: 18,
            fontWeight: FontWeight.w800,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: AppTextStyles.labelSM.copyWith(
            color: AppColors.textTertiary,
          ),
        ),
      ],
    );

    if (onTap == null) return content;

    return InkWell(
      borderRadius: BorderRadius.circular(AppDimensions.radiusMD),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceXS,
          vertical: AppDimensions.spaceXS,
        ),
        child: content,
      ),
    );
  }
}

class _VisitedPlacesList extends ConsumerWidget {
  final List<String> visitedIds;

  const _VisitedPlacesList({required this.visitedIds});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final placesAsync = ref.watch(lugaresStreamProvider);

    return placesAsync.when(
      loading: () => const SizedBox(
        height: 80,
        child: Center(
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      ),
      error: (_, __) => const SizedBox.shrink(),
      data: (allPlaces) {
        final visited =
            allPlaces.where((p) => visitedIds.contains(p.id)).toList();

        if (visited.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            child: Text(
              'Aún no has visitado ningún lugar. ¡Explora el mapa!',
              style: AppTextStyles.bodySM,
            ),
          );
        }

        return SizedBox(
          height: 88,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: AppDimensions.spaceLG,
            ),
            itemCount: visited.length,
            separatorBuilder: (_, __) =>
                const SizedBox(width: AppDimensions.spaceSM),
            itemBuilder: (_, i) {
              final place = visited[i];
              final bytes = Base64ImageHelper.tryDecode(place.urlImagen);

              return Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
                    child: bytes != null
                        ? Image.memory(
                            bytes,
                            width: 64,
                            height: 64,
                            fit: BoxFit.cover,
                            gaplessPlayback: true,
                          )
                        : Container(
                            width: 64,
                            height: 64,
                            color: AppColors.borderLight,
                            child: const Icon(
                              Icons.image_not_supported_outlined,
                              size: 20,
                            ),
                          ),
                  ),
                  const SizedBox(height: 4),
                  SizedBox(
                    width: 64,
                    child: Text(
                      place.nombre,
                      style: AppTextStyles.labelSM,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
  }
}

class _UploadedPostsGrid extends ConsumerStatefulWidget {
  final String userId;

  const _UploadedPostsGrid({required this.userId});

  @override
  ConsumerState<_UploadedPostsGrid> createState() => _UploadedPostsGridState();
}

class _UploadedPostsGridState extends ConsumerState<_UploadedPostsGrid> {
  Timer? _retryTimer;

  @override
  void dispose() {
    _retryTimer?.cancel();
    super.dispose();
  }

  void _retry() {
    _retryTimer?.cancel();
    _retryTimer = null;
    ref.invalidate(publicacionesUsuarioProvider(widget.userId));
  }

  void _scheduleAutoRetry() {
    if (_retryTimer != null) return;
    _retryTimer = Timer(const Duration(seconds: 3), _retry);
  }

  @override
  Widget build(BuildContext context) {
    final postsAsync = ref.watch(publicacionesUsuarioProvider(widget.userId));

    if (!postsAsync.hasError) {
      _retryTimer?.cancel();
      _retryTimer = null;
    }

    return postsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(
          strokeWidth: 2,
          color: AppColors.primary,
        ),
      ),
      error: (e, _) {
        _scheduleAutoRetry();
        return LayoutBuilder(
          builder: (context, constraints) => SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppDimensions.space2XL),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off_rounded,
                        size: 48,
                        color: AppColors.textTertiary,
                      ),
                      const SizedBox(height: AppDimensions.spaceMD),
                      Text(
                        'No se pudieron cargar las publicaciones',
                        style: AppTextStyles.h4,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimensions.spaceXS),
                      Text(
                        'Verifica tu conexión a internet',
                        style: AppTextStyles.bodySM,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: AppDimensions.spaceLG),
                      OutlinedButton.icon(
                        onPressed: _retry,
                        icon: const Icon(Icons.refresh_rounded, size: 18),
                        label: const Text('Reintentar'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: AppColors.primary,
                          side: const BorderSide(color: AppColors.primary),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
      data: (posts) {
        if (posts.isEmpty) {
          return const _EmptyPostsState(
            icon: Icons.grid_on_rounded,
            title: 'Aún no has subido publicaciones',
            subtitle: 'Cuando publiques fotos aparecerán aquí',
          );
        }

        return _PostsGridBody(posts: posts);
      },
    );
  }
}

class _SavedPostsGrid extends ConsumerWidget {
  final String userId;

  const _SavedPostsGrid({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(publicacionesGuardadasProvider(userId));

    return postsAsync.when(
      loading: () => const Center(
        child: CircularProgressIndicator(strokeWidth: 2),
      ),
      error: (e, _) => Center(
        child: Text(
          'Error al cargar guardados',
          style: AppTextStyles.bodySM,
        ),
      ),
      data: (posts) {
        if (posts.isEmpty) {
          return const _EmptyPostsState(
            icon: Icons.bookmark_border_rounded,
            title: 'No tienes publicaciones guardadas',
            subtitle: 'Guarda publicaciones del feed y las verás aquí',
          );
        }

        return _PostsGridBody(
          posts: posts,
          showSavedBadge: true,
        );
      },
    );
  }
}

class _PostsGridBody extends StatelessWidget {
  final List<PublicacionEntity> posts;
  final bool showSavedBadge;

  const _PostsGridBody({
    required this.posts,
    this.showSavedBadge = false,
  });

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: const EdgeInsets.all(1),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 3,
        mainAxisSpacing: 1.5,
        crossAxisSpacing: 1.5,
      ),
      itemCount: posts.length,
      itemBuilder: (_, index) {
        return _PostGridTile(
          post: posts[index],
          showSavedBadge: showSavedBadge,
        );
      },
    );
  }
}

class _PostGridTile extends StatelessWidget {
  final PublicacionEntity post;
  final bool showSavedBadge;

  const _PostGridTile({
    required this.post,
    this.showSavedBadge = false,
  });

  void _abrirPost(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => DraggableScrollableSheet(
        initialChildSize: 0.92,
        maxChildSize: 0.95,
        minChildSize: 0.5,
        expand: false,
        builder: (_, ctrl) => Container(
          decoration: const BoxDecoration(
            color: AppColors.background,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(AppDimensions.sheetRadius),
            ),
          ),
          child: SingleChildScrollView(
            controller: ctrl,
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
                PublicacionCard(post: post),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _abrirPost(context),
      child: Stack(
        fit: StackFit.expand,
        children: [
          NaviImage(
            imageData: post.urlImagen,
            fit: BoxFit.cover,
          ),
          Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  Colors.black.withOpacity(0.08),
                  Colors.transparent,
                  Colors.black.withOpacity(0.45),
                ],
              ),
            ),
          ),
          if (showSavedBadge)
            const Positioned(
              top: 6,
              right: 6,
              child: Icon(
                Icons.bookmark_rounded,
                size: 16,
                color: Colors.white,
              ),
            ),
          Positioned(
            left: 6,
            right: 6,
            bottom: 6,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  post.nombreLugar,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.labelSM.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    const Icon(
                      Icons.favorite_rounded,
                      size: 10,
                      color: Colors.white,
                    ),
                    const SizedBox(width: 3),
                    Text(
                      DateFormatter.formatNumber(post.totalLikes),
                      style: AppTextStyles.labelSM.copyWith(
                        color: Colors.white,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyPostsState extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;

  const _EmptyPostsState({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppDimensions.space2XL),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              icon,
              size: 48,
              color: AppColors.textTertiary,
            ),
            const SizedBox(height: AppDimensions.spaceMD),
            Text(
              title,
              style: AppTextStyles.h4,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppDimensions.spaceXS),
            Text(
              subtitle,
              style: AppTextStyles.bodySM,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
