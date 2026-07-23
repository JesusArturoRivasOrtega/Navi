import 'package:flutter/material.dart';

abstract class AppColors {
  // Primary
  static const Color primary = Color(0xFF1565C0);
  static const Color primaryDark = Color(0xFF0D47A1);
  static const Color primaryLight = Color(0xFFE3F2FD);
  static const Color primaryContainer = Color(0xFFBBDEFB);

  // Admin sidebar
  static const Color adminDark = Color(0xFF0F1629);
  static const Color adminDarkLight = Color(0xFF1A2540);

  // Backgrounds
  static const Color background = Color(0xFFFFFFFF);
  static const Color surfaceGrey = Color(0xFFF8F9FA);
  static const Color cardBackground = Color(0xFFFFFFFF);

  // Text
  static const Color textPrimary = Color(0xFF1A1A2E);
  static const Color textSecondary = Color(0xFF6B7280);
  static const Color textTertiary = Color(0xFF9CA3AF);
  static const Color textWhite = Color(0xFFFFFFFF);

  // Borders
  static const Color border = Color(0xFFE5E7EB);
  static const Color borderLight = Color(0xFFF3F4F6);

  // Categories
  static const Color catIglesias = Color(0xFF6B5CE7);
  static const Color catMuseos = Color(0xFF3B82F6);
  static const Color catParques = Color(0xFF2E7D32);
  static const Color catRestaurantes = Color(0xFFF97316);
  static const Color catPlayas = Color(0xFF06B6D4);
  static const Color catArqueologia = Color(0xFFD97706);

  // Status
  static const Color success = Color(0xFF10B981);
  static const Color warning = Color(0xFFF59E0B);
  static const Color error = Color(0xFFEF4444);
  static const Color info = Color(0xFF3B82F6);

  // Overlays
  static const Color overlayDark = Color(0x80000000);
  static const Color overlayLight = Color(0x1A000000);

  // Chart colors
  static const Color chartGreen = Color(0xFF1565C0);
  static const Color chartPurple = Color(0xFF8B5CF6);
  static const Color chartBlue = Color(0xFF3B82F6);

  // Map marker colors
  static const Color markerIglesia = Color(0xFF6B5CE7);
  static const Color markerMuseo = Color(0xFF3B82F6);
  static const Color markerParque = Color(0xFF2E7D32);
  static const Color markerRestaurante = Color(0xFFF97316);
  static const Color markerPlaya = Color(0xFF06B6D4);
  static const Color markerArqueologia = Color(0xFFD97706);

  static Color categoryColor(String category) {
    switch (category.toLowerCase()) {
      case 'iglesias':
        return catIglesias;
      case 'museos':
        return catMuseos;
      case 'parques':
        return catParques;
      case 'restaurantes':
        return catRestaurantes;
      case 'playas':
        return catPlayas;
      case 'arqueología':
      case 'arqueologia':
        return catArqueologia;
      default:
        return primary;  // Now blue
    }
  }
}
