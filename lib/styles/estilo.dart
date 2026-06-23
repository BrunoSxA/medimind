import 'package:flutter/material.dart';

class EstiloSenior {
  // Colores de marca MediMind (Teal premium)
  static const Color primarioTeal = Color(0xFF008080); 
  static const Color secundarioCeleste = Color(0xFF48C9B0); 
  static const Color fondoGris = Color(0xFFF4F7F6); // Gris anti-fatiga visual
  static const Color textoOscuro = Color(0xFF1A252C);
  static const Color tarjetaBlanca = Colors.white;

  static ThemeData obtenerTema() {
    return ThemeData(
      scaffoldBackgroundColor: fondoGris,
      useMaterial3: true,
      fontFamily: 'Roboto',
    );
  }
}