import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_dimensions.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/base64_image_helper.dart';
import '../../core/utils/date_formatter.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../providers/auth_provider.dart';
import '../providers/otros_providers.dart';
import '../../router/app_router.dart';

class PublicacionCard extends ConsumerWidget {
  final PublicacionEntity post;
  const PublicacionCard({super.key, required this.post});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final interaction =
        ref.watch(feedActionsProvider.notifier).obtenerInteraccion(post);
    ref.watch(feedActionsProvider);

    return Container(
      color: AppColors.background,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildHeader(context, ref),
          _buildImage(),
          _buildActions(context, ref, interaction),
          _buildCaption(),
          _buildHashtags(),
          const Divider(height: 1, color: AppColors.borderLight),
        ],
      ),
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref) {
    final userPhotoBytes = Base64ImageHelper.tryDecode(post.urlFotoUsuario);
    final yo = ref.read(usuarioActualProvider);
    final esPropio = yo?.id == post.idUsuario;

    void irAPerfil() {
      if (esPropio) {
        context.go('/perfil');
      } else {
        context.push('${Rutas.usuario}/${post.idUsuario}');
      }
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppDimensions.spaceLG,
        AppDimensions.spaceMD,
        AppDimensions.spaceMD,
        AppDimensions.spaceSM,
      ),
      child: Row(
        children: [
          GestureDetector(
            onTap: irAPerfil,
            child: CircleAvatar(
              radius: 20,
              backgroundColor: AppColors.primaryLight,
              backgroundImage: userPhotoBytes != null
                  ? MemoryImage(userPhotoBytes)
                  : (post.urlFotoUsuario != null &&
                          post.urlFotoUsuario!.startsWith('http')
                      ? NetworkImage(post.urlFotoUsuario!) as ImageProvider
                      : null),
              child: (userPhotoBytes == null &&
                      (post.urlFotoUsuario == null ||
                          !post.urlFotoUsuario!.startsWith('http')))
                  ? Text(
                      post.nombreUsuario.isNotEmpty
                          ? post.nombreUsuario[0].toUpperCase()
                          : '?',
                      style: AppTextStyles.labelLG
                          .copyWith(color: AppColors.primary),
                    )
                  : null,
            ),
          ),
          const SizedBox(width: AppDimensions.spaceMD),
          Expanded(
            child: GestureDetector(
              onTap: irAPerfil,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(post.nombreUsuario, style: AppTextStyles.labelLG),
                  if (post.nombreLugar.isNotEmpty)
                    Row(
                      children: [
                        const Icon(Icons.location_on_rounded,
                            size: 11, color: AppColors.primary),
                        const SizedBox(width: 2),
                        Expanded(
                          child: Text(
                            post.nombreLugar,
                            style: AppTextStyles.caption.copyWith(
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
              ),
            ),
          ),
          Text(
            DateFormatter.timeAgo(post.fechaCreacion),
            style: AppTextStyles.caption,
          ),
          const SizedBox(width: AppDimensions.spaceXS),
          IconButton(
            icon: const Icon(Icons.more_horiz_rounded,
                color: AppColors.textSecondary, size: 20),
            onPressed: () => _showPostOptions(context, ref, esPropio),
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
          ),
        ],
      ),
    );
  }

  Widget _buildImage() {
    final bytes = Base64ImageHelper.tryDecode(post.urlImagen);
    return AspectRatio(
      aspectRatio: 1.0,
      child: bytes != null
          ? Image.memory(bytes,
              fit: BoxFit.cover,
              gaplessPlayback: true,
              errorBuilder: (_, __, ___) => _imageErrorWidget())
          : CachedNetworkImage(
              imageUrl: post.urlImagen,
              fit: BoxFit.cover,
              placeholder: (_, __) => Container(
                color: AppColors.borderLight,
                child: const Center(
                  child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation(AppColors.primary)),
                ),
              ),
              errorWidget: (_, __, ___) => _imageErrorWidget(),
            ),
    );
  }

  Widget _imageErrorWidget() => Container(
        color: AppColors.borderLight,
        child: const Icon(Icons.broken_image_outlined,
            color: AppColors.textTertiary, size: 48),
      );

  Widget _buildActions(
      BuildContext context, WidgetRef ref, InteraccionPublicacion interaction) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.spaceLG,
        vertical: AppDimensions.spaceMD,
      ),
      child: Row(
        children: [
          _ActionButton(
            icon: interaction.meGusta
                ? Icons.favorite_rounded
                : Icons.favorite_border_rounded,
            iconColor: interaction.meGusta ? AppColors.error : null,
            label: DateFormatter.formatNumber(interaction.totalLikes),
            onTap: () =>
                ref.read(feedActionsProvider.notifier).alternarMeGusta(post),
          ),
          const SizedBox(width: AppDimensions.spaceXL),
          _ActionButton(
            icon: Icons.chat_bubble_outline_rounded,
            label: DateFormatter.formatNumber(post.totalComentarios),
            onTap: () => _showComments(context, ref),
          ),
          const SizedBox(width: AppDimensions.spaceXL),
          _ActionButton(icon: Icons.share_outlined, onTap: _sharePost),
          const Spacer(),
          GestureDetector(
            onTap: () =>
                ref.read(feedActionsProvider.notifier).alternarGuardado(post),
            child: Icon(
              interaction.guardada
                  ? Icons.bookmark_rounded
                  : Icons.bookmark_border_rounded,
              color: interaction.guardada
                  ? AppColors.warning
                  : AppColors.textSecondary,
              size: 24,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCaption() {
    if (post.descripcion == null || post.descripcion!.isEmpty) {
      return const SizedBox.shrink();
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimensions.spaceLG, 0,
          AppDimensions.spaceLG, AppDimensions.spaceSM),
      child: RichText(
        text: TextSpan(children: [
          TextSpan(
              text: '${post.nombreUsuario} ', style: AppTextStyles.labelLG),
          TextSpan(text: post.descripcion!, style: AppTextStyles.body),
        ]),
      ),
    );
  }

  Widget _buildHashtags() {
    if (post.etiquetas.isEmpty) {
      return const SizedBox(height: AppDimensions.spaceMD);
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(AppDimensions.spaceLG, 0,
          AppDimensions.spaceLG, AppDimensions.spaceMD),
      child: Wrap(
        spacing: AppDimensions.spaceXS,
        children: post.etiquetas
            .map((tag) => Text(
                  tag.startsWith('#') ? tag : '#$tag',
                  style: AppTextStyles.body.copyWith(
                      color: AppColors.primary, fontWeight: FontWeight.w500),
                ))
            .toList(),
      ),
    );
  }

  void _showPostOptions(BuildContext context, WidgetRef ref, bool esPropio) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius)),
      ),
      builder: (_) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                margin: const EdgeInsets.symmetric(vertical: 12),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                    color: AppColors.border,
                    borderRadius: BorderRadius.circular(2)),
              ),
              ListTile(
                leading: const Icon(Icons.share_outlined),
                title: const Text('Compartir publicación'),
                onTap: () {
                  Navigator.pop(context);
                  _sharePost();
                },
              ),
              if (esPropio) ...[
                ListTile(
                  leading:
                      const Icon(Icons.edit_outlined, color: AppColors.primary),
                  title: const Text('Editar publicación'),
                  onTap: () {
                    Navigator.pop(context);
                    _showEditPostDialog(context, ref);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.delete_outline_rounded,
                      color: AppColors.error),
                  title: const Text('Eliminar publicación',
                      style: TextStyle(color: AppColors.error)),
                  onTap: () {
                    Navigator.pop(context);
                    _confirmDeletePost(context, ref);
                  },
                ),
              ] else
                ListTile(
                  leading:
                      const Icon(Icons.flag_outlined, color: AppColors.error),
                  title: const Text('Reportar',
                      style: TextStyle(color: AppColors.error)),
                  onTap: () => Navigator.pop(context),
                ),
            ],
          ),
        ),
      ),
    );
  }

  void _showEditPostDialog(BuildContext context, WidgetRef ref) {
    final captionCtrl = TextEditingController(text: post.descripcion ?? '');
    final hashtagsCtrl = TextEditingController(text: post.etiquetas.join(' '));

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
        title: const Text('Editar publicación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: captionCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                  labelText: 'Descripción', border: OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: hashtagsCtrl,
              decoration: const InputDecoration(
                  labelText: 'Hashtags', border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(ctx);
              final hashtags = hashtagsCtrl.text
                  .split(RegExp(r'[,\s]+'))
                  .where((h) => h.trim().isNotEmpty)
                  .map((h) => h.startsWith('#') ? h : '#$h')
                  .toList();
              try {
                await ref.read(feedDataSourceProvider).editarPublicacion(
                      idPublicacion: post.id,
                      descripcion: captionCtrl.text.trim().isEmpty
                          ? null
                          : captionCtrl.text.trim(),
                      etiquetas: hashtags,
                    );
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                      content: Text('Publicación actualizada'),
                      backgroundColor: AppColors.primary));
                }
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: AppColors.error));
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmDeletePost(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
        title: const Text('Eliminar publicación'),
        content: const Text('¿Estás seguro? Esta acción no se puede deshacer.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true && context.mounted) {
      try {
        await ref.read(feedDataSourceProvider).eliminarPublicacion(post.id);
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
              content: Text('Publicación eliminada'),
              backgroundColor: AppColors.primary));
        }
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Error: $e'), backgroundColor: AppColors.error));
        }
      }
    }
  }

  void _showComments(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius)),
      ),
      builder: (_) => UncontrolledProviderScope(
        container: ProviderScope.containerOf(context),
        child: _ComentariosSheet(post: post),
      ),
    );
  }

  void _sharePost() {
    Share.share(
        '¡Mira este lugar en TurísticaMX! ${post.nombreLugar} #TurísticaMX');
  }
}

class _ActionButton extends StatelessWidget {
  final IconData icon;
  final Color? iconColor;
  final String? label;
  final VoidCallback onTap;

  const _ActionButton({
    required this.icon,
    this.iconColor,
    this.label,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Row(
        children: [
          Icon(icon, size: 24, color: iconColor ?? AppColors.textSecondary),
          if (label != null) ...[
            const SizedBox(width: 5),
            Text(label!, style: AppTextStyles.labelLG),
          ],
        ],
      ),
    );
  }
}


class _ComentariosSheet extends ConsumerStatefulWidget {
  final PublicacionEntity post;
  const _ComentariosSheet({required this.post});

  @override
  ConsumerState<_ComentariosSheet> createState() => _ComentariosSheetState();
}

class _ComentariosSheetState extends ConsumerState<_ComentariosSheet> {
  final _ctrl = TextEditingController();
  bool _enviando = false;
  Timer? _retryTimer;

  @override
  void dispose() {
    _retryTimer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  void _retryComentarios() {
    _retryTimer?.cancel();
    _retryTimer = null;
    ref.invalidate(comentariosProvider(widget.post.id));
  }

  void _scheduleAutoRetry() {
    if (_retryTimer != null) return;
    _retryTimer = Timer(const Duration(seconds: 3), _retryComentarios);
  }

  Future<void> _enviar() async {
    final texto = _ctrl.text.trim();
    if (texto.isEmpty || _enviando) return;
    setState(() => _enviando = true);
    try {
      await ref.read(feedDataSourceProvider).agregarComentario(
            idPublicacion: widget.post.id,
            texto: texto,
          );
      _ctrl.clear();
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Error al enviar comentario')));
      }
    } finally {
      if (mounted) setState(() => _enviando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final comentariosAsync = ref.watch(comentariosProvider(widget.post.id));
    final yo = ref.read(usuarioActualProvider);

    if (!comentariosAsync.hasError) {
      _retryTimer?.cancel();
      _retryTimer = null;
    }

    return Container(
      decoration: const BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius)),
      ),
      child: DraggableScrollableSheet(
        initialChildSize: 0.6,
        maxChildSize: 0.92,
        minChildSize: 0.4,
        expand: false,
        builder: (_, scrollCtrl) => Column(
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
              padding: const EdgeInsets.fromLTRB(AppDimensions.spaceLG, 0,
                  AppDimensions.spaceLG, AppDimensions.spaceMD),
              child: Text('Comentarios', style: AppTextStyles.h4),
            ),
            const Divider(height: 1),
            Expanded(
              child: comentariosAsync.when(
                loading: () => const Center(
                    child: CircularProgressIndicator(strokeWidth: 2)),
                error: (_, __) {
                  _scheduleAutoRetry();
                  return Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'Error al cargar comentarios',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _retryComentarios,
                          child: const Text('Reintentar'),
                        ),
                      ],
                    ),
                  );
                },
                data: (comentarios) {
                  if (comentarios.isEmpty) {
                    return const Center(
                      child: Text('Sin comentarios aún. ¡Sé el primero!',
                          style: TextStyle(color: AppColors.textSecondary)),
                    );
                  }
                  return ListView.separated(
                    controller: scrollCtrl,
                    padding: const EdgeInsets.symmetric(
                        horizontal: AppDimensions.spaceLG,
                        vertical: AppDimensions.spaceMD),
                    itemCount: comentarios.length,
                    separatorBuilder: (_, __) =>
                        const SizedBox(height: AppDimensions.spaceMD),
                    itemBuilder: (_, i) => _ComentarioTile(
                      comentario: comentarios[i],
                      esMio: comentarios[i].idUsuario == yo?.id,
                      idPublicacion: widget.post.id,
                    ),
                  );
                },
              ),
            ),
            const Divider(height: 1),
            SafeArea(
              child: Padding(
                padding: EdgeInsets.only(
                  left: AppDimensions.spaceMD,
                  right: AppDimensions.spaceSM,
                  top: AppDimensions.spaceSM,
                  bottom: MediaQuery.of(context).viewInsets.bottom +
                      AppDimensions.spaceMD,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _ctrl,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _enviar(),
                        decoration: InputDecoration(
                          hintText: 'Escribe un comentario...',
                          hintStyle:
                              const TextStyle(color: AppColors.textTertiary),
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 10),
                          border: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppDimensions.radiusFull),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppDimensions.radiusFull),
                            borderSide:
                                const BorderSide(color: AppColors.border),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius:
                                BorderRadius.circular(AppDimensions.radiusFull),
                            borderSide: const BorderSide(
                                color: AppColors.primary, width: 1.5),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 4),
                    _enviando
                        ? const SizedBox(
                            width: 40,
                            height: 40,
                            child: Padding(
                              padding: EdgeInsets.all(8),
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                          )
                        : IconButton(
                            icon: const Icon(Icons.send_rounded,
                                color: AppColors.primary),
                            onPressed: _enviar,
                          ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ComentarioTile extends ConsumerWidget {
  final ComentarioEntity comentario;
  final bool esMio;
  final String idPublicacion;

  const _ComentarioTile({
    required this.comentario,
    required this.esMio,
    required this.idPublicacion,
  });

  void _mostrarOpciones(BuildContext context, WidgetRef ref) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
            top: Radius.circular(AppDimensions.sheetRadius)),
      ),
      builder: (_) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              margin: const EdgeInsets.symmetric(vertical: 12),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(2)),
            ),
            ListTile(
              leading:
                  const Icon(Icons.edit_outlined, color: AppColors.primary),
              title: const Text('Editar comentario'),
              onTap: () {
                Navigator.pop(context);
                _mostrarEditar(context, ref);
              },
            ),
            ListTile(
              leading: const Icon(Icons.delete_outline_rounded,
                  color: AppColors.error),
              title: const Text('Eliminar comentario',
                  style: TextStyle(color: AppColors.error)),
              onTap: () {
                Navigator.pop(context);
                _confirmarEliminar(context, ref);
              },
            ),
          ],
        ),
      ),
    );
  }

  void _mostrarEditar(BuildContext context, WidgetRef ref) {
    final ctrl = TextEditingController(text: comentario.texto);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
        title: const Text('Editar comentario'),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          autofocus: true,
          decoration: const InputDecoration(border: OutlineInputBorder()),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              if (ctrl.text.trim().isEmpty) return;
              Navigator.pop(ctx);
              try {
                await ref.read(feedDataSourceProvider).editarComentario(
                      idComentario: comentario.id,
                      texto: ctrl.text.trim(),
                    );
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: Text('Error: $e'),
                      backgroundColor: AppColors.error));
                }
              }
            },
            style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white),
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future<void> _confirmarEliminar(BuildContext context, WidgetRef ref) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppDimensions.radiusMD)),
        title: const Text('Eliminar comentario'),
        content: const Text('¿Seguro que quieres eliminar este comentario?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      try {
        await ref.read(feedDataSourceProvider).eliminarComentario(
              idComentario: comentario.id,
              idPublicacion: idPublicacion,
            );
      } catch (e) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
              content: Text('Error: $e'), backgroundColor: AppColors.error));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bytes = Base64ImageHelper.tryDecode(comentario.urlFotoUsuario);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.primaryLight,
          backgroundImage: bytes != null ? MemoryImage(bytes) : null,
          child: bytes == null
              ? Text(
                  comentario.nombreUsuario.isNotEmpty
                      ? comentario.nombreUsuario[0].toUpperCase()
                      : '?',
                  style:
                      AppTextStyles.labelSM.copyWith(color: AppColors.primary),
                )
              : null,
        ),
        const SizedBox(width: AppDimensions.spaceSM),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RichText(
                text: TextSpan(children: [
                  TextSpan(
                      text: '${comentario.nombreUsuario} ',
                      style: AppTextStyles.labelLG),
                  TextSpan(text: comentario.texto, style: AppTextStyles.body),
                ]),
              ),
              const SizedBox(height: 2),
              Text(DateFormatter.timeAgo(comentario.fechaCreacion),
                  style: AppTextStyles.caption),
            ],
          ),
        ),
        if (esMio)
          GestureDetector(
            onTap: () => _mostrarOpciones(context, ref),
            child: const Padding(
              padding: EdgeInsets.only(left: 4),
              child: Icon(Icons.more_vert_rounded,
                  size: 16, color: AppColors.textTertiary),
            ),
          ),
      ],
    );
  }
}
