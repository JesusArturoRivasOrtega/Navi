import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/date_formatter.dart';
import '../../core/widgets/loading_overlay.dart';
import '../../core/widgets/navi_image.dart';
import '../../domain/entities/perfil_entity.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../feed/publicacion_card.dart';
import '../pages/seguidores_siguiendo_page.dart';
import '../providers/auth_provider.dart' show usuarioActualProvider;
import '../providers/mapa_provider.dart' show lugaresDisponiblesStreamProvider;
import '../providers/otros_providers.dart'
    show perfilPublicoStreamProvider, publicacionesUsuarioProvider;
import 'logro_badge.dart';
import 'viewmodels/perfil_publico_view_model.dart';

class PerfilPublicoPage extends ConsumerWidget {
  final String userId;

  const PerfilPublicoPage({super.key, required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final perfilAsync = ref.watch(perfilPublicoStreamProvider(userId));

    return Scaffold(
      backgroundColor: AppColors.background,
      body: perfilAsync.when(
        loading: () => const NaviLoadingIndicator(),
        error: (e, _) => NaviErrorWidget(
          message: 'Error al cargar perfil',
          onRetry: () => ref.invalidate(perfilPublicoStreamProvider(userId)),
        ),
        data: (perfil) {
          if (perfil == null) {
            return const Center(child: Text('Perfil no encontrado'));
          }
          return _PerfilPublicoView(perfil: perfil);
        },
      ),
    );
  }
}

class _PerfilPublicoView extends ConsumerStatefulWidget {
  final PerfilEntity perfil;

  const _PerfilPublicoView({required this.perfil});

  @override
  ConsumerState<_PerfilPublicoView> createState() => _PerfilPublicoViewState();
}

class _PerfilPublicoViewState extends ConsumerState<_PerfilPublicoView> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(perfilPublicoViewModelProvider(widget.perfil.id))
          .ensureInitialized(ref);
    });
  }

  @override
  Widget build(BuildContext context) {
    final perfil = widget.perfil;
    final yo = ref.read(usuarioActualProvider);
    final esMiPerfil = yo?.id == perfil.id;
    final viewModel = ref.watch(perfilPublicoViewModelProvider(perfil.id));

    return DefaultTabController(
      length: 2,
      child: NestedScrollView(
        headerSliverBuilder: (_, __) => [
          _buildSliverHeader(perfil, esMiPerfil, viewModel),
        ],
        body: _buildBody(perfil),
      ),
    );
  }

  Widget _buildSliverHeader(
    PerfilEntity perfil,
    bool esMiPerfil,
    PerfilPublicoViewModel viewModel,
  ) {
    final bio = (perfil.biografia ?? '').trim();
    final avatarBytes = Base64ImageHelper.tryDecode(perfil.urlFoto);

    return SliverToBoxAdapter(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SafeArea(
            bottom: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(
                AppDimensions.spaceSM,
                AppDimensions.spaceSM,
                AppDimensions.spaceLG,
                AppDimensions.spaceSM,
              ),
              child: Row(
                children: [
                  IconButton(
                    icon:
                        const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                  Expanded(
                    child: Text(
                      perfil.nombreUsuario.isNotEmpty
                          ? '@${perfil.nombreUsuario}'
                          : 'Perfil',
                      style: AppTextStyles.h4.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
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
                Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: AppColors.primary, width: 2),
                  ),
                  child: CircleAvatar(
                    radius: 36,
                    backgroundColor: AppColors.primaryLight,
                    backgroundImage:
                        avatarBytes != null ? MemoryImage(avatarBytes) : null,
                    child: avatarBytes == null
                        ? Text(
                            perfil.nombreCompleto.isNotEmpty
                                ? perfil.nombreCompleto[0].toUpperCase()
                                : '?',
                            style: AppTextStyles.h2.copyWith(
                              color: AppColors.primary,
                              fontWeight: FontWeight.w800,
                            ),
                          )
                        : null,
                  ),
                ),
                const SizedBox(width: AppDimensions.spaceLG),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        perfil.nombreCompleto.isNotEmpty
                            ? perfil.nombreCompleto
                            : 'Sin nombre',
                        style: AppTextStyles.labelLG.copyWith(fontSize: 15),
                      ),
                      if (bio.isNotEmpty) ...[
                        const SizedBox(height: 6),
                        Text(
                          bio,
                          style: AppTextStyles.bodySM.copyWith(
                            color: AppColors.textSecondary,
                            height: 1.45,
                          ),
                          maxLines: 3,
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
              ),
              child: Row(
                children: [
                  Expanded(
                    child: _StatCol(
                      value: DateFormatter.formatNumber(perfil.totalFotos),
                      label: 'Fotos',
                    ),
                  ),
                  Expanded(
                    child: _StatCol(
                      value: DateFormatter.formatNumber(perfil.totalSeguidores),
                      label: 'Seguidores',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SeguidoresSiguiendoPage(
                              idUsuario: perfil.id,
                              tipo: TipoListaSocial.seguidores,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  Expanded(
                    child: _StatCol(
                      value: DateFormatter.formatNumber(perfil.totalSiguiendo),
                      label: 'Siguiendo',
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => SeguidoresSiguiendoPage(
                              idUsuario: perfil.id,
                              tipo: TipoListaSocial.siguiendo,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
          if (!esMiPerfil)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceLG,
              ),
              child: SizedBox(
                width: double.infinity,
                height: 42,
                child: viewModel.cargandoFollow
                    ? const Center(
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : (viewModel.siguiendo
                        ? OutlinedButton.icon(
                            onPressed: () =>
                                viewModel.toggleFollow(context, ref),
                            icon: const Icon(Icons.check_rounded, size: 16),
                            label: const Text('Siguiendo'),
                            style: OutlinedButton.styleFrom(
                              foregroundColor: AppColors.primary,
                              side: const BorderSide(color: AppColors.primary),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMD,
                                ),
                              ),
                            ),
                          )
                        : ElevatedButton.icon(
                            onPressed: () =>
                                viewModel.toggleFollow(context, ref),
                            icon: const Icon(
                              Icons.person_add_rounded,
                              size: 16,
                            ),
                            label: const Text('Seguir'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(
                                  AppDimensions.radiusMD,
                                ),
                              ),
                            ),
                          )),
              ),
            ),
          const SizedBox(height: AppDimensions.spaceLG),
          if (perfil.logros.isNotEmpty) ...[
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppDimensions.spaceLG,
              ),
              child: Text(
                'Logros',
                style: AppTextStyles.label.copyWith(
                  color: AppColors.textSecondary,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
            const SizedBox(height: AppDimensions.spaceSM),
            LogrosRow(achievements: perfil.logros),
            const SizedBox(height: AppDimensions.spaceLG),
          ],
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
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ],
                ),
                labelColor: AppColors.primary,
                unselectedLabelColor: AppColors.textTertiary,
                tabs: const [
                  Tab(icon: Icon(Icons.grid_on_rounded, size: 20)),
                  Tab(icon: Icon(Icons.location_on_rounded, size: 20)),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppDimensions.spaceMD),
        ],
      ),
    );
  }

  Widget _buildBody(PerfilEntity perfil) {
    return TabBarView(
      children: [
        _PostsGrid(userId: perfil.id),
        _VisitedList(visitedIds: perfil.idsLugaresVisitados),
      ],
    );
  }
}

class _PostsGrid extends ConsumerWidget {
  final String userId;

  const _PostsGrid({required this.userId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final postsAsync = ref.watch(publicacionesUsuarioProvider(userId));

    return postsAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Error al cargar publicaciones',
              style: TextStyle(color: AppColors.textSecondary),
            ),
            const SizedBox(height: 8),
            TextButton.icon(
              onPressed: () =>
                  ref.invalidate(publicacionesUsuarioProvider(userId)),
              icon: const Icon(Icons.refresh_rounded, size: 18),
              label: const Text('Reintentar'),
            ),
          ],
        ),
      ),
      data: (posts) {
        if (posts.isEmpty) {
          return const Center(
            child: Text(
              'Sin publicaciones aún',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return GridView.builder(
          padding: const EdgeInsets.all(1),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            mainAxisSpacing: 1.5,
            crossAxisSpacing: 1.5,
          ),
          itemCount: posts.length,
          itemBuilder: (_, i) => _GridTile(post: posts[i]),
        );
      },
    );
  }
}

class _GridTile extends StatelessWidget {
  final PublicacionEntity post;

  const _GridTile({required this.post});

  void _abrir(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: DraggableScrollableSheet(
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
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => _abrir(context),
      child: NaviImage(imageData: post.urlImagen, fit: BoxFit.cover),
    );
  }
}

class _VisitedList extends ConsumerWidget {
  final List<String> visitedIds;

  const _VisitedList({required this.visitedIds});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (visitedIds.isEmpty) {
      return const Center(
        child: Text(
          'No ha visitado ningún lugar aún',
          style: TextStyle(color: AppColors.textSecondary),
        ),
      );
    }

    final lugaresAsync = ref.watch(lugaresDisponiblesStreamProvider);

    return lugaresAsync.when(
      loading: () =>
          const Center(child: CircularProgressIndicator(strokeWidth: 2)),
      error: (_, __) => const SizedBox.shrink(),
      data: (all) {
        final visited = all.where((p) => visitedIds.contains(p.id)).toList();
        if (visited.isEmpty) {
          return const Center(
            child: Text(
              'No ha visitado ningún lugar aún',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          );
        }

        return ListView.separated(
          padding: const EdgeInsets.all(AppDimensions.spaceLG),
          itemCount: visited.length,
          separatorBuilder: (_, __) =>
              const SizedBox(height: AppDimensions.spaceSM),
          itemBuilder: (_, i) {
            final p = visited[i];
            final bytes = Base64ImageHelper.tryDecode(p.urlImagen);
            return Row(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
                  child: bytes != null
                      ? Image.memory(
                          bytes,
                          width: 56,
                          height: 56,
                          fit: BoxFit.cover,
                        )
                      : Container(
                          width: 56,
                          height: 56,
                          color: AppColors.borderLight,
                        ),
                ),
                const SizedBox(width: AppDimensions.spaceMD),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        p.nombre,
                        style: AppTextStyles.labelLG,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        p.categoria,
                        style: AppTextStyles.bodySM.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                const Icon(
                  Icons.check_circle_rounded,
                  color: AppColors.primary,
                  size: 18,
                ),
              ],
            );
          },
        );
      },
    );
  }
}

class _StatCol extends StatelessWidget {
  final String value;
  final String label;
  final VoidCallback? onTap;

  const _StatCol({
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
