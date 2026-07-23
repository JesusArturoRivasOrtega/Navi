import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import 'app_router.dart';

class MainShell extends StatelessWidget {
  final Widget child;

  const MainShell({
    super.key,
    required this.child,
  });

  static const List<String> _pestanas = [
    Rutas.mapa,
    Rutas.feed,
    Rutas.camara,
    Rutas.perfil,
  ];

  int _indiceActual(BuildContext context) {
    final ubicacion = GoRouterState.of(context).matchedLocation;
    final i = _pestanas.indexOf(ubicacion);
    return i >= 0 ? i : 0;
  }

  @override
  Widget build(BuildContext context) {
    final indice = _indiceActual(context);

    return Scaffold(
      body: child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: AppColors.background,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: indice,
          onTap: (index) {
            if (index != indice) {
              context.go(_pestanas[index]);
            }
          },
          elevation: 0,
          backgroundColor: AppColors.background,
          selectedItemColor: AppColors.primary,
          unselectedItemColor: AppColors.textTertiary,
          selectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
          unselectedLabelStyle: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w400,
          ),
          type: BottomNavigationBarType.fixed,
          items: [
            BottomNavigationBarItem(
              icon: Icon(
                indice == 0 ? Icons.map_rounded : Icons.map_outlined,
              ),
              label: AppStrings.mapa,
            ),
            BottomNavigationBarItem(
              icon: Icon(
                indice == 1
                    ? Icons.grid_view_rounded
                    : Icons.grid_view_outlined,
              ),
              label: AppStrings.feed,
            ),
            BottomNavigationBarItem(
              icon: Icon(
                indice == 2
                    ? Icons.camera_alt_rounded
                    : Icons.camera_alt_outlined,
              ),
              label: AppStrings.camara,
            ),
            BottomNavigationBarItem(
              icon: Icon(
                indice == 3
                    ? Icons.person_rounded
                    : Icons.person_outline_rounded,
              ),
              label: AppStrings.perfil,
            ),
          ],
        ),
      ),
    );
  }
}