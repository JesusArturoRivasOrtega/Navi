import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/publicacion_entity.dart';
import '../entities/perfil_entity.dart';
import '../entities/lugar_entity.dart';
import '../repositories/otros_repositories.dart';



class ObservarFeedUseCase {
  final FeedRepository _r;
  const ObservarFeedUseCase(this._r);
  Stream<List<PublicacionEntity>> call() => _r.observarFeed();
}

class ObservarPublicacionesDeUsuarioUseCase {
  final FeedRepository _r;
  const ObservarPublicacionesDeUsuarioUseCase(this._r);

  Stream<List<PublicacionEntity>> call(String userId) =>
      _r.observarPublicacionesDeUsuario(userId);
}

class ObservarPublicacionesGuardadasUseCase {
  final FeedRepository _r;
  const ObservarPublicacionesGuardadasUseCase(this._r);

  Stream<List<PublicacionEntity>> call(String userId) =>
      _r.observarPublicacionesGuardadas(userId);
}

class ObservarPublicacionesDeLugarUseCase {
  final FeedRepository _r;
  const ObservarPublicacionesDeLugarUseCase(this._r);

  Stream<List<PublicacionEntity>> call(String placeId) =>
      _r.observarPublicacionesDeLugar(placeId);
}

class ObtenerTendenciasUseCase {
  final FeedRepository _r;
  const ObtenerTendenciasUseCase(this._r);
  Future<Either<Failure, List<LugarTendenciaEntity>>> call() =>
      _r.obtenerTendencias();
}

class AlternarMeGustaUseCase {
  final FeedRepository _r;
  const AlternarMeGustaUseCase(this._r);
  Future<Either<Failure, int>> call(String idPublicacion) =>
      _r.alternarMeGusta(idPublicacion);
}

class AlternarGuardarPublicacionUseCase {
  final FeedRepository _r;
  const AlternarGuardarPublicacionUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idPublicacion) =>
      _r.alternarGuardarPublicacion(idPublicacion);
}


class ObservarPerfilActualUseCase {
  final PerfilRepository _r;
  const ObservarPerfilActualUseCase(this._r);
  Stream<PerfilEntity?> call() => _r.observarPerfilActual();
}

class ActualizarPerfilUseCase {
  final PerfilRepository _r;
  const ActualizarPerfilUseCase(this._r);
  Future<Either<Failure, PerfilEntity>> call({
    required String idUsuario,
    required String nombreCompleto,
    required String nombreUsuario,
    required String? biografia,
  }) =>
      _r.actualizarPerfil(
        idUsuario: idUsuario,
        nombreCompleto: nombreCompleto,
        nombreUsuario: nombreUsuario,
        biografia: biografia,
      );
}

class SubirFotoPerfilUseCase {
  final PerfilRepository _r;
  const SubirFotoPerfilUseCase(this._r);
  Future<Either<Failure, String>> call({
    required String idUsuario,
    required File archivoImagen,
  }) =>
      _r.subirFotoPerfil(
        idUsuario: idUsuario,
        archivoImagen: archivoImagen,
      );
}

class ObservarPerfilPorIdUseCase {
  final PerfilRepository _r;
  const ObservarPerfilPorIdUseCase(this._r);
  Stream<PerfilEntity?> call(String idUsuario) =>
      _r.observarPerfilPorId(idUsuario);
}

class SeguirUsuarioUseCase {
  final PerfilRepository _r;
  const SeguirUsuarioUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idUsuario) =>
      _r.seguirUsuario(idUsuario);
}

class DejarDeSeguirUseCase {
  final PerfilRepository _r;
  const DejarDeSeguirUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idUsuario) =>
      _r.dejarDeSeguir(idUsuario);
}

class EstaSiguiendoUseCase {
  final PerfilRepository _r;
  const EstaSiguiendoUseCase(this._r);
  Future<bool> call(String idUsuario) => _r.estaSiguiendo(idUsuario);
}


class ObtenerEstadisticasUseCase {
  final AdminRepository _r;
  const ObtenerEstadisticasUseCase(this._r);
  Future<Either<Failure, EstadisticasAdmin>> call() =>
      _r.obtenerEstadisticas();
}

class ObservarTodosLosLugaresUseCase {
  final AdminRepository _r;
  const ObservarTodosLosLugaresUseCase(this._r);
  Stream<List<LugarEntity>> call() => _r.observarTodosLosLugares();
}

class AgregarLugarUseCase {
  final AdminRepository _r;
  const AgregarLugarUseCase(this._r);
  Future<Either<Failure, LugarEntity>> call({
    required String nombre,
    required String categoria,
    required String descripcion,
    required String? contextoHistorico,
    required String urlImagen,
    required double latitud,
    required double longitud,
    required String direccion,
    required String horario,
  }) =>
      _r.agregarLugar(
        nombre: nombre,
        categoria: categoria,
        descripcion: descripcion,
        contextoHistorico: contextoHistorico,
        urlImagen: urlImagen,
        latitud: latitud,
        longitud: longitud,
        direccion: direccion,
        horario: horario,
      );
}

class ActualizarLugarUseCase {
  final AdminRepository _r;
  const ActualizarLugarUseCase(this._r);
  Future<Either<Failure, LugarEntity>> call({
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
  }) =>
      _r.actualizarLugar(
        idLugar: idLugar,
        nombre: nombre,
        categoria: categoria,
        descripcion: descripcion,
        contextoHistorico: contextoHistorico,
        urlImagen: urlImagen,
        latitud: latitud,
        longitud: longitud,
        direccion: direccion,
        horario: horario,
      );
}

class EliminarLugarUseCase {
  final AdminRepository _r;
  const EliminarLugarUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar) => _r.eliminarLugar(idLugar);
}

class AlternarActivoLugarUseCase {
  final AdminRepository _r;
  const AlternarActivoLugarUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar, bool estaActivo) =>
      _r.alternarActivoLugar(idLugar, estaActivo);
}

class AlternarDestacadoLugarUseCase {
  final AdminRepository _r;
  const AlternarDestacadoLugarUseCase(this._r);
  Future<Either<Failure, Unit>> call(String idLugar, bool esDestacado) =>
      _r.alternarDestacadoLugar(idLugar, esDestacado);
}