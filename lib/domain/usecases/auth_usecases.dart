import 'package:dartz/dartz.dart';
import '../../core/errors/failures.dart';
import '../entities/usuario_entity.dart';
import '../repositories/auth_repository.dart';

class IniciarSesionUseCase {
  final AuthRepository _repository;
  const IniciarSesionUseCase(this._repository);
  Future<Either<Failure, UsuarioEntity>> call({required String correo, required String contrasena}) =>
      _repository.iniciarSesion(correo: correo, contrasena: contrasena);
}

class RegistrarseUseCase {
  final AuthRepository _repository;
  const RegistrarseUseCase(this._repository);
  Future<Either<Failure, UsuarioEntity>> call({
    required String correo, required String contrasena,
    required String nombreCompleto, required String nombreUsuario,
  }) => _repository.registrarse(correo: correo, contrasena: contrasena,
        nombreCompleto: nombreCompleto, nombreUsuario: nombreUsuario);
}

class CerrarSesionUseCase {
  final AuthRepository _repository;
  const CerrarSesionUseCase(this._repository);
  Future<Either<Failure, Unit>> call() => _repository.cerrarSesion();
}

class ObtenerUsuarioActualUseCase {
  final AuthRepository _repository;
  const ObtenerUsuarioActualUseCase(this._repository);
  Future<UsuarioEntity?> call() => _repository.obtenerUsuarioActual();
}

class RecuperarContrasenaUseCase {
  final AuthRepository _repository;
  const RecuperarContrasenaUseCase(this._repository);
  Future<Either<Failure, Unit>> call(String correo) =>
      _repository.recuperarContrasena(correo);
}
