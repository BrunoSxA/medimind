import 'package:flutter/material.dart';
import '../styles/estilo.dart';
import 'registro_medicina.dart';
import 'lista_horarios.dart';
import 'contacto.dart';
import 'escanear_qr.dart';

class PantallaInicio extends StatelessWidget {
  const PantallaInicio({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: EstiloSenior.fondoGris,
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 60),

              // 1. SALUDO PERSONALIZADO (Idéntico a image_288c7d.jpg)
              const Text(
                'HOLA, ALEX!',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                  color: Color(0xFF006699), // Azul premium de la referencia
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 20),

              // 2. ANILLO DE PROGRESO DIARIO CENTRADO
              _construirAnilloProgreso(),
              const SizedBox(height: 25),

              // 3. SECCIÓN: PRÓXIMA TOMA (Alerta Inmediata)
              _construirAlertaProximaToma(),
              const SizedBox(height: 25),

              // TÍTULO ACCIONES RÁPIDAS
              const Text(
                'Acciones Rápidas',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: EstiloSenior.textoOscuro,
                ),
              ),
              const SizedBox(height: 12),

              // 4. GRID DE ACCIONES RÁPIDAS (2x2)
              GridView.count(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio:
                    1.4, // Ajustado para que se vean horizontales como en la imagen
                children: [
                  _construirBotonAccion(
                    icono: Icons.add_business_rounded,
                    color: const Color(0xFF007BFF), // Azul
                    titulo: 'Registrar\nMedicina',
                    alPresionar: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const RegistroMedicina(),
                        ),
                      );
                    },
                  ),
                  _construirBotonAccion(
                    icono: Icons.qr_code_scanner_rounded,
                    color: const Color(0xFF28A745), // Verde
                    titulo: 'Escanear\nCódigo',
                    alPresionar: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const PantallaEscanerQR(),
                        ),
                      );
                    },
                  ),
                  _construirBotonAccion(
                    icono: Icons.calendar_month_rounded,
                    color: const Color(0xFF8A2BE2), // Morado
                    titulo: 'Mis\nHorarios',
                    alPresionar: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const ListaHorarios(),
                        ),
                      );
                    },
                  ),
                  _construirBotonAccion(
                    icono: Icons.phone_in_talk_rounded,
                    color: const Color(0xFFFD7E14), // Naranja
                    titulo: 'Contacto\nMédico',
                    alPresionar: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) =>
                              const PantallaContactoMedico(), // <-- Corregido aquí
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 30),
            ],
          ),
        ),
      ),
    );
  }

  // WIDGET DEL ANILLO DE PROGRESO
  Widget _construirAnilloProgreso() {
    return Center(
      child: Container(
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: EstiloSenior.tarjetaBlanca,
          borderRadius: BorderRadius.circular(30),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 15,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CircularProgressIndicator(
                    value: 0.80, // 80% como la imagen
                    strokeWidth: 12,
                    backgroundColor: Colors.grey.shade100,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      Color(0xFF00D2C4),
                    ), // Gradiente/Teal claro
                  ),
                ),
                const Column(
                  children: [
                    Text(
                      '80%',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: EstiloSenior.textoOscuro,
                      ),
                    ),
                    Text(
                      '¡EXCELENTE\nPROGRESO!',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF28A745),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              'HOY: 4 de 5 tomas realizadas',
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey.shade600,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.check_circle, color: Color(0xFF28A745), size: 20),
                SizedBox(width: 6),
                Icon(Icons.medication, color: Color(0xFF007BFF), size: 20),
                SizedBox(width: 6),
                Icon(Icons.blur_circular, color: Colors.grey, size: 20),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET DE LA ALERTA INMEDIATA (PRÓXIMA TOMA)
  Widget _construirAlertaProximaToma() {
    return Container(
      decoration: BoxDecoration(
        color: EstiloSenior.tarjetaBlanca,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          // Encabezado Azul de la Alerta
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: const BoxDecoration(
              color: Color(0xFF3B82F6),
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: const Text(
              'PRÓXIMA TOMA',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
          // Cuerpo de la Alerta
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: Colors.purple.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.medication_liquid,
                    color: Colors.purple,
                    size: 36,
                  ),
                ),
                const SizedBox(width: 14),
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'MEDICAMENTO A: 1 tableta',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                          color: EstiloSenior.textoOscuro,
                        ),
                      ),
                      SizedBox(height: 4),
                      Text(
                        'HORA: 10:00 AM',
                        style: TextStyle(
                          fontWeight: FontWeight.w900,
                          fontSize: 16,
                          color: Colors.black,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Botón Naranja de Confirmación
          Padding(
            padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
            child: SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                onPressed: () {},
                icon: const Icon(Icons.check_box_rounded, color: Colors.white),
                label: const Text(
                  'CONFIRMAR TOMA',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 15,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFF7931E), // Naranja exacto
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                  ),
                  elevation: 0,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET REUTILIZABLE PARA LOS BOTONES DEL GRID
  Widget _construirBotonAccion({
    required IconData icono,
    required Color color,
    required String titulo,
    required VoidCallback alPresionar,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: alPresionar,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.all(12.0),
            child: Row(
              children: [
                Icon(icono, color: Colors.white, size: 30),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    titulo,
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                      height: 1.2,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
