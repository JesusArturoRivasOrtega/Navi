import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/widgets/navi_image.dart';
import '../perfil/perfil_publico_page.dart';
import 'viewmodels/seguidores_siguiendo_view_model.dart';
import 'viewmodels/social_list_types.dart';

export 'viewmodels/social_list_types.dart';

class SeguidoresSiguiendoPage extends ConsumerWidget {
  final String idUsuario;
  final TipoListaSocial tipo;

  const SeguidoresSiguiendoPage({
    super.key,
    required this.idUsuario,
    required this.tipo,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final viewModel = ref.watch(
      seguidoresSiguiendoViewModelProvider(
        SeguidoresSiguiendoArgs(
          idUsuario: idUsuario,
          tipo: tipo,
        ),
      ),
    );

    return Scaffold(
      appBar: AppBar(title: Text(viewModel.title)),
      body: FutureBuilder(
        future: viewModel.future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppDimensions.spaceLG),
                child: Text(
                  'No se pudo cargar la lista',
                  style: AppTextStyles.body,
                ),
              ),
            );
          }

          final items = snapshot.data ?? [];

          if (items.isEmpty) {
            return Center(
              child: Text(
                'No hay usuarios en esta lista',
                style: AppTextStyles.bodySM,
              ),
            );
          }

          return ListView.separated(
            itemCount: items.length,
            separatorBuilder: (_, __) => const Divider(height: 1),
            itemBuilder: (context, index) {
              final item = items[index];

              return ListTile(
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppDimensions.spaceLG,
                  vertical: AppDimensions.spaceXS,
                ),
                leading: CircleAvatar(
                  radius: 24,
                  backgroundColor: AppColors.primaryLight,
                  child: ClipOval(
                    child: (item.urlFoto != null && item.urlFoto!.isNotEmpty)
                        ? NaviImage(
                            imageData: item.urlFoto!,
                            width: 48,
                            height: 48,
                            fit: BoxFit.cover,
                          )
                        : const Icon(Icons.person, color: AppColors.primary),
                  ),
                ),
                title: Text(
                  item.nombreCompleto,
                  style: AppTextStyles.labelLG,
                ),
                subtitle: Text(
                  '@${item.nombreUsuario}',
                  style: AppTextStyles.bodySM,
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => PerfilPublicoPage(userId: item.id),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
