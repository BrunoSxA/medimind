import 'package:flutter/material.dart';
import '../styles/estilo.dart';

class PantallaEscanerQR extends StatefulWidget {
  const PantallaEscanerQR({super.key});

  @override
  State<PantallaEscanerQR> createState() => _PantallaEscanerQRState();
}

class _PantallaEscanerQRState extends State<PantallaEscanerQR> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  bool _flashActivo = false;

  @override
  void initState() {
    super.initState();
    // Controlador para la animación del láser de visión artificial
    _animationController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Variable corregida sin 'ñ'
    double tamanoEnfoque = MediaQuery.of(context).size.width * 0.7;

    return Scaffold(
      backgroundColor: Colors.black, // Fondo oscuro inmersivo para la cámara
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Escáner Inteligente IA',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 20,
          ),
        ),
      ),
      body: Stack(
        children: [
          // 1. FONDO / CAPA DE LA CÁMARA (Simulación de visor con opacidad baja)
          Positioned.fill(
            child: Container(
              color: Colors.grey.shade900,
              child: Opacity(
                opacity: 0.15,
                child: Icon(
                  Icons.document_scanner_rounded,
                  size: MediaQuery.of(context).size.width * 0.5,
                  color: Colors.white,
                ),
              ),
            ),
          ),

          // 2. MÁSCARA OSCURA CON CUADRANTE DE ENFOQUE CENTRAL
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Contenedor del visor con esquinas iluminadas (Visión Computacional)
                Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: tamanoEnfoque,
                      height: tamanoEnfoque,
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.white24, width: 2),
                        borderRadius: BorderRadius.circular(24),
                      ),
                    ),
                    // Esquinas brillantes estilo escáner médico premium
                    Positioned(
                      child: SizedBox(
                        width: tamanoEnfoque,
                        height: tamanoEnfoque,
                        child: CustomPaint(
                          painter: PintorEsquinasEscaneo(color: const Color(0xFF00D2C4)),
                        ),
                      ),
                    ),
                    // LÁSER ANIMADO: Sube y baja simulando el análisis por Redes Neuronales
                    AnimatedBuilder(
                      animation: _animationController,
                      builder: (context, child) {
                        return Positioned(
                          top: (tamanoEnfoque - 4) * _animationController.value,
                          left: 12,
                          right: 12,
                          child: Container(
                            height: 3,
                            decoration: BoxDecoration(
                              color: const Color(0xFF00D2C4),
                              boxShadow: [
                                BoxShadow(
                                  color: const Color(0xFF00D2C4).withOpacity(0.8),
                                  blurRadius: 8,
                                  spreadRadius: 2,
                                )
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 35),

                // 3. TEXTO INFORMATIVO COMPRENSIBLE (Optimizado Modo Senior)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40.0),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Column(
                      children: [
                        Text(
                          'RECONOCIMIENTO DE MEDICAMENTOS',
                          style: TextStyle(
                            color: Color(0xFF00D2C4),
                            fontWeight: FontWeight.w900,
                            fontSize: 12,
                            letterSpacing: 1,
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          'Apunta la cámara al código QR o al frente del empaque de tu medicina.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // 4. PANEL DE CONTROL INFERIOR (Botones Grandes Antifrustración)
          Positioned(
            bottom: 40,
            left: 24,
            right: 24,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                // Botón de Linterna / Flash
                _construirBotonControl(
                  icono: _flashActivo ? Icons.flash_on_rounded : Icons.flash_off_rounded,
                  etiqueta: 'LINTERNA',
                  colorFondo: _flashActivo ? const Color(0xFFFD7E14) : Colors.white.withOpacity(0.1),
                  colorIcono: Colors.white,
                  alPresionar: () {
                    setState(() {
                      _flashActivo = !_flashActivo;
                    });
                  },
                ),
                // Botón para simular detección exitosa (Útil para pruebas de pitch/evaluación)
                _construirBotonControl(
                  icono: Icons.analytics_rounded,
                  etiqueta: 'FORZAR IA',
                  colorFondo: const Color(0xFF006699),
                  colorIcono: Colors.white,
                  alPresionar: () {
                    _simularDeteccionExitosa(context);
                  },
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _construirBotonControl({
    required IconData icono,
    required String etiqueta,
    required Color colorFondo,
    required Color colorIcono,
    required VoidCallback alPresionar,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 65,
          height: 65,
          child: ElevatedButton(
            onPressed: alPresionar,
            style: ElevatedButton.styleFrom(
              backgroundColor: colorFondo,
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
              elevation: 0,
            ),
            child: Icon(icono, color: colorIcono, size: 28),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          etiqueta,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 12,
            fontWeight: FontWeight.bold,
            letterSpacing: 0.5,
          ),
        )
      ],
    );
  }

  // Simulación de respuesta predictiva de MediMind al reconocer un empaque
  void _simularDeteccionExitosa(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
          title: const Row(
            children: [
              Icon(Icons.check_circle_rounded, color: Color(0xFF28A745), size: 28),
              SizedBox(width: 10),
              Text('Medicamento Detectado', style: TextStyle(fontWeight: FontWeight.bold, color: EstiloSenior.textoOscuro)),
            ],
          ),
          content: const Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Nombre: Aspirina Protectora', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              SizedBox(height: 4),
              Text('Dosis sugerida: 1 tableta diaria', style: TextStyle(fontSize: 14, color: Colors.black54)),
              SizedBox(height: 12),
              Text('¿Deseas registrar este medicamento en tus horarios?', style: TextStyle(fontSize: 14)),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('CANCELAR', style: TextStyle(color: Colors.grey, fontWeight: FontWeight.bold)),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context); // Cierra el diálogo
                Navigator.pop(context); // Regresa al inicio
                print('Redirigiendo a registro con datos prellenados de la IA');
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF006699),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
              child: const Text('CONFIGURAR TOMA', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
            ),
          ],
        );
      },
    );
  }
}

// Clase de soporte gráfico para pintar las esquinas tecnológicas del visor de escaneo
class PintorEsquinasEscaneo extends CustomPainter {
  final Color color;
  PintorEsquinasEscaneo({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    double longitudEsquina = 25;

    // Esquina Superior Izquierda
    canvas.drawLine(const Offset(0, 0), Offset(0, longitudEsquina), paint);
    canvas.drawLine(const Offset(0, 0), Offset(longitudEsquina, 0), paint);

    // Esquina Superior Derecha
    canvas.drawLine(Offset(size.width, 0), Offset(size.width - longitudEsquina, 0), paint);
    canvas.drawLine(Offset(size.width, 0), Offset(size.width, longitudEsquina), paint);

    // Esquina Inferior Izquierda
    canvas.drawLine(Offset(0, size.height), Offset(0, size.height - longitudEsquina), paint);
    canvas.drawLine(Offset(0, size.height), Offset(longitudEsquina, size.height), paint);

    // Esquina Inferior Derecha
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width - longitudEsquina, size.height), paint);
    canvas.drawLine(Offset(size.width, size.height), Offset(size.width, size.height - longitudEsquina), paint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}