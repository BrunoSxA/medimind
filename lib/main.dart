import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'styles/estilo.dart';
import 'services/base_datos_medicamentos.dart';
import 'services/servicio_contactos.dart';
import 'services/servicio_nube.dart';
import 'services/servicio_notificaciones.dart';
import 'pages/pagina_inicio.dart';

Future<void> main() async {
  // Necesario para poder usar 'await' antes de runApp().
  WidgetsFlutterBinding.ensureInitialized();

  // 1. Conecta con tu proyecto de Firebase (generado con `flutterfire configure`).
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // 2. Abre Hive y registra todos los adapters (medicamentos, tomas, contactos).
  await BaseDatosMedicamentos.inicializar();
  await ServicioContactos.inicializar();

  // 3. Genera (o recupera) mi código de 8 dígitos y lo registra en la nube.
  await ServicioNube.inicializar();

  // 4. Prepara las notificaciones locales y pide permiso al usuario.
  await ServicioNotificaciones.inicializar();

  // 5. Red de seguridad: vuelve a programar cualquier recordatorio futuro
  //    que el sistema operativo haya podido perder (p. ej. tras reiniciar
  //    el teléfono en fabricantes muy agresivos con el ahorro de batería).
  await ServicioNotificaciones.reprogramarTodasLasPendientes(
    BaseDatosMedicamentos.cajaTomas.values.toList(),
  );

  runApp(const MiApp());
}

class MiApp extends StatelessWidget {
  const MiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'MediMind',
      debugShowCheckedModeBanner: false,
      theme: EstiloSenior.obtenerTema(),
      home: const PaginaInicio(),
    );
  }
}