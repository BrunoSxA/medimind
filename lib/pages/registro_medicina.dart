  import 'package:flutter/material.dart';
  import '../styles/estilo.dart';

  class RegistroMedicina extends StatefulWidget {
    const RegistroMedicina({super.key});

    @override
    State<RegistroMedicina> createState() => _RegistroMedicinaState();
  }

  class _RegistroMedicinaState extends State<RegistroMedicina> {
    String? _presentacionSeleccionada = 'Pastilla';
    int _duracionSeleccionada = 14;
    String _frecuenciaSeleccionada = '1 vez al día';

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

                // BOTÓN VOLVER ATRÁS Y TÍTULO CENTRAL (Idéntico a image_290c9d.jpg)
                Row(
                  children: [
                    IconButton(
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: EstiloSenior.textoOscuro,
                      ),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Expanded(
                      child: Text(
                        'NUEVO TRATAMIENTO',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          color: EstiloSenior.textoOscuro,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                    const SizedBox(
                      width: 48,
                    ), // Balance visual para el botón de regresar
                  ],
                ),
                const SizedBox(height: 20),

                // BLOCK 1: AÑADIR NUEVO MEDICAMENTO
                _construirBloqueContenedor(
                  titulo: 'Añadir Nuevo Medicamento',
                  mostrarIconoConfig: true,
                  hijos: [
                    _construirCampoTexto(
                      icono: Icons.medication_rounded,
                      colorIcono: Colors.purple,
                      pista: 'Nombre del Medicamento',
                    ),
                    const SizedBox(height: 12),
                    _construirDesplegablePresentacion(),
                    const SizedBox(height: 12),
                    // Opción 1: Icono de píldora/cápsula oficial (Recomendado)
                    _construirCampoTexto(
                      icono: Icons.medication_rounded,
                      colorIcono: Colors.blueGrey,
                      pista: 'Dosis (ej. 1 tableta)',
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // BLOCK 2: CONFIGURACIÓN DE FRECUENCIA Y DURACIÓN
                _construirBloqueContenedor(
                  titulo: 'Configuración de Frecuencia y Duración',
                  hijos: [
                    // Selectores de frecuencia en fila horizontal
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _construirChipFrecuencia('ej. cada 8 horas'),
                          const SizedBox(width: 8),
                          _construirChipFrecuencia('1 vez al día'),
                          const SizedBox(width: 8),
                          _construirChipFrecuencia('2 veces al día'),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Selector de Duración en Días
                    Row(
                      children: [
                        const Icon(
                          Icons.calendar_month_rounded,
                          size: 36,
                          color: EstiloSenior.textoOscuro,
                        ),
                        const SizedBox(width: 8),
                        const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Duración',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                            Text(
                              '(Días)',
                              style: TextStyle(color: Colors.grey, fontSize: 12),
                            ),
                          ],
                        ),
                        const Spacer(),
                        Row(
                          children: [
                            7,
                            14,
                            30,
                          ].map((dias) => _construirBotonDia(dias)).toList(),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                // BLOCK 3: AVISO DE REABASTECIMIENTO (Alerta visual baja de la imagen)
                _construirBloqueReabastecimiento(),
                const SizedBox(height: 20),

                // BOTÓN PRINCIPAL PARA GUARDAR
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Tratamiento guardado localmente'),
                        ),
                      );
                      Navigator.pop(context);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: EstiloSenior.primarioTeal,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      'GUARDAR TRATAMIENTO',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 25),
              ],
            ),
          ),
        ),
      );
    }

    // WIDGET CONSTRUIDOR DE CADA BLOQUE ENMARCADO
    Widget _construirBloqueContenedor({
      required String titulo,
      required List<Widget> hijos,
      bool mostrarIconoConfig = false,
    }) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(
            0xFFE3E8EC,
          ), // Color grisáceo de fondo de los bloques
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  titulo,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF334155),
                  ),
                ),
                if (mostrarIconoConfig)
                  const Icon(
                    Icons.settings_rounded,
                    size: 18,
                    color: Colors.grey,
                  ),
              ],
            ),
            const Divider(color: Colors.black12, height: 20),
            ...hijos,
          ],
        ),
      );
    }

    // ELEMENTO DE ENTRADA DE TEXTO ESTILIZADO
    Widget _construirCampoTexto({
      required IconData icono,
      required Color colorIcono,
      Skinner,
      required String pista,
    }) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black26),
        ),
        child: Row(
          children: [
            Icon(icono, color: colorIcono, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                decoration: InputDecoration(
                  border: InputBorder.none,
                  hintText: pista,
                  hintStyle: const TextStyle(color: Colors.grey, fontSize: 15),
                ),
              ),
            ),
          ],
        ),
      );
    }

    // DESPLEGABLE DROPDOWN PARA PRESENTACIÓN (Pastilla, Jarabe, Inyección)
    Widget _construirDesplegablePresentacion() {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.black26),
        ),
        child: Row(
          children: [
            const Icon(Icons.colorize_rounded, color: Colors.green, size: 28),
            const SizedBox(width: 12),
            Expanded(
              child: DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _presentacionSeleccionada,
                  isExpanded: true,
                  items: <String>['Pastilla', 'Jarabe', 'Inyección'].map((
                    String valor,
                  ) {
                    return DropdownMenuItem<String>(
                      value: valor,
                      child: Text(valor, style: const TextStyle(fontSize: 15)),
                    );
                  }).toList(),
                  onChanged: (nuevoValor) {
                    setState(() {
                      _presentacionSeleccionada = nuevoValor;
                    });
                  },
                ),
              ),
            ),
          ],
        ),
      );
    }

    // CHIPS HORIZONTALES PARA FRECUENCIA
    Widget _construirChipFrecuencia(String texto) {
      bool esSeleccionado = _frecuenciaSeleccionada == texto;
      return GestureDetector(
        onTap: () {
          setState(() {
            _frecuenciaSeleccionada = texto;
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: esSeleccionado ? const Color(0xFF94A3B8) : Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: Colors.black12),
          ),
          child: Text(
            texto,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: esSeleccionado ? Colors.white : Colors.black87,
            ),
          ),
        ),
      );
    }

    // BOTONES DE DÍA CIRCULARES OSCUROS
    Widget _construirBotonDia(int dias) {
      bool esSeleccionado = _duracionSeleccionada == dias;
      return GestureDetector(
        onTap: () {
          setState(() {
            _duracionSeleccionada = dias;
          });
        },
        child: Container(
          margin: const EdgeInsets.only(left: 6),
          width: 38,
          height: 38,
          decoration: BoxDecoration(
            color: esSeleccionado
                ? const Color(0xFF0F172A)
                : Colors.white, // Círculo negro si está seleccionado
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black26),
          ),
          child: Center(
            child: Text(
              '$dias',
              style: TextStyle(
                color: esSeleccionado ? Colors.white : Colors.black87,
                fontWeight: FontWeight.bold,
                fontSize: 14,
              ),
            ),
          ),
        ),
      );
    }

    // BLOQUE DE ALERTA DE REABASTECIMIENTO
    Widget _construirBloqueReabastecimiento() {
      return Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: const Color(
            0xFFFDF2E9,
          ), // Tono crema de la imagen image_290c9d.jpg
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFFAE5D3)),
        ),
        child: Column(
          children: [
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Aviso de Reabastecimiento',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                    color: Color(0xFF7E5109),
                  ),
                ),
                Text(
                  '25 de 30 pastillas',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: const LinearProgressIndicator(
                value: 0.83, // Representa 25/30
                minHeight: 6,
                backgroundColor: Colors.black12,
                valueColor: AlwaysStoppedAnimation<Color>(Colors.green),
              ),
            ),
            const SizedBox(height: 8),
            const Row(
              children: [
                Icon(Icons.warning_amber_rounded, color: Colors.red, size: 16),
                SizedBox(width: 4),
                Expanded(
                  child: Text(
                    'Menos de 3 días de tratamiento restantes. Reabastecer.',
                    style: TextStyle(
                      color: Colors.red,
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    }
  }
