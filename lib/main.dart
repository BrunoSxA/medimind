import 'package:flutter/material.dart';
import 'styles/estilo.dart';              
import 'pages/pagina_inicio.dart';      
import 'dart:math' as math; // <-- Agrega esto arriba con los otros imports

void main() {

  WidgetsFlutterBinding.ensureInitialized();
  
  runApp(const MediMindApp());
}

class MediMindApp extends StatelessWidget {
  const MediMindApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediMind',
      debugShowCheckedModeBanner: false,
      theme: EstiloSenior.obtenerTema(),
      home: const PantallaInicio(),
    );
  } 
}