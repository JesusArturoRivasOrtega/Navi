import 'dart:io';
import 'package:dartz/dartz.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/failures.dart';
import '../../domain/entities/usuario_entity.dart';
import '../../domain/entities/lugar_entity.dart';
import '../../domain/entities/publicacion_entity.dart';
import '../../domain/entities/perfil_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/repositories/lugares_repository.dart';
import '../../domain/repositories/otros_repositories.dart';
import '../sources/auth_datasource.dart';
import '../sources/lugares_datasource.dart';
import '../sources/feed_datasource.dart';
import '../sources/perfil_datasource.dart';
import '../sources/admin_datasource.dart';



class AuthRepositoryImpl implements AuthRepository {
  final AuthDataSource _source;
  const AuthRepositoryImpl(this._source);

  @override
  Stream<UsuarioEntity?> get cambiosEstadoAuth => _source.cambiosEstadoAuth;

  @override
  Future<UsuarioEntity?> obtenerUsuarioActual() async {
    try {
      return await _source.obtenerUsuarioActual();
    } catch (_) {
      return null;
    }
  }

  @override
  Future<Either<Failure, UsuarioEntity>> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async {
    try {
      return Right(
        await _source.iniciarSesion(
          correo: correo,
          contrasena: contrasena,
        ),
      );
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, UsuarioEntity>> registrarse({
    required String correo,
    required String contrasena,
    required String nombreCompleto,
    required String nombreUsuario,
  }) async {
    try {
      return Right(
        await _source.registrarse(
          correo: correo,
          contrasena: contrasena,
          nombreCompleto: nombreCompleto,
          nombreUsuario: nombreUsuario,
        ),
      );
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> cerrarSesion() async {
    try {
      await _source.cerrarSesion();
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> recuperarContrasena(String correo) async {
    try {
      await _source.recuperarContrasena(correo);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}


class LugaresRepositoryImpl implements LugaresRepository {
  final LugaresDataSource _source;
  const LugaresRepositoryImpl(this._source);

  @override
  Stream<List<LugarEntity>> observarLugares() => _source.observarLugares();

  @override
  Stream<List<LugarEntity>> observarLugaresPorCategoria(String? categoria) =>
      _source.observarLugaresPorCategoria(categoria);

  @override
  Future<Either<Failure, LugarEntity>> obtenerLugarPorId(String id) async {
    try {
      return Right(await _source.obtenerLugarPorId(id));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<LugarEntity>>> buscarLugares(
      String consulta,
      ) async {
    try {
      return Right(await _source.buscarLugares(consulta));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<LugarEntity>>> obtenerLugares() async {
    try {
      return Right(await _source.obtenerLugares());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, List<LugarEntity>>> obtenerLugaresDestacados() async {
    try {
      final todos = await _source.obtenerLugares();
      return Right(todos.where((l) => l.esDestacado).toList());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> alternarGuardarLugar(String idLugar) async {
    try {
      await _source.alternarGuardarLugar(idLugar);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> marcarComoVisitado(String idLugar) async {
    try {
      await _source.marcarComoVisitado(idLugar);
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> desmarcarVisitado(String idLugar) async {
    try {
      await _source.desmarcarVisitado(idLugar);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> calificarLugar(
      String idLugar, double calificacion) async {
    try {
      await _source.calificarLugar(idLugar, calificacion);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<double?> obtenerMiCalificacion(String idLugar) =>
      _source.obtenerMiCalificacion(idLugar);
}


class FeedRepositoryImpl implements FeedRepository {
  final FeedDataSource _source;
  const FeedRepositoryImpl(this._source);

  @override
  Stream<List<PublicacionEntity>> observarFeed() => _source.observarFeed();

  @override
  Stream<List<PublicacionEntity>> observarPublicacionesDeUsuario(String userId) {
    return _source.observarPublicacionesDeUsuario(userId);
  }

  @override
  Stream<List<PublicacionEntity>> observarPublicacionesGuardadas(
      String userId,
      ) {
    return _source.observarPublicacionesGuardadas(userId);
  }

  @override
  Stream<List<PublicacionEntity>> observarPublicacionesDeLugar(String placeId) {
    return _source.observarPublicacionesDeLugar(placeId);
  }

  @override
  Future<Either<Failure, List<LugarTendenciaEntity>>> obtenerTendencias() async {
    try {
      return Right(await _source.obtenerTendencias());
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, int>> alternarMeGusta(String idPublicacion) async {
    try {
      return Right(await _source.alternarMeGusta(idPublicacion));
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> alternarGuardarPublicacion(
      String idPublicacion,
      ) async {
    try {
      await _source.alternarGuardarPublicacion(idPublicacion);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, PublicacionEntity>> crearPublicacion({
    required String idLugar,
    required String nombreLugar,
    required String? categoriaLugar,
    required String urlImagen,
    required String? descripcion,
    required List<String> etiquetas,
  }) async {
    try {
      return Right(
        await _source.crearPublicacion(
          idLugar: idLugar,
          nombreLugar: nombreLugar,
          categoriaLugar: categoriaLugar,
          urlImagen: urlImagen,
          descripcion: descripcion,
          etiquetas: etiquetas,
        ),
      );
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}


class PerfilRepositoryImpl implements PerfilRepository {
  final PerfilDataSource _source;
  const PerfilRepositoryImpl(this._source);

  @override
  Stream<PerfilEntity?> observarPerfilActual() => _source.observarPerfilActual();

  @override
  Future<Either<Failure, PerfilEntity>> obtenerPerfilPorId(
      String idUsuario,
      ) async {
    try {
      return Right(await _source.obtenerPerfilPorId(idUsuario));
    } on NotFoundException catch (e) {
      return Left(NotFoundFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, PerfilEntity>> actualizarPerfil({
    required String idUsuario,
    required String nombreCompleto,
    required String nombreUsuario,
    required String? biografia,
  }) async {
    try {
      return Right(
        await _source.actualizarPerfil(
          idUsuario: idUsuario,
          nombreCompleto: nombreCompleto,
          nombreUsuario: nombreUsuario,
          biografia: biografia,
        ),
      );
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Stream<PerfilEntity?> observarPerfilPorId(String idUsuario) =>
      _source.observarPerfilPorId(idUsuario);

  @override
  Future<bool> estaSiguiendo(String idUsuario) =>
      _source.estaSiguiendo(idUsuario);

  @override
  Future<Either<Failure, Unit>> seguirUsuario(String idUsuario) async {
    try {
      await _source.seguirUsuario(idUsuario);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> dejarDeSeguir(String idUsuario) async {
    try {
      await _source.dejarDeSeguir(idUsuario);
      return const Right(unit);
    } on AuthException catch (e) {
      return Left(AuthFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, String>> subirFotoPerfil({
    required String idUsuario,
    required File archivoImagen,
  }) async {
    try {
      return Right(
        await _source.subirFotoPerfil(
          idUsuario: idUsuario,
          archivoImagen: archivoImagen,
        ),
      );
    } on StorageException catch (e) {
      return Left(StorageFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}

class AdminRepositoryImpl implements AdminRepository {
  final AdminDataSource _source;
  const AdminRepositoryImpl(this._source);

  @override
  Future<Either<Failure, EstadisticasAdmin>> obtenerEstadisticas() async {
    try {
      return Right(await _source.obtenerEstadisticas());
    } on ServerException catch (e) {
      return Left(ServerFailure(e.message));
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Stream<List<LugarEntity>> observarTodosLosLugares() =>
      _source.observarTodosLosLugares();

  @override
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
  }) async {
    try {
      return Right(
        await _source.agregarLugar(
          nombre: nombre,
          categoria: categoria,
          descripcion: descripcion,
          contextoHistorico: contextoHistorico,
          urlImagen: urlImagen,
          latitud: latitud,
          longitud: longitud,
          direccion: direccion,
          horario: horario,
        ),
      );
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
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
  }) async {
    try {
      return Right(
        await _source.actualizarLugar(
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
        ),
      );
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> eliminarLugar(String idLugar) async {
    try {
      await _source.eliminarLugar(idLugar);
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> alternarActivoLugar(
      String idLugar,
      bool estaActivo,
      ) async {
    try {
      await _source.alternarActivoLugar(idLugar, estaActivo);
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }

  @override
  Future<Either<Failure, Unit>> alternarDestacadoLugar(
      String idLugar,
      bool esDestacado,
      ) async {
    try {
      await _source.alternarDestacadoLugar(idLugar, esDestacado);
      return const Right(unit);
    } catch (_) {
      return const Left(UnknownFailure());
    }
  }
}