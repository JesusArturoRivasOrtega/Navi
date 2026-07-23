import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../domain/entities/perfil_entity.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../feed/publicacion_card.dart';
import '../perfil/perfil_publico_page.dart';
import 'viewmodels/search_view_model.dart';

class SearchPage extends ConsumerWidget {
  const SearchPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(searchViewModelProvider);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        elevation: 0,
        titleSpacing: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new_rounded,
            color: AppColors.textPrimary,
            size: 20,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: TextField(
          controller: viewModel.ctrl,
          autofocus: true,
          onChanged: viewModel.onChanged,
          style: AppTextStyles.body,
          decoration: InputDecoration(
            hintText: 'Buscar usuarios o publicaciones...',
            hintStyle: AppTextStyles.body.copyWith(
              color: AppColors.textTertiary,
            ),
            border: InputBorder.none,
            suffixIcon: viewModel.query.isNotEmpty
                ? IconButton(
                    icon: const Icon(
                      Icons.clear_rounded,
                      size: 18,
                      color: AppColors.textTertiary,
                    ),
                    onPressed: viewModel.clear,
                  )
                : null,
          ),
        ),
      ),
      body: viewModel.query.length < 2
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.search_rounded,
                    size: 64,
                    color: AppColors.textTertiary,
                  ),
                  const SizedBox(height: AppDimensions.spaceMD),
                  Text(
                    'Escribe para buscar',
                    style: AppTextStyles.bodySM.copyWith(
                      color: AppColors.textTertiary,
                    ),
                  ),
                ],
              ),
            )
          : _SearchResults(query: viewModel.query),
    );
  }
}

class _SearchResults extends ConsumerWidget {
  final String query;

  const _SearchResults({required this.query});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usuariosAsync = ref.watch(buscarUsuariosProvider(query));
    final pubsAsync = ref.watch(buscarPublicacionesProvider(query));

    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spaceLG,
            AppDimensions.spaceLG,
            AppDimensions.spaceLG,
            AppDimensions.spaceXS,
          ),
          child: Text(
            'Usuarios',
            style: AppTextStyles.labelLG.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        usuariosAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppDimensions.spaceLG),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (users) {
            if (users.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                  vertical: AppDimensions.spaceSM,
                ),
                child: Text(
                  'Sin resultados',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              );
            }

            return Column(
              children: users.map((u) => _UsuarioTile(perfil: u)).toList(),
            );
          },
        ),
        const Divider(height: 1),
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppDimensions.spaceLG,
            AppDimensions.spaceLG,
            AppDimensions.spaceLG,
            AppDimensions.spaceXS,
          ),
          child: Text(
            'Publicaciones',
            style: AppTextStyles.labelLG.copyWith(
              fontWeight: FontWeight.w700,
              color: AppColors.textPrimary,
            ),
          ),
        ),
        pubsAsync.when(
          loading: () => const Padding(
            padding: EdgeInsets.all(AppDimensions.spaceLG),
            child: Center(
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: AppColors.primary,
              ),
            ),
          ),
          error: (_, __) => const SizedBox.shrink(),
          data: (pubs) {
            if (pubs.isEmpty) {
              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                  vertical: AppDimensions.spaceSM,
                ),
                child: Text(
                  'Sin resultados',
                  style: AppTextStyles.bodySM.copyWith(
                    color: AppColors.textTertiary,
                  ),
                ),
              );
            }

            return Column(
              children: pubs.map((p) => _PublicacionTile(post: p)).toList(),
            );
          },
        ),
        const SizedBox(height: AppDimensions.space3XL),
      ],
    );
  }
}

class _UsuarioTile extends StatelessWidget {
  final PerfilEntity perfil;

  const _UsuarioTile({required this.perfil});

  @override
  Widget build(BuildContext context) {
    final bytes = Base64ImageHelper.tryDecode(perfil.urlFoto);

    return ListTile(
      onTap: () {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (_) => PerfilPublicoPage(userId: perfil.id),
          ),
        );
      },
      leading: CircleAvatar(
        radius: 22,
        backgroundColor: AppColors.primaryLight,
        backgroundImage: bytes != null ? MemoryImage(bytes) : null,
        child: bytes == null
            ? Text(
                perfil.nombreCompleto.isNotEmpty
                    ? perfil.nombreCompleto[0].toUpperCase()
                    : '?',
                style: AppTextStyles.labelLG.copyWith(
                  color: AppColors.primary,
                ),
              )
            : null,
      ),
      title: Text(
        perfil.nombreCompleto,
        style: AppTextStyles.labelLG.copyWith(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '@${perfil.nombreUsuario}',
        style: AppTextStyles.bodySM.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textTertiary,
      ),
    );
  }
}

class _PublicacionTile extends StatelessWidget {
  final PublicacionEntity post;

  const _PublicacionTile({required this.post});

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
    final bytes = Base64ImageHelper.tryDecode(post.urlImagen);

    return ListTile(
      onTap: () => _abrirPost(context),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppDimensions.radiusSM),
        child: bytes != null
            ? Image.memory(
                bytes,
                width: 44,
                height: 44,
                fit: BoxFit.cover,
              )
            : Container(
                width: 44,
                height: 44,
                color: AppColors.borderLight,
                child: const Icon(
                  Icons.image_outlined,
                  color: AppColors.textTertiary,
                  size: 20,
                ),
              ),
      ),
      title: Text(
        post.nombreLugar,
        style: AppTextStyles.labelLG.copyWith(fontWeight: FontWeight.w600),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      subtitle: Text(
        '@${post.nombreUsuario}',
        style: AppTextStyles.bodySM.copyWith(color: AppColors.textSecondary),
      ),
      trailing: const Icon(
        Icons.chevron_right_rounded,
        color: AppColors.textTertiary,
      ),
    );
  }
}
