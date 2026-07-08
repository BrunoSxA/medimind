import 'package:flutter/material.dart';
import 'styles/estilo.dart';              
import 'pages/pagina_inicio.dart';      
import 'dart:math' as math;
import 'package:intl/date_symbol_data_local.dart';

// 1. Agregamos Future<void> y la palabra async aquí 
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  // Ahora el await funcionará perfectamente sin errores
  await initializeDateFormatting('es_ES', null);
  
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