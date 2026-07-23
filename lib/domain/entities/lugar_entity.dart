import 'package:equatable/equatable.dart';

class LugarEntity extends Equatable {
  final String id;
  final String nombre;
  final String categoria;
  final String descripcion;
  final String? contextoHistorico;
  final String urlImagen;
  final double latitud;
  final double longitud;
  final String direccion;
  final String horario;
  final double calificacion;
  final int totalResenas;
  final List<String> etiquetas;
  final bool esDestacado;
  final bool estaActivo;
  final int totalVisitas;
  final DateTime fechaCreacion;
  final DateTime fechaActualizacion;

  const LugarEntity({
    required this.id,
    required this.nombre,
    required this.categoria,
    required this.descripcion,
    this.contextoHistorico,
    required this.urlImagen,
    required this.latitud,
    required this.longitud,
    required this.direccion,
    required this.horario,
    this.calificacion = 0.0,
    this.totalResenas = 0,
    this.etiquetas = const [],
    this.esDestacado = false,
    this.estaActivo = true,
    this.totalVisitas = 0,
    required this.fechaCreacion,
    required this.fechaActualizacion,
  });

  LugarEntity copyWith({
    String? nombre, String? categoria, String? descripcion,
    String? contextoHistorico, String? urlImagen,
    double? latitud, double? longitud, String? direccion,
    String? horario, double? calificacion, int? totalResenas,
    List<String>? etiquetas, bool? esDestacado, bool? estaActivo, int? totalVisitas,
  }) {
    return LugarEntity(
      id: id, fechaCreacion: fechaCreacion,
      nombre: nombre ?? this.nombre,
      categoria: categoria ?? this.categoria,
      descripcion: descripcion ?? this.descripcion,
      contextoHistorico: contextoHistorico ?? this.contextoHistorico,
      urlImagen: urlImagen ?? this.urlImagen,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      direccion: direccion ?? this.direccion,
      horario: horario ?? this.horario,
      calificacion: calificacion ?? this.calificacion,
      totalResenas: totalResenas ?? this.totalResenas,
      etiquetas: etiquetas ?? this.etiquetas,
      esDestacado: esDestacado ?? this.esDestacado,
      estaActivo: estaActivo ?? this.estaActivo,
      totalVisitas: totalVisitas ?? this.totalVisitas,
      fechaActualizacion: DateTime.now(),
    );
  }

  @override
  List<Object?> get props => [id, nombre, categoria, descripcion,
    contextoHistorico, urlImagen, latitud, longitud, direccion, horario,
    calificacion, totalResenas, etiquetas, esDestacado, estaActivo,
    totalVisitas, fechaCreacion, fechaActualizacion];
}
