import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/models/todos_models.dart';
import 'legacy_pages_view_models.dart';
import 'social_list_types.dart';

class SeguidoresSiguiendoArgs {
  final String idUsuario;
  final TipoListaSocial tipo;

  const SeguidoresSiguiendoArgs({
    required this.idUsuario,
    required this.tipo,
  });

  @override
  bool operator ==(Object other) {
    return identical(this, other) ||
        other is SeguidoresSiguiendoArgs &&
            other.idUsuario == idUsuario &&
            other.tipo == tipo;
  }

  @override
  int get hashCode => Object.hash(idUsuario, tipo);
}

final seguidoresSiguiendoViewModelProvider = Provider.autoDispose
    .family<SeguidoresSiguiendoViewModel, SeguidoresSiguiendoArgs>((ref, args) {
  return SeguidoresSiguiendoViewModel(
    idUsuario: args.idUsuario,
    tipo: args.tipo,
    future: args.tipo == TipoListaSocial.seguidores
        ? ref
            .read(legacyPerfilDataSourceProvider)
            .obtenerSeguidores(args.idUsuario)
        : ref
            .read(legacyPerfilDataSourceProvider)
            .obtenerSiguiendo(args.idUsuario),
  );
});

class SeguidoresSiguiendoViewModel {
  final String idUsuario;
  final TipoListaSocial tipo;
  final Future<List<PerfilModel>> future;

  const SeguidoresSiguiendoViewModel({
    required this.idUsuario,
    required this.tipo,
    required this.future,
  });

  String get title =>
      tipo == TipoListaSocial.seguidores ? 'Seguidores' : 'Siguiendo';
}
