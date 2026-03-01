import 'package:flutter/material.dart';

/// Centraliza todos los estilos de la app.
/// Cambiar colores aquí afecta toda la aplicación.
class AppTheme {
  // Constructor privado — solo se usa como clase estática
  AppTheme._();

  static const Color primaryColor = Color(0xFF6C63FF);
  static const Color accentColor = Color(0xFF00D4AA);
  static const Color errorColor = Color(0xFFFF6B6B);

  static ThemeData get lightTheme {
    return ThemeData(
      useMaterial3: true,
      colorScheme: ColorScheme.fromSeed(seedColor: primaryColor),
      appBarTheme: const AppBarTheme(
        centerTitle: true,
        elevation: 0,
      ),
      cardTheme: CardThemeData(
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
        ),
        filled: true,
      ),
    );
  }
}
