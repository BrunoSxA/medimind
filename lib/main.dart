import 'package:flutter/material.dart';
import 'styles/estilo.dart';              
import 'pages/pagina_inicio.dart';      

void main() {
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