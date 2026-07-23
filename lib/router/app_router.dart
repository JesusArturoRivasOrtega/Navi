import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../presentation/admin/admin_dashboard_page.dart';
import '../presentation/admin/admin_mapa_page.dart';
import '../presentation/auth/login_page.dart';
import '../presentation/auth/registro_page.dart';
import '../presentation/camara/camara_page.dart';
import '../presentation/feed/feed_page.dart';
import '../presentation/lugares/mapa_page.dart';
import '../presentation/perfil/perfil_page.dart';
import '../presentation/perfil/perfil_publico_page.dart';
import '../presentation/providers/auth_provider.dart';
import 'main_shell.dart';

abstract class Rutas {
  static const String login = '/login';
  static const String registro = '/registro';
  static const String mapa = '/mapa';
  static const String feed = '/feed';
  static const String camara = '/camara';
  static const String perfil = '/perfil';
  static const String usuario = '/usuario';
  static const String admin = '/admin';
  static const String adminMapa = '/admin/mapa';
}

final appRouterProvider = Provider<GoRouter>((ref) {
  final estadoAuth = ref.watch(estadoAuthProvider);
  final esAdmin = ref.watch(esAdminProvider);

  return GoRouter(
    initialLocation: Rutas.login,
    redirect: (context, state) {
      final estaLogueado = estadoAuth.valueOrNull != null;
      final estaCargando = estadoAuth.isLoading;

      if (estaCargando) return null;

      final enAuth = state.matchedLocation == Rutas.login ||
          state.matchedLocation == Rutas.registro;
      final enAdmin = state.matchedLocation == Rutas.admin ||
          state.matchedLocation == Rutas.adminMapa;

      if (!estaLogueado && !enAuth) {
        return Rutas.login;
      }

      if (estaLogueado && enAdmin && !esAdmin) {
        return Rutas.mapa;
      }

      if (estaLogueado && enAuth) {
        return Rutas.mapa;
      }

      return null;
    },
    routes: [
      GoRoute(
        path: Rutas.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: Rutas.registro,
        builder: (context, state) => const RegistroPage(),
      ),

      ShellRoute(
        builder: (context, state, child) => MainShell(child: child),
        routes: [
          GoRoute(
            path: Rutas.mapa,
            builder: (context, state) => const MapaPage(),
          ),
          GoRoute(
            path: Rutas.feed,
            builder: (context, state) => const FeedPage(),
          ),
          GoRoute(
            path: Rutas.camara,
            builder: (context, state) => const CamaraPage(),
          ),
          GoRoute(
            path: Rutas.perfil,
            builder: (context, state) => const PerfilPage(),
          ),
        ],
      ),

      GoRoute(
        path: '${Rutas.usuario}/:uid',
        builder: (context, state) {
          final userId = state.pathParameters['uid'] ?? '';
          return PerfilPublicoPage(userId: userId);
        },
      ),

      GoRoute(
        path: Rutas.admin,
        builder: (context, state) => const AdminDashboardPage(),
      ),
      GoRoute(
        path: Rutas.adminMapa,
        builder: (context, state) => const AdminMapaPage(),
      ),
    ],
    errorBuilder: (context, state) {
      return Scaffold(
        body: Center(
          child: TextButton(
            onPressed: () => context.go(Rutas.mapa),
            child: const Text('Volver al inicio'),
          ),
        ),
      );
    },
  );
});
