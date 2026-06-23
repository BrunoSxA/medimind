import 'package:flutter/material.dart';
import '../styles/estilo.dart';

class ListaHorarios extends StatelessWidget {
  const ListaHorarios({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(height: 60),

          // CABECERA DE LA AGENDA (Idéntica a image_2975b4.png)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(
                    Icons.arrow_back_ios_new_rounded,
                    color: EstiloSenior.textoOscuro,
                  ),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'MI AGENDA MÉDICA',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                    color: EstiloSenior.textoOscuro,
                    letterSpacing: 0.5,
                  ),
                ),
                IconButton(
                  icon: const Icon(
                    Icons.menu_rounded,
                    color: EstiloSenior.textoOscuro,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),

          // SUB-CABECERA CON EL DÍA ACTUAL
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 8),
            color: const Color(0xFFE2EBF0), // Azul claro de fondo para la fecha
            child: const Text(
              'MIÉRCOLES 25 OCT',
              textAlign: TextAlign.center, // 👈 ¡LO PONEMOS AQUÍ ADENTRO!
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 14,
                color: Color(0xFF334155),
                letterSpacing: 0.5,
              ),
            ),
          ),

          // LÍNEA DEL TIEMPO EN LISTA SCROLLABLE
          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              physics: const BouncingScrollPhysics(),
              children: [
                // SECCIÓN 1: MAÑANA
                _construirEncabezadoSeccion(
                  titulo: 'Morning',
                  rangoHora: '07:00 - 11:59',
                  colorPunto: Colors.lightBlue,
                ),
                _construirFilaTimeline(
                  hora: '08:00',
                  colorLinea: Colors.lightBlue,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(0xFFE6F4EA),
                    contenido: _construirContenidoMedicamento(
                      titulo: 'TOMAR MEDICAMENTO: ✔',
                      nombre: 'Vitamina D 2000 UI',
                      detalles: 'Dosage: 220 ml\nVitamina D, 2000 UI',
                      icono: Icons.medication_rounded,
                      colorIcono: Colors.grey,
                    ),
                  ),
                ),
                _construirFilaTimeline(
                  hora: '09:30',
                  colorLinea: Colors.lightBlue,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(0xFFE6F9F5),
                    contenido: _construirContenidoMedicamentoCorta(
                      titulo: 'TOMAR MEDICAMENTO:',
                      nombre: 'Metformina 850mg',
                      icono: Icons.colorize_rounded,
                      colorIcono: Colors.green,
                    ),
                  ),
                ),
                _construirFilaTimeline(
                  hora: '11:00',
                  colorLinea: Colors.lightBlue,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(0xFFEDF7ED),
                    contenido: _construirContenidoCita(
                      titulo: 'CITA MÉDICA:',
                      doctor: 'Dr. Gómez - Cardiología',
                      lugar: 'Dr. Gómez - 11:30',
                    ),
                  ),
                ),

                // SECCIÓN 2: TARDE
                _construirEncabezadoSeccion(
                  titulo: 'Tarde',
                  rangoHora: '12:00 - 17:59',
                  colorPunto: Colors.teal,
                ),
                _construirFilaTimeline(
                  hora: '14:00',
                  colorLinea: Colors.teal,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(0xFFE6F9F5),
                    contenido: Row(
                      children: [
                        const Icon(
                          Icons.colorize_rounded,
                          color: Colors.green,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        const Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'TOMAR MEDICAMENTO:',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.black54,
                                ),
                              ),
                              Text(
                                'Ibuprofeno 400mg',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const Icon(
                          Icons.check_rounded,
                          color: Colors.green,
                          size: 24,
                        ),
                      ],
                    ),
                  ),
                ),
                _construirFilaTimeline(
                  hora: '16:30',
                  colorLinea: Colors.teal,
                  esUltimoDeSeccion: true,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(0xFFF1F5F9),
                    contenido: const Row(
                      // Este 'const' es el que se quejaba
                      children: [
                        Icon(
                          Icons.accessibility_new_rounded,
                          color: Colors.grey,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Text(
                          'TERAPIA FÍSICA',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.bold,
                            color: Colors
                                .black87, // 👈 Cambiado a black87 (Es totalmente compatible con const)
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // SECCIÓN 3: NOCHE
                _construirEncabezadoSeccion(
                  titulo: 'Noche',
                  rangoHora: '18:00 - 23:59',
                  colorPunto: Colors.indigo,
                ),
                _construirFilaTimeline(
                  hora: '20:00',
                  colorLinea: Colors.indigo,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(
                      0xFFFCE8E6,
                    ), // Tono rojizo suave de la imagen
                    contenido: _construirContenidoMedicamentoOmitido(
                      titulo: 'TOMAR MEDICAMENTO:',
                      nombre: 'Metformina 850mg',
                      detalles: 'Medicamentohistorial: 4\nHistórica mañana',
                    ),
                  ),
                ),
                _construirFilaTimeline(
                  hora: '22:00',
                  colorLinea: Colors.indigo,
                  esFinAbsoluto: true,
                  tarjeta: _construirTarjetaItem(
                    colorFondo: const Color(0xFFF1F5F9),
                    contenido: const Row(
                      children: [
                        Icon(
                          Icons.monitor_heart_rounded,
                          color: Colors.grey,
                          size: 24,
                        ),
                        SizedBox(width: 8),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'RECORDATORIO:',
                              style: TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: Colors.black54,
                              ),
                            ),
                            Text(
                              'Control de Presión Arterial',
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // WIDGET PARA LAS SECCIONES (MORNING, TARDE, NOCHE)
  Widget _construirEncabezadoSeccion({
    required String titulo,
    required String rangoHora,
    required Color colorPunto,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const SizedBox(
            width: 45,
          ), // Alineación exacta con la línea del timeline
          Icon(Icons.circle, color: colorPunto, size: 10),
          const SizedBox(width: 10),
          Text(
            titulo,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Colors.black87,
            ),
          ),
          const Spacer(),
          Text(
            rangoHora,
            style: const TextStyle(
              fontSize: 12,
              color: Colors.grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // ESTRUCTURA BASE DE LA FILA QUE CONECTA LA HORA CON LA TARJETA
  Widget _construirFilaTimeline({
    required String hora,
    required Color colorLinea,
    required Widget tarjeta,
    bool esUltimoDeSeccion = false,
    bool esFinAbsoluto = false,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Hora fija a la izquierda
        SizedBox(
          width: 45,
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              hora,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 13,
                color: Color(0xFF475569),
              ),
            ),
          ),
        ),
        // Barra indicadora vertical conectora
        Container(
          width: 2,
          height: esFinAbsoluto ? 50 : (esUltimoDeSeccion ? 80 : 110),
          color: esUltimoDeSeccion
              ? Colors.transparent
              : colorLinea.withAlpha(120),
          margin: const EdgeInsets.symmetric(horizontal: 4),
        ),
        const SizedBox(width: 10),
        // Tarjeta de contenido
        Expanded(child: tarjeta),
      ],
    );
  }

  // CONTENEDOR BASE REDONDEADO DE CADA TARJETA
  Widget _construirTarjetaItem({
    required Color colorFondo,
    required Widget contenido,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: colorFondo,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.black.withOpacity(0.05)),
      ),
      child: contenido,
    );
  }

  // DISEÑOS DE CONTENIDOS ESPECÍFICOS DE LAS TARJETAS (MÉTODOS INTERNOS)
  Widget _construirContenidoMedicamento({
    required String titulo,
    required String nombre,
    required String detalles,
    required IconData icono,
    required Color colorIcono,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1E3A8A),
                ),
              ),
              Text(
                nombre,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detalles,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icono, color: colorIcono, size: 28),
        ),
      ],
    );
  }

  Widget _construirContenidoMedicamentoCorta({
    required String titulo,
    required String nombre,
    required IconData icono,
    required Color colorIcono,
  }) {
    return Row(
      children: [
        Icon(icono, color: colorIcono, size: 24),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            Text(
              nombre,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }

  Widget _construirContenidoCita({
    required String titulo,
    required String doctor,
    required String lugar,
  }) {
    return Row(
      children: [
        const Icon(Icons.person_pin_rounded, color: Colors.blueGrey, size: 26),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              titulo,
              style: const TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                color: Colors.black54,
              ),
            ),
            Text(
              doctor,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.bold),
            ),
            Text(
              lugar,
              style: const TextStyle(fontSize: 11, color: Colors.grey),
            ),
          ],
        ),
      ],
    );
  }

  Widget _construirContenidoMedicamentoOmitido({
    required String titulo,
    required String nombre,
    required String detalles,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Icon(Icons.close_rounded, color: Colors.red, size: 24),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: Colors.redAccent,
                ),
              ),
              Text(
                nombre,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                detalles,
                style: const TextStyle(
                  fontSize: 11,
                  color: Colors.black54,
                  height: 1.2,
                ),
              ),
            ],
          ),
        ),
        const Icon(
          Icons.history_toggle_off_rounded,
          color: Colors.blueGrey,
          size: 20,
        ),
      ],
    );
  }
}
