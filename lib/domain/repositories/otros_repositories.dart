import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/publicacion_entity.dart';
import '../entities/perfil_entity.dart';
import '../entities/lugar_entity.dart';


abstract class FeedRepository {
  Stream<List<PublicacionEntity>> observarFeed();
  Stream<List<PublicacionEntity>> observarPublicacionesDeUsuario(String userId);
  Stream<List<PublicacionEntity>> observarPublicacionesGuardadas(String userId);
  Stream<List<PublicacionEntity>> observarPublicacionesDeLugar(String placeId);
  Future<Either<Failure, List<LugarTendenciaEntity>>> obtenerTendencias();
  Future<Either<Failure, int>> alternarMeGusta(String idPublicacion);
  Future<Either<Failure, Unit>> alternarGuardarPublicacion(String idPublicacion);
  Future<Either<Failure, PublicacionEntity>> crearPublicacion({
    required String idLugar,
    required String nombreLugar,
    required String? categoriaLugar,
    required String urlImagen,
    required String? descripcion,
    required List<String> etiquetas,
  });
}


abstract class PerfilRepository {
  Stream<PerfilEntity?> observarPerfilActual();
  Stream<PerfilEntity?> observarPerfilPorId(String idUsuario);
  Future<Either<Failure, PerfilEntity>> obtenerPerfilPorId(String idUsuario);
  Future<Either<Failure, PerfilEntity>> actualizarPerfil({
    required String idUsuario,
    required String nombreCompleto,
    required String nombreUsuario,
    required String? biografia,
  });
  Future<Either<Failure, String>> subirFotoPerfil({
    required String idUsuario,
    required File archivoImagen,
  });
  Future<bool> estaSiguiendo(String idUsuario);
  Future<Either<Failure, Unit>> seguirUsuario(String idUsuario);
  Future<Either<Failure, Unit>> dejarDeSeguir(String idUsuario);
}


class EstadisticasAdmin {
  final int visitasHoy;
  final int nuevasPublicaciones;
  final double calificacionPromedio;
  final int lugaresActivos;
  final int usuariosRegistrados;
  final int totalPublicaciones;
  final int visitasTotales;
  final List<VisitaMensual> visitasMensuales;
  final List<PublicacionMensual> publicacionesMensuales;

  const EstadisticasAdmin({
    required this.visitasHoy,
    required this.nuevasPublicaciones,
    required this.calificacionPromedio,
    required this.lugaresActivos,
    required this.usuariosRegistrados,
    required this.totalPublicaciones,
    required this.visitasTotales,
    required this.visitasMensuales,
    required this.publicacionesMensuales,
  });
}

class VisitaMensual {
  final String mes;
  final int visitas;
  const VisitaMensual({required this.mes, required this.visitas});
}

class PublicacionMensual {
  final String mes;
  final int publicaciones;
  const PublicacionMensual({
    required this.mes,
    required this.publicaciones,
  });
}

abstract class AdminRepository {
  Future<Either<Failure, EstadisticasAdmin>> obtenerEstadisticas();
  Stream<List<LugarEntity>> observarTodosLosLugares();
  Future<Either<Failure, LugarEntity>> agregarLugar({
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  });
  Future<Either<Failure, LugarEntity>> actualizarLugar({
    required String idLugar,
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  });
  Future<Either<Failure, Unit>> eliminarLugar(String idLugar);
  Future<Either<Failure, Unit>> alternarActivoLugar(
      String idLugar,
      bool estaActivo,
      );
  Future<Either<Failure, Unit>> alternarDestacadoLugar(
      String idLugar,
      bool esDestacado,
      );
}