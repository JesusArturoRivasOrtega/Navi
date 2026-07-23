import 'package:equatable/equatable.dart';

class UsuarioEntity extends Equatable {
  final String id;
  final String correo;
  final String nombreCompleto;
  final String nombreUsuario;
  final String? urlFoto;
  final String? biografia;
  final bool esAdmin;
  final int totalFotos;
  final int totalSeguidores;
  final int totalSiguiendo;
  final int totalLikes;
  final List<String> idsLugaresVisitados;
  final List<String> idsLugaresGuardados;
  final DateTime fechaCreacion;

  const UsuarioEntity({
    required this.id,
    required this.correo,
    required this.nombreCompleto,
    required this.nombreUsuario,
    this.urlFoto,
    this.biografia,
    this.esAdmin = false,
    this.totalFotos = 0,
    this.totalSeguidores = 0,
    this.totalSiguiendo = 0,
    this.totalLikes = 0,
    this.idsLugaresVisitados = const [],
    this.idsLugaresGuardados = const [],
    required this.fechaCreacion,
  });

  UsuarioEntity copyWith({
    String? nombreCompleto, String? nombreUsuario, String? urlFoto,
    String? biografia, int? totalFotos, int? totalSeguidores,
    int? totalSiguiendo, int? totalLikes,
    List<String>? idsLugaresVisitados, List<String>? idsLugaresGuardados,
  }) {
    return UsuarioEntity(
      id: id, correo: correo, esAdmin: esAdmin, fechaCreacion: fechaCreacion,
      nombreCompleto: nombreCompleto ?? this.nombreCompleto,
      nombreUsuario: nombreUsuario ?? this.nombreUsuario,
      urlFoto: urlFoto ?? this.urlFoto,
      biografia: biografia ?? this.biografia,
      totalFotos: totalFotos ?? this.totalFotos,
      totalSeguidores: totalSeguidores ?? this.totalSeguidores,
      totalSiguiendo: totalSiguiendo ?? this.totalSiguiendo,
      totalLikes: totalLikes ?? this.totalLikes,
      idsLugaresVisitados: idsLugaresVisitados ?? this.idsLugaresVisitados,
      idsLugaresGuardados: idsLugaresGuardados ?? this.idsLugaresGuardados,
    );
  }

  @override
  List<Object?> get props => [id, correo, nombreCompleto, nombreUsuario,
    urlFoto, biografia, esAdmin, totalFotos, totalSeguidores,
    totalSiguiendo, totalLikes, idsLugaresVisitados, idsLugaresGuardados, fechaCreacion];
}
