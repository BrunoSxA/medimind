import 'package:flutter/material.dart';

/// Paleta de marca MediMind: blanco + azul, look limpio y formal.
/// Se mantiene el nombre EstiloSenior para no romper los imports
/// que ya existen en el resto del proyecto.
class EstiloSenior {
  // --- Colores principales de marca ---
  static const Color primario = Color(0xFF0B5C8C); // Azul MediMind
  static const Color primarioOscuro = Color(0xFF073A5B);
  static const Color primarioClaro = Color(0xFF4A90C4);
  static const Color acento = Color(0xFF00B4D8); // Celeste de detalle

  // --- Fondos ---
  static const Color fondoGris = Color(0xFFF5F8FA); // Fondo general
  static const Color tarjetaBlanca = Colors.white;
  static const Color bordeSuave = Color(0xFFE3E9ED);

  // --- Texto ---
  static const Color textoOscuro = Color(0xFF1C2B36);
  static const Color textoSecundario = Color(0xFF64748B);

  // --- Estados ---
  static const Color exito = Color(0xFF2E7D5C);
  static const Color error = Color(0xFFC0392B);
  static const Color advertencia = Color(0xFFD98324);

  // Compatibilidad con nombres usados antes en el código heredado
  static const Color primarioTeal = primario;
  static const Color secundarioCeleste = acento;

  static BoxShadow sombraTarjeta = BoxShadow(
    color: Colors.black.withOpacity(0.05),
    blurRadius: 18,
    offset: const Offset(0, 6),
  );

  static BoxDecoration decoracionTarjeta({double radio = 20}) {
    return BoxDecoration(
      color: tarjetaBlanca,
      borderRadius: BorderRadius.circular(radio),
      boxShadow: [sombraTarjeta],
    );
  }

  static ThemeData obtenerTema() {
    return ThemeData(
      scaffoldBackgroundColor: fondoGris,
      useMaterial3: true,
      fontFamily: 'Roboto',
      colorScheme: ColorScheme.fromSeed(
        seedColor: primario,
        primary: primario,
        surface: tarjetaBlanca,
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        iconTheme: IconThemeData(color: textoOscuro),
        titleTextStyle: TextStyle(
          color: textoOscuro,
          fontWeight: FontWeight.bold,
          fontSize: 20,
        ),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: primario,
          foregroundColor: Colors.white,
          elevation: 0,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: bordeSuave),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: bordeSuave),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: primario, width: 1.5),
        ),
      ),
    );
  }
}