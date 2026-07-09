import 'package:flutter/material.dart';
import '../styles/estilo.dart';
import '../services/servicio_nube.dart';

class PantallaVinculados extends StatelessWidget {
  const PantallaVinculados({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstiloSenior.fondoGris,
      appBar: AppBar(title: const Text('Vinculados')),
      body: StreamBuilder<List<Map<String, dynamic>>>(
        stream: ServicioNube.streamVinculadoPor(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: EstiloSenior.primario),
            );
          }
          if (snapshot.hasError) {
            return _construirMensaje(
              icono: Icons.wifi_off_rounded,
              titulo: 'Sin conexión a la nube',
              subtitulo:
                  'Revisa tu conexión a internet para ver a tus personas vinculadas.',
            );
          }
          final personas = snapshot.data ?? [];
          if (personas.isEmpty) {
            return _construirMensaje(
              icono: Icons.diversity_3_rounded,
              titulo: 'Nadie te ha agregado todavía',
              subtitulo:
                  'Cuando un familiar te agregue con tu código de 8 dígitos en su sección "Contacto Médico", aparecerá aquí y podrás ver su seguimiento de tomas.',
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(20),
            itemCount: personas.length,
            itemBuilder: (context, index) {
              final persona = personas[index];
              return _TarjetaPersonaVinculada(
                nombre: persona['nombre'] as String? ?? 'Sin nombre',
                token: persona['token'] as String? ?? '',
              );
            },
          );
        },
      ),
    );
  }

  Widget _construirMensaje({
    required IconData icono,
    required String titulo,
    required String subtitulo,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icono, size: 72, color: Colors.grey.shade300),
            const SizedBox(height: 20),
            Text(titulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: EstiloSenior.textoOscuro)),
            const SizedBox(height: 10),
            Text(subtitulo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                    fontSize: 14, color: EstiloSenior.textoSecundario, height: 1.4)),
          ],
        ),
      ),
    );
  }
}

class _TarjetaPersonaVinculada extends StatelessWidget {
  final String nombre;
  final String token;

  const _TarjetaPersonaVinculada({required this.nombre, required this.token});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: EstiloSenior.decoracionTarjeta(radio: 18),
      child: ExpansionTile(
        shape: const RoundedRectangleBorder(side: BorderSide.none),
        collapsedShape: const RoundedRectangleBorder(side: BorderSide.none),
        leading: CircleAvatar(
          backgroundColor: EstiloSenior.primario,
          child: Text(
            nombre.isNotEmpty ? nombre[0].toUpperCase() : '?',
            style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
        ),
        title: Text(nombre,
            style: const TextStyle(fontWeight: FontWeight.bold, color: EstiloSenior.textoOscuro)),
        subtitle: const Text('Toca para ver su registro de tomas',
            style: TextStyle(fontSize: 12, color: EstiloSenior.textoSecundario)),
        children: [
          StreamBuilder<List<Map<String, dynamic>>>(
            stream: ServicioNube.streamTomasDe(token),
            builder: (context, snapshot) {
              if (!snapshot.hasData) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: CircularProgressIndicator(color: EstiloSenior.primario),
                );
              }
              final tomas = snapshot.data!;
              final hoy = DateTime.now();
              final tomasHoy = tomas.where((t) {
                final fecha = (t['horaProgramada'] as dynamic).toDate() as DateTime;
                return fecha.year == hoy.year &&
                    fecha.month == hoy.month &&
                    fecha.day == hoy.day;
              }).toList();

              if (tomasHoy.isEmpty) {
                return const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text('Sin tomas programadas hoy para esta persona.',
                      style: TextStyle(color: EstiloSenior.textoSecundario)),
                );
              }

              return Column(
                children: tomasHoy.map((t) {
                  final fecha = (t['horaProgramada'] as dynamic).toDate() as DateTime;
                  final tomada = t['tomada'] as bool? ?? false;
                  return ListTile(
                    dense: true,
                    leading: Icon(
                      tomada ? Icons.check_circle_rounded : Icons.schedule_rounded,
                      color: tomada ? EstiloSenior.exito : EstiloSenior.advertencia,
                    ),
                    title: Text(t['nombreMedicamento'] as String? ?? ''),
                    subtitle: Text('Dosis: ${t['dosis']}'),
                    trailing: Text(
                      '${fecha.hour.toString().padLeft(2, '0')}:${fecha.minute.toString().padLeft(2, '0')}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  );
                }).toList(),
              );
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }
}