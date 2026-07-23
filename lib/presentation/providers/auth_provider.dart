import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/sources/auth_datasource.dart';
import '../../data/repositories/todos_repositories_impl.dart';
import '../../domain/entities/usuario_entity.dart';
import '../../domain/repositories/auth_repository.dart';
import '../../domain/usecases/auth_usecases.dart';


final firebaseAuthProvider   = Provider<FirebaseAuth>((ref) => FirebaseAuth.instance);
final firestoreProvider       = Provider<FirebaseFirestore>((ref) => FirebaseFirestore.instance);
final firebaseStorageProvider = Provider<FirebaseStorage>((ref) => FirebaseStorage.instance);


final authDataSourceProvider = Provider<AuthDataSource>((ref) {
  return AuthDataSourceImpl(
    firebaseAuth: ref.watch(firebaseAuthProvider),
    firestore: ref.watch(firestoreProvider),
  );
});

final authRepositoryProvider = Provider<AuthRepository>((ref) {
  return AuthRepositoryImpl(ref.watch(authDataSourceProvider));
});


final iniciarSesionProvider       = Provider((ref) => IniciarSesionUseCase(ref.watch(authRepositoryProvider)));
final registrarseProvider          = Provider((ref) => RegistrarseUseCase(ref.watch(authRepositoryProvider)));
final cerrarSesionProvider         = Provider((ref) => CerrarSesionUseCase(ref.watch(authRepositoryProvider)));
final recuperarContrasenaProvider  = Provider((ref) => RecuperarContrasenaUseCase(ref.watch(authRepositoryProvider)));


final estadoAuthProvider = StreamProvider<UsuarioEntity?>((ref) {
  return ref.watch(authRepositoryProvider).cambiosEstadoAuth;
});

final usuarioActualProvider = Provider<UsuarioEntity?>((ref) {
  return ref.watch(estadoAuthProvider).valueOrNull;
});

final estaAutenticadoProvider = Provider<bool>((ref) {
  return ref.watch(usuarioActualProvider) != null;
});

final esAdminProvider = Provider<bool>((ref) {
  return ref.watch(usuarioActualProvider)?.esAdmin ?? false;
});


class AuthState {
  final bool estaCargando;
  final String? mensajeError;
  final bool exitoso;

  const AuthState({
    this.estaCargando = false,
    this.mensajeError,
    this.exitoso = false,
  });

  AuthState copyWith({
    bool? estaCargando,
    String? mensajeError,
    bool? exitoso,
    bool limpiarError = false,
  }) =>
      AuthState(
        estaCargando: estaCargando ?? this.estaCargando,
        mensajeError: limpiarError ? null : mensajeError ?? this.mensajeError,
        exitoso: exitoso ?? this.exitoso,
      );
}


class AuthNotifier extends StateNotifier<AuthState> {
  final IniciarSesionUseCase _iniciarSesion;
  final RegistrarseUseCase _registrarse;
  final CerrarSesionUseCase _cerrarSesion;
  final RecuperarContrasenaUseCase _recuperarContrasena;

  AuthNotifier({
    required IniciarSesionUseCase iniciarSesion,
    required RegistrarseUseCase registrarse,
    required CerrarSesionUseCase cerrarSesion,
    required RecuperarContrasenaUseCase recuperarContrasena,
  })  : _iniciarSesion = iniciarSesion,
        _registrarse = registrarse,
        _cerrarSesion = cerrarSesion,
        _recuperarContrasena = recuperarContrasena,
        super(const AuthState());

  Future<void> login({required String correo, required String contrasena}) async {
    state = state.copyWith(estaCargando: true, limpiarError: true, exitoso: false);
    final resultado = await _iniciarSesion(correo: correo, contrasena: contrasena);
    resultado.fold(
      (fallo) => state = state.copyWith(estaCargando: false, mensajeError: fallo.message),
      (_) => state = state.copyWith(estaCargando: false, exitoso: true),
    );
  }

  Future<void> registro({
    required String correo,
    required String contrasena,
    required String nombreCompleto,
    required String nombreUsuario,
  }) async {
    state = state.copyWith(estaCargando: true, limpiarError: true, exitoso: false);
    final resultado = await _registrarse(
      correo: correo,
      contrasena: contrasena,
      nombreCompleto: nombreCompleto,
      nombreUsuario: nombreUsuario,
    );
    resultado.fold(
      (fallo) => state = state.copyWith(estaCargando: false, mensajeError: fallo.message),
      (_) => state = state.copyWith(estaCargando: false, exitoso: true),
    );
  }

  Future<void> salir() async {
    await _cerrarSesion();
    state = const AuthState();
  }

  Future<bool> enviarRecuperacion(String correo) async {
    state = state.copyWith(estaCargando: true, limpiarError: true);
    final resultado = await _recuperarContrasena(correo);
    state = state.copyWith(estaCargando: false);
    return resultado.isRight();
  }

  void limpiarError() => state = state.copyWith(limpiarError: true);
}

final authNotifierProvider =
    StateNotifierProvider<AuthNotifier, AuthState>((ref) {
  return AuthNotifier(
    iniciarSesion: ref.watch(iniciarSesionProvider),
    registrarse: ref.watch(registrarseProvider),
    cerrarSesion: ref.watch(cerrarSesionProvider),
    recuperarContrasena: ref.watch(recuperarContrasenaProvider),
  );
});
