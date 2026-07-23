import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/navi_button.dart';
import '../../core/widgets/navi_image.dart';
import 'seguidores_siguiendo_page.dart';
import 'viewmodels/perfil_usuario_view_model.dart';

class PerfilUsuarioPage extends ConsumerWidget {
  final String idUsuario;

  const PerfilUsuarioPage({
    super.key,
    required this.idUsuario,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(perfilUsuarioViewModelProvider(idUsuario));
    final perfil = viewModel.perfil;

    return Scaffold(
      appBar: AppBar(title: const Text('Perfil')),
      body: viewModel.loading
          ? const Center(child: CircularProgressIndicator())
          : perfil == null
              ? Center(
                  child: Text(
                    'No se pudo cargar el perfil',
                    style: AppTextStyles.body,
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(AppDimensions.spaceLG),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          CircleAvatar(
                            radius: 42,
                            backgroundColor: AppColors.primaryLight,
                            child: ClipOval(
                              child: (perfil.urlFoto != null &&
                                      perfil.urlFoto!.isNotEmpty)
                                  ? NaviImage(
                                      imageData: perfil.urlFoto!,
                                      width: 84,
                                      height: 84,
                                      fit: BoxFit.cover,
                                    )
                                  : const Icon(
                                      Icons.person,
                                      size: 36,
                                      color: AppColors.primary,
                                    ),
                            ),
                          ),
                          const SizedBox(width: AppDimensions.spaceLG),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  perfil.nombreCompleto,
                                  style: AppTextStyles.h2,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  '@${perfil.nombreUsuario}',
                                  style: AppTextStyles.bodySM,
                                ),
                                if ((perfil.biografia ?? '').trim().isNotEmpty)
                                  Padding(
                                    padding: const EdgeInsets.only(top: 8),
                                    child: Text(
                                      perfil.biografia!,
                                      style: AppTextStyles.body,
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppDimensions.spaceLG),
                      Container(
                        padding: const EdgeInsets.all(AppDimensions.spaceLG),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius:
                              BorderRadius.circular(AppDimensions.radiusLG),
                          border: Border.all(color: AppColors.border),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildStat('Fotos', perfil.totalFotos, null),
                            _buildStat(
                              'Seguidores',
                              perfil.totalSeguidores,
                              () {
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
                            _buildStat(
                              'Siguiendo',
                              perfil.totalSiguiendo,
                              () {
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
                            _buildStat('Likes', perfil.totalLikes, null),
                          ],
                        ),
                      ),
                      if (!viewModel.isMyProfile) ...[
                        const SizedBox(height: AppDimensions.spaceLG),
                        NaviButton(
                          label: viewModel.isFollowing
                              ? 'Dejar de seguir'
                              : 'Seguir',
                          onPressed: viewModel.loadingFollow
                              ? null
                              : () => viewModel.toggleFollow(context),
                          isLoading: viewModel.loadingFollow,
                          variant: viewModel.isFollowing
                              ? NaviButtonVariant.outline
                              : NaviButtonVariant.primary,
                        ),
                      ],
                    ],
                  ),
                ),
    );
  }

  Widget _buildStat(String label, int value, VoidCallback? onTap) {
    final child = Column(
      children: [
        Text('$value', style: AppTextStyles.h3),
        const SizedBox(height: 4),
        Text(label, style: AppTextStyles.bodySM),
      ],
    );

    if (onTap == null) return child;
    return InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.spaceSM,
          vertical: AppDimensions.spaceXS,
        ),
        child: child,
      ),
    );
  }
}
