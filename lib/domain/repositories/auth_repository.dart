import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/usuario_entity.dart';

abstract class AuthRepository {
  Stream<UsuarioEntity?> get cambiosEstadoAuth;
  Future<UsuarioEntity?> obtenerUsuarioActual();
  Future<Either<Failure, UsuarioEntity>> iniciarSesion({
    required String correo, required String contrasena,
  });
  Future<Either<Failure, UsuarioEntity>> registrarse({
    required String correo, required String contrasena,
    required String nombreCompleto, required String nombreUsuario,
  });
  Future<Either<Failure, Unit>> cerrarSesion();
  Future<Either<Failure, Unit>> recuperarContrasena(String correo);
}
