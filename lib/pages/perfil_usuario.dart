import 'package:flutter/material.dart';
import '../styles/estilo.dart';
import '../services/servicio_nube.dart';
import '../services/servicio_contactos.dart';

/// Pantalla simple donde la persona registra su nombre. Este nombre es el
/// que van a ver las personas que la agreguen como su contacto de apoyo
/// (en su pantalla de "Vinculados"), y también se usa en el saludo de
/// la pantalla de inicio.
class PantallaPerfil extends StatefulWidget {
  const PantallaPerfil({super.key});

  @override
  State<PantallaPerfil> createState() => _PantallaPerfilState();
}

class _PantallaPerfilState extends State<PantallaPerfil> {
  late final TextEditingController _nombreController;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final nombreActual = ServicioNube.miNombre;
    _nombreController = TextEditingController(
      text: nombreActual == 'Usuario MediMind' ? '' : nombreActual,
    );
  }

  @override
  void dispose() {
    _nombreController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    final nombre = _nombreController.text.trim();
    if (nombre.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Ingresa tu nombre')),
      );
      return;
    }
    setState(() => _guardando = true);
    await ServicioNube.establecerMiNombre(nombre);
    // Actualiza el nombre también en las personas que ya te tienen agregado,
    // para que no se quede desactualizado si lo cambias después.
    await ServicioContactos.resincronizarNombreEnVinculos();

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstiloSenior.fondoGris,
      appBar: AppBar(title: const Text('Mi Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '¿Cómo te llamas?',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: EstiloSenior.textoOscuro,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Este nombre lo verán las personas que te agreguen como su '
              'contacto de apoyo, para que sepan de quién es cada aviso.',
              style: TextStyle(color: EstiloSenior.textoSecundario, fontSize: 13, height: 1.4),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _nombreController,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nombre completo',
                prefixIcon: Icon(Icons.badge_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: EstiloSenior.decoracionTarjeta(radio: 14),
              child: Row(
                children: [
                  const Icon(Icons.vpn_key_rounded, color: EstiloSenior.primario),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Tu código: ${ServicioNube.miToken ?? "generando..."}',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 26),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: _guardando ? null : _guardar,
                child: _guardando
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                        ),
                      )
                    : const Text('GUARDAR', style: TextStyle(fontWeight: FontWeight.bold)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}