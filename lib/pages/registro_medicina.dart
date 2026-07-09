import 'package:flutter/material.dart';
import '../styles/estilo.dart';
import '../models/medicamento.dart';
import '../services/base_datos_medicamentos.dart';

class RegistroMedicina extends StatefulWidget {
  /// Si se pasa un [medicamentoAEditar], la pantalla entra en modo edición
  /// en lugar de creación.
  final Medicamento? medicamentoAEditar;

  const RegistroMedicina({super.key, this.medicamentoAEditar});

  @override
  State<RegistroMedicina> createState() => _RegistroMedicinaState();
}

class _RegistroMedicinaState extends State<RegistroMedicina> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _dosisController = TextEditingController();
  final TextEditingController _horasPersonalizadoController =
      TextEditingController();

  final List<String> _tiposMedicamento = const [
    'Pastilla',
    'Cápsula',
    'Jarabe',
    'Inyección',
    'Gotas',
    'Otro',
  ];

  bool get _esEdicion => widget.medicamentoAEditar != null;

  String _tipoSeleccionado = 'Pastilla';
  DateTime? _fechaPrimeraToma;
  TimeOfDay? _horaPrimeraToma;

  final List<int> _intervalosPredefinidos = const [6, 8, 12, 24];
  int? _intervaloSeleccionado = 24;
  bool _usarIntervaloPersonalizado = false;

  int _duracionSeleccionada = 14;
  bool _guardando = false;

  @override
  void initState() {
    super.initState();
    final medicamento = widget.medicamentoAEditar;
    if (medicamento != null) {
      _nombreController.text = medicamento.nombre;
      _dosisController.text = medicamento.dosis;
      _tipoSeleccionado = medicamento.tipo;
      _fechaPrimeraToma = medicamento.fechaInicio;
      _horaPrimeraToma = TimeOfDay.fromDateTime(medicamento.fechaInicio);
      _duracionSeleccionada = medicamento.duracionDias;
      if (_intervalosPredefinidos.contains(medicamento.intervaloHoras)) {
        _intervaloSeleccionado = medicamento.intervaloHoras;
      } else {
        _usarIntervaloPersonalizado = true;
        _horasPersonalizadoController.text =
            medicamento.intervaloHoras.toString();
      }
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _dosisController.dispose();
    _horasPersonalizadoController.dispose();
    super.dispose();
  }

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
              Row(
                children: [
                  IconButton(
                    icon: const Icon(
                      Icons.arrow_back_ios_new_rounded,
                      color: EstiloSenior.textoOscuro,
                    ),
                    onPressed: () => Navigator.pop(context),
                  ),
                  Expanded(
                    child: Text(
                      _esEdicion ? 'EDITAR TRATAMIENTO' : 'NUEVO TRATAMIENTO',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w900,
                        color: EstiloSenior.textoOscuro,
                        letterSpacing: 0.5,
                      ),
                    ),
                  ),
                  const SizedBox(width: 48),
                ],
              ),
              const SizedBox(height: 20),
              _construirBloqueContenedor(
                titulo: 'Datos del Medicamento',
                hijos: [
                  _construirCampoTexto(
                    icono: Icons.medication_rounded,
                    pista: 'Nombre del medicamento',
                    controlador: _nombreController,
                  ),
                  const SizedBox(height: 12),
                  _construirDesplegableTipo(),
                  const SizedBox(height: 12),
                  _construirCampoTexto(
                    icono: Icons.science_rounded,
                    pista: 'Dosis (ej. 1 tableta, 5 ml, 500 mg)',
                    controlador: _dosisController,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              _construirBloqueContenedor(
                titulo: 'Fecha y Hora de la Primera Toma',
                hijos: [_construirSelectorFechaHora()],
              ),
              const SizedBox(height: 16),
              _construirBloqueContenedor(
                titulo: '¿Cada Cuánto Tiempo se Debe Tomar?',
                hijos: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final horas in _intervalosPredefinidos) ...[
                          _construirChipIntervalo(horas),
                          const SizedBox(width: 8),
                        ],
                        _construirChipPersonalizado(),
                      ],
                    ),
                  ),
                  if (_usarIntervaloPersonalizado) ...[
                    const SizedBox(height: 12),
                    _construirCampoTexto(
                      icono: Icons.schedule_rounded,
                      pista: 'Número de horas entre cada toma',
                      controlador: _horasPersonalizadoController,
                      tecladoNumerico: true,
                    ),
                  ],
                  const SizedBox(height: 16),
                  Row(
                    children: [
                      const Icon(
                        Icons.calendar_month_rounded,
                        size: 32,
                        color: EstiloSenior.textoOscuro,
                      ),
                      const SizedBox(width: 8),
                      const Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Duración',
                            style: TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 14),
                          ),
                          Text(
                            '(Días)',
                            style: TextStyle(
                                color: EstiloSenior.textoSecundario,
                                fontSize: 12),
                          ),
                        ],
                      ),
                      const Spacer(),
                      Wrap(
                        spacing: 6,
                        children: [7, 14, 30]
                            .map((dias) => _construirBotonDia(dias))
                            .toList(),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton(
                  onPressed: _guardando ? null : _guardarTratamiento,
                  child: _guardando
                      ? const SizedBox(
                          width: 22,
                          height: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            valueColor:
                                AlwaysStoppedAnimation<Color>(Colors.white),
                          ),
                        )
                      : Text(
                          _esEdicion
                              ? 'GUARDAR CAMBIOS'
                              : 'GUARDAR TRATAMIENTO',
                          style: const TextStyle(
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

  Future<void> _guardarTratamiento() async {
    final nombre = _nombreController.text.trim();
    final dosis = _dosisController.text.trim();

    if (nombre.isEmpty) {
      _mostrarError('Ingresa el nombre del medicamento.');
      return;
    }
    if (dosis.isEmpty) {
      _mostrarError('Ingresa la dosis del medicamento.');
      return;
    }
    if (_fechaPrimeraToma == null || _horaPrimeraToma == null) {
      _mostrarError('Selecciona la fecha y hora de la primera toma.');
      return;
    }

    int? intervaloHoras;
    if (_usarIntervaloPersonalizado) {
      intervaloHoras = int.tryParse(_horasPersonalizadoController.text);
      if (intervaloHoras == null || intervaloHoras <= 0) {
        _mostrarError('Ingresa un número válido de horas.');
        return;
      }
    } else {
      intervaloHoras = _intervaloSeleccionado;
    }
    if (intervaloHoras == null) {
      _mostrarError('Selecciona cada cuánto se debe tomar el medicamento.');
      return;
    }

    final primeraToma = DateTime(
      _fechaPrimeraToma!.year,
      _fechaPrimeraToma!.month,
      _fechaPrimeraToma!.day,
      _horaPrimeraToma!.hour,
      _horaPrimeraToma!.minute,
    );

    setState(() => _guardando = true);
    try {
      if (_esEdicion) {
        await BaseDatosMedicamentos.editarTratamiento(
          medicamento: widget.medicamentoAEditar!,
          nombre: nombre,
          tipo: _tipoSeleccionado,
          dosis: dosis,
          primeraToma: primeraToma,
          intervaloHoras: intervaloHoras,
          duracionDias: _duracionSeleccionada,
        );
      } else {
        await BaseDatosMedicamentos.registrarTratamiento(
          nombre: nombre,
          tipo: _tipoSeleccionado,
          dosis: dosis,
          primeraToma: primeraToma,
          intervaloHoras: intervaloHoras,
          duracionDias: _duracionSeleccionada,
        );
      }

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(_esEdicion
              ? 'Tratamiento actualizado correctamente'
              : 'Tratamiento guardado correctamente'),
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      _mostrarError('No se pudo guardar el tratamiento. Intenta de nuevo.');
    }
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: EstiloSenior.error),
    );
  }

  Widget _construirBloqueContenedor({
    required String titulo,
    required List<Widget> hijos,
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: EstiloSenior.decoracionTarjeta(radio: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            titulo,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: EstiloSenior.primario,
            ),
          ),
          const Divider(color: EstiloSenior.bordeSuave, height: 20),
          ...hijos,
        ],
      ),
    );
  }

  Widget _construirCampoTexto({
    required IconData icono,
    required String pista,
    required TextEditingController controlador,
    bool tecladoNumerico = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: EstiloSenior.fondoGris,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EstiloSenior.bordeSuave),
      ),
      child: Row(
        children: [
          Icon(icono, color: EstiloSenior.primario, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: TextField(
              controller: controlador,
              keyboardType:
                  tecladoNumerico ? TextInputType.number : TextInputType.text,
              decoration: InputDecoration(
                border: InputBorder.none,
                hintText: pista,
                hintStyle: const TextStyle(
                    color: EstiloSenior.textoSecundario, fontSize: 15),
              ),
              style: const TextStyle(fontSize: 16),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirDesplegableTipo() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        color: EstiloSenior.fondoGris,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: EstiloSenior.bordeSuave),
      ),
      child: Row(
        children: [
          const Icon(Icons.category_rounded,
              color: EstiloSenior.primario, size: 26),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _tipoSeleccionado,
                isExpanded: true,
                items: _tiposMedicamento.map((String valor) {
                  return DropdownMenuItem<String>(
                    value: valor,
                    child: Text(valor, style: const TextStyle(fontSize: 15)),
                  );
                }).toList(),
                onChanged: (nuevoValor) {
                  if (nuevoValor == null) return;
                  setState(() => _tipoSeleccionado = nuevoValor);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirSelectorFechaHora() {
    final fechaTexto = _fechaPrimeraToma == null
        ? 'Seleccionar fecha'
        : _formatearFecha(_fechaPrimeraToma!);
    final horaTexto = _horaPrimeraToma == null
        ? 'Seleccionar hora'
        : _formatearHora(_horaPrimeraToma!);

    return Row(
      children: [
        Expanded(
          child: _construirBotonSelector(
            icono: Icons.event_rounded,
            texto: fechaTexto,
            seleccionado: _fechaPrimeraToma != null,
            onTap: () async {
              final ahora = DateTime.now();
              final fecha = await showDatePicker(
                context: context,
                initialDate: _fechaPrimeraToma ?? ahora,
                firstDate: DateTime(ahora.year - 1),
                lastDate: DateTime(ahora.year + 3),
              );
              if (fecha != null) setState(() => _fechaPrimeraToma = fecha);
            },
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _construirBotonSelector(
            icono: Icons.access_time_rounded,
            texto: horaTexto,
            seleccionado: _horaPrimeraToma != null,
            onTap: () async {
              final hora = await showTimePicker(
                context: context,
                initialTime: _horaPrimeraToma ?? TimeOfDay.now(),
              );
              if (hora != null) setState(() => _horaPrimeraToma = hora);
            },
          ),
        ),
      ],
    );
  }

  Widget _construirBotonSelector({
    required IconData icono,
    required String texto,
    required bool seleccionado,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: seleccionado ? EstiloSenior.primario : EstiloSenior.bordeSuave,
            width: seleccionado ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Icon(
              icono,
              size: 20,
              color: seleccionado
                  ? EstiloSenior.primario
                  : EstiloSenior.textoSecundario,
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                texto,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: seleccionado
                      ? EstiloSenior.textoOscuro
                      : EstiloSenior.textoSecundario,
                ),
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirChipIntervalo(int horas) {
    final bool esSeleccionado =
        !_usarIntervaloPersonalizado && _intervaloSeleccionado == horas;
    final String etiqueta = horas == 24 ? '1 vez al día' : 'Cada $horas horas';

    return GestureDetector(
      onTap: () {
        setState(() {
          _usarIntervaloPersonalizado = false;
          _intervaloSeleccionado = horas;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: esSeleccionado ? EstiloSenior.primario : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: EstiloSenior.bordeSuave),
        ),
        child: Text(
          etiqueta,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: esSeleccionado ? Colors.white : EstiloSenior.textoOscuro,
          ),
        ),
      ),
    );
  }

  Widget _construirChipPersonalizado() {
    return GestureDetector(
      onTap: () {
        setState(() {
          _usarIntervaloPersonalizado = true;
          _intervaloSeleccionado = null;
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: _usarIntervaloPersonalizado
              ? EstiloSenior.primario
              : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: EstiloSenior.bordeSuave),
        ),
        child: Text(
          'Personalizado',
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: _usarIntervaloPersonalizado
                ? Colors.white
                : EstiloSenior.textoOscuro,
          ),
        ),
      ),
    );
  }

  Widget _construirBotonDia(int dias) {
    bool esSeleccionado = _duracionSeleccionada == dias;
    return GestureDetector(
      onTap: () => setState(() => _duracionSeleccionada = dias),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: esSeleccionado ? EstiloSenior.primario : Colors.white,
          shape: BoxShape.circle,
          border: Border.all(color: EstiloSenior.bordeSuave),
        ),
        child: Center(
          child: Text(
            '$dias',
            style: TextStyle(
              color: esSeleccionado ? Colors.white : EstiloSenior.textoOscuro,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ),
      ),
    );
  }

  String _formatearFecha(DateTime fecha) {
    final dia = fecha.day.toString().padLeft(2, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    return '$dia/$mes/${fecha.year}';
  }

  String _formatearHora(TimeOfDay hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}