import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../core/errors/exceptions.dart';
import '../models/todos_models.dart';

abstract class AuthDataSource {
  Stream<UsuarioModel?> get cambiosEstadoAuth;
  Future<UsuarioModel?> obtenerUsuarioActual();
  Future<UsuarioModel> iniciarSesion({required String correo, required String contrasena});
  Future<UsuarioModel> registrarse({
    required String correo, required String contrasena,
    required String nombreCompleto, required String nombreUsuario,
  });
  Future<void> cerrarSesion();
  Future<void> recuperarContrasena(String correo);
}

class AuthDataSourceImpl implements AuthDataSource {
  final FirebaseAuth _firebaseAuth;
  final FirebaseFirestore _firestore;

  const AuthDataSourceImpl({
    required FirebaseAuth firebaseAuth,
    required FirebaseFirestore firestore,
  })  : _firebaseAuth = firebaseAuth,
        _firestore = firestore;

  @override
  Stream<UsuarioModel?> get cambiosEstadoAuth {
    return _firebaseAuth.authStateChanges().asyncMap((user) async {
      if (user == null) return null;

      for (int intento = 0; intento < 4; intento++) {
        try {
          final doc = await _firestore.collection('users').doc(user.uid).get();
          if (doc.exists) {
            return UsuarioModel.fromFirestore(doc);
          }
        } catch (_) {}
        if (intento < 3) {
          await Future.delayed(Duration(milliseconds: 400 * (intento + 1)));
        }
      }

      try {
        final modelo = UsuarioModel(
          id: user.uid,
          correo: user.email ?? '',
          nombreCompleto: user.displayName ?? user.email?.split('@').first ?? '',
          nombreUsuario: (user.email ?? 'user')
              .split('@').first.toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9_]'), '_'),
          fechaCreacion: DateTime.now(),
        );
        await _firestore.collection('users').doc(user.uid).set(
          modelo.toFirestore(),
          SetOptions(merge: true),
        );
        return modelo;
      } catch (_) {
        return null;
      }
    });
  }

  @override
  Future<UsuarioModel?> obtenerUsuarioActual() async {
    final user = _firebaseAuth.currentUser;
    if (user == null) return null;
    try {
      return await _fetchUsuario(user.uid);
    } catch (_) {
      return null;
    }
  }

  @override
  Future<UsuarioModel> iniciarSesion({
    required String correo, required String contrasena,
  }) async {
    try {
      final cred = await _firebaseAuth.signInWithEmailAndPassword(
        email: correo.trim(), password: contrasena,
      );
      final uid = cred.user!.uid;
      final doc = await _firestore.collection('users').doc(uid).get();
      if (!doc.exists) {
        final modelo = UsuarioModel(
          id: uid,
          correo: correo.trim(),
          nombreCompleto: cred.user!.displayName ?? correo.split('@').first,
          nombreUsuario: correo.split('@').first.toLowerCase().replaceAll(RegExp(r'[^a-z0-9_]'), '_'),
          fechaCreacion: DateTime.now(),
        );
        await _firestore.collection('users').doc(uid).set(modelo.toFirestore());
        return modelo;
      }
      return UsuarioModel.fromFirestore(doc);
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapearErrorAuth(e.code));
    } catch (e) {
      if (e is AuthException) rethrow;
      throw AuthException('Error al iniciar sesión: $e');
    }
  }

  @override
  Future<UsuarioModel> registrarse({
    required String correo, required String contrasena,
    required String nombreCompleto, required String nombreUsuario,
  }) async {
    UserCredential? cred;
    try {
      cred = await _firebaseAuth.createUserWithEmailAndPassword(
        email: correo.trim(), password: contrasena,
      );

      final existe = await _firestore
          .collection('users')
          .where('username', isEqualTo: nombreUsuario.trim().toLowerCase())
          .limit(1).get();
      if (existe.docs.isNotEmpty) {
        await cred.user!.delete();
        throw const AuthException('El nombre de usuario ya está en uso');
      }

      await cred.user!.updateDisplayName(nombreCompleto.trim());
      final modelo = UsuarioModel(
        id: cred.user!.uid, correo: correo.trim(),
        nombreCompleto: nombreCompleto.trim(),
        nombreUsuario: nombreUsuario.trim().toLowerCase(),
        fechaCreacion: DateTime.now(),
      );
      await _firestore.collection('users').doc(cred.user!.uid).set(modelo.toFirestore());
      return modelo;
    } on FirebaseAuthException catch (e) {
      throw AuthException(_mapearErrorAuth(e.code));
    } on AuthException {
      rethrow;
    } catch (e) {
      throw AuthException('Error al registrarse: $e');
    }
  }

  @override
  Future<void> cerrarSesion() async {
    try { await _firebaseAuth.signOut(); }
    catch (_) { throw const AuthException('Error al cerrar sesión'); }
  }

  @override
  Future<void> recuperarContrasena(String correo) async {
    try { await _firebaseAuth.sendPasswordResetEmail(email: correo.trim()); }
    on FirebaseAuthException catch (e) { throw AuthException(_mapearErrorAuth(e.code)); }
  }

  Future<UsuarioModel> _fetchUsuario(String uid) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) throw const NotFoundException('Usuario no encontrado');
    return UsuarioModel.fromFirestore(doc);
  }

  String _mapearErrorAuth(String code) {
    switch (code) {
      case 'user-not-found':      return 'No existe una cuenta con este correo';
      case 'wrong-password':      return 'Contraseña incorrecta';
      case 'email-already-in-use':return 'Este correo ya está registrado';
      case 'invalid-email':       return 'Correo inválido';
      case 'user-disabled':       return 'Esta cuenta ha sido deshabilitada';
      case 'weak-password':        return 'La contraseña es muy débil (mínimo 6 caracteres)';
      case 'too-many-requests':   return 'Demasiados intentos. Intenta más tarde';
      case 'network-request-failed': return 'Sin conexión a internet';
      case 'invalid-credential':  return 'Correo o contraseña incorrectos';
      default: return 'Error de autenticación ($code)';
    }
  }
}