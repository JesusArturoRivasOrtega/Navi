import 'package:equatable/equatable.dart';

class PublicacionEntity extends Equatable {
  final String id;
  final String idUsuario;
  final String nombreUsuario;
  final String? urlFotoUsuario;
  final String idLugar;
  final String nombreLugar;
  final String? categoriaLugar;
  final String urlImagen;
  final String? descripcion;
  final List<String> etiquetas;
  final int totalLikes;
  final int totalComentarios;
  final bool meGustaAlUsuario;
  final bool guardadaPorUsuario;
  final DateTime fechaCreacion;

  const PublicacionEntity({
    required this.id,
    required this.idUsuario,
    required this.nombreUsuario,
    this.urlFotoUsuario,
    required this.idLugar,
    required this.nombreLugar,
    this.categoriaLugar,
    required this.urlImagen,
    this.descripcion,
    this.etiquetas = const [],
    this.totalLikes = 0,
    this.totalComentarios = 0,
    this.meGustaAlUsuario = false,
    this.guardadaPorUsuario = false,
    required this.fechaCreacion,
  });

  PublicacionEntity copyWith({
    int? totalLikes, int? totalComentarios,
    bool? meGustaAlUsuario, bool? guardadaPorUsuario,
  }) {
    return PublicacionEntity(
      id: id, idUsuario: idUsuario, nombreUsuario: nombreUsuario,
      urlFotoUsuario: urlFotoUsuario, idLugar: idLugar,
      nombreLugar: nombreLugar, categoriaLugar: categoriaLugar,
      urlImagen: urlImagen, descripcion: descripcion,
      etiquetas: etiquetas, fechaCreacion: fechaCreacion,
      totalLikes: totalLikes ?? this.totalLikes,
      totalComentarios: totalComentarios ?? this.totalComentarios,
      meGustaAlUsuario: meGustaAlUsuario ?? this.meGustaAlUsuario,
      guardadaPorUsuario: guardadaPorUsuario ?? this.guardadaPorUsuario,
    );
  }

  @override
  List<Object?> get props => [id, idUsuario, nombreUsuario, idLugar,
    nombreLugar, urlImagen, descripcion, etiquetas, totalLikes,
    totalComentarios, meGustaAlUsuario, guardadaPorUsuario, fechaCreacion];
}

class ComentarioEntity extends Equatable {
  final String id;
  final String idUsuario;
  final String nombreUsuario;
  final String? urlFotoUsuario;
  final String texto;
  final DateTime fechaCreacion;

  const ComentarioEntity({
    required this.id,
    required this.idUsuario,
    required this.nombreUsuario,
    this.urlFotoUsuario,
    required this.texto,
    required this.fechaCreacion,
  });

  @override
  List<Object?> get props =>
      [id, idUsuario, nombreUsuario, texto, fechaCreacion];
}

class LugarTendenciaEntity extends Equatable {
  final String idLugar;
  final String nombreLugar;
  final String urlImagen;
  final int totalPublicaciones;
  final String? categoria;

  const LugarTendenciaEntity({
    required this.idLugar, required this.nombreLugar,
    required this.urlImagen, required this.totalPublicaciones, this.categoria,
  });

  @override
  List<Object?> get props =>
      [idLugar, nombreLugar, urlImagen, totalPublicaciones, categoria];
}
