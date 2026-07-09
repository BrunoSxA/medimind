import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../styles/estilo.dart';
import '../models/toma.dart';
import '../models/medicamento.dart';
import '../services/base_datos_medicamentos.dart';
import 'registro_medicina.dart';

const List<String> _nombresDia = [
  'LUNES', 'MARTES', 'MIÉRCOLES', 'JUEVES', 'VIERNES', 'SÁBADO', 'DOMINGO',
];

const List<String> _nombresMes = [
  'ENE', 'FEB', 'MAR', 'ABR', 'MAY', 'JUN', 'JUL', 'AGO', 'SEP', 'OCT', 'NOV', 'DIC',
];

class ListaHorarios extends StatefulWidget {
  const ListaHorarios({super.key});

  @override
  State<ListaHorarios> createState() => _ListaHorariosState();
}

class _ListaHorariosState extends State<ListaHorarios> {
  late DateTime _diaSeleccionado;
  bool _mostrarTratamientos = false;

  @override
  void initState() {
    super.initState();
    final hoy = DateTime.now();
    _diaSeleccionado = DateTime(hoy.year, hoy.month, hoy.day);
  }

  void _cambiarDia(int delta) {
    setState(() {
      _diaSeleccionado = _diaSeleccionado.add(Duration(days: delta));
    });
  }

  void _irAHoy() {
    final hoy = DateTime.now();
    setState(() => _diaSeleccionado = DateTime(hoy.year, hoy.month, hoy.day));
  }

  String _formatearEncabezadoFecha(DateTime fecha) {
    final nombreDia = _nombresDia[fecha.weekday - 1];
    final nombreMes = _nombresMes[fecha.month - 1];
    return '$nombreDia ${fecha.day} $nombreMes';
  }

  Future<void> _editarTratamiento(Medicamento medicamento) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => RegistroMedicina(medicamentoAEditar: medicamento),
      ),
    );
  }

  void _confirmarEliminarTratamiento(Medicamento medicamento) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('¿Eliminar tratamiento?',
            style: TextStyle(fontWeight: FontWeight.bold)),
        content: Text(
            '¿Seguro que quieres eliminar "${medicamento.nombre}" y todas sus tomas programadas?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR',
                style: TextStyle(color: EstiloSenior.textoSecundario)),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              await BaseDatosMedicamentos.eliminarTratamiento(medicamento);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Tratamiento eliminado')),
                );
              }
            },
            child: const Text('ELIMINAR',
                style: TextStyle(
                    color: EstiloSenior.error, fontWeight: FontWeight.bold)),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final hoy = DateTime.now();
    final esHoy = _diaSeleccionado.year == hoy.year &&
        _diaSeleccionado.month == hoy.month &&
        _diaSeleccionado.day == hoy.day;

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          const SizedBox(height: 60),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                IconButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded,
                      color: EstiloSenior.textoOscuro),
                  onPressed: () => Navigator.pop(context),
                ),
                const Text(
                  'MI AGENDA MÉDICA',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w900,
                    color: EstiloSenior.textoOscuro,
                    letterSpacing: 0.5,
                  ),
                ),
                IconButton(
                  icon: Icon(
                    _mostrarTratamientos
                        ? Icons.calendar_view_day_rounded
                        : Icons.tune_rounded,
                    color: EstiloSenior.primario,
                  ),
                  tooltip: 'Editar tratamientos',
                  onPressed: () =>
                      setState(() => _mostrarTratamientos = !_mostrarTratamientos),
                ),
              ],
            ),
          ),
          Expanded(
            child: _mostrarTratamientos
                ? _construirListaTratamientos()
                : _construirTimelineDia(esHoy),
          ),
        ],
      ),
    );
  }

  Widget _construirTimelineDia(bool esHoy) {
    return Column(
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(vertical: 4),
          color: const Color(0xFFE9F1F6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              IconButton(
                icon: const Icon(Icons.chevron_left_rounded, size: 22),
                color: EstiloSenior.primario,
                onPressed: () => _cambiarDia(-1),
              ),
              Text(
                _formatearEncabezadoFecha(_diaSeleccionado),
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: EstiloSenior.primarioOscuro,
                  letterSpacing: 0.5,
                ),
              ),
              IconButton(
                icon: const Icon(Icons.chevron_right_rounded, size: 22),
                color: EstiloSenior.primario,
                onPressed: () => _cambiarDia(1),
              ),
              TextButton(
                onPressed: esHoy ? null : _irAHoy,
                child: Text(
                  'HOY',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: esHoy ? Colors.grey.shade300 : EstiloSenior.acento,
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ValueListenableBuilder<Box<Toma>>(
            valueListenable: BaseDatosMedicamentos.cajaTomas.listenable(),
            builder: (context, caja, _) {
              final tomasDelDia =
                  BaseDatosMedicamentos.tomasDeUnDia(_diaSeleccionado);

              if (tomasDelDia.isEmpty) return _construirEstadoVacio();

              final grupos = _agruparPorFranja(tomasDelDia);

              return ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                physics: const BouncingScrollPhysics(),
                children: [
                  for (final entrada in grupos.entries)
                    if (entrada.value.isNotEmpty)
                      ..._construirSeccion(
                        titulo: entrada.key,
                        tomas: entrada.value,
                        colorPunto: _colorDeFranja(entrada.key),
                        esUltimaSeccionConDatos: entrada.key ==
                            grupos.entries
                                .lastWhere((e) => e.value.isNotEmpty)
                                .key,
                      ),
                ],
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _construirListaTratamientos() {
    return ValueListenableBuilder<Box<Medicamento>>(
      valueListenable: BaseDatosMedicamentos.cajaMedicamentos.listenable(),
      builder: (context, caja, _) {
        final tratamientos = caja.values.toList();
        if (tratamientos.isEmpty) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(32.0),
              child: Text(
                'Aún no has registrado ningún tratamiento',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
              ),
            ),
          );
        }
        return ListView.builder(
          padding: const EdgeInsets.all(16),
          itemCount: tratamientos.length,
          itemBuilder: (context, index) {
            final medicamento = tratamientos[index];
            return Container(
              margin: const EdgeInsets.only(bottom: 12),
              padding: const EdgeInsets.all(14),
              decoration: EstiloSenior.decoracionTarjeta(radio: 16),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: EstiloSenior.primario.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.medication_rounded,
                        color: EstiloSenior.primario),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(medicamento.nombre,
                            style: const TextStyle(
                                fontWeight: FontWeight.bold, fontSize: 15)),
                        Text(
                          '${medicamento.dosis} • cada ${medicamento.intervaloHoras}h • ${medicamento.duracionDias} días',
                          style: const TextStyle(
                              fontSize: 12,
                              color: EstiloSenior.textoSecundario),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.edit_outlined,
                        color: EstiloSenior.primario),
                    onPressed: () => _editarTratamiento(medicamento),
                  ),
                  IconButton(
                    icon: const Icon(Icons.delete_outline_rounded,
                        color: EstiloSenior.error),
                    onPressed: () => _confirmarEliminarTratamiento(medicamento),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  Widget _construirEstadoVacio() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.event_available_rounded, size: 48, color: Colors.grey.shade300),
            const SizedBox(height: 12),
            Text(
              'No hay tomas programadas para este día',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade500, fontSize: 14),
            ),
          ],
        ),
      ),
    );
  }

  Map<String, List<Toma>> _agruparPorFranja(List<Toma> tomas) {
    final manana = <Toma>[];
    final tarde = <Toma>[];
    final noche = <Toma>[];
    for (final t in tomas) {
      final hora = t.horaProgramada.hour;
      if (hora < 12) {
        manana.add(t);
      } else if (hora < 18) {
        tarde.add(t);
      } else {
        noche.add(t);
      }
    }
    return {'Mañana': manana, 'Tarde': tarde, 'Noche': noche};
  }

  Color _colorDeFranja(String franja) {
    switch (franja) {
      case 'Mañana':
        return EstiloSenior.primarioClaro;
      case 'Tarde':
        return EstiloSenior.acento;
      default:
        return EstiloSenior.primarioOscuro;
    }
  }

  List<Widget> _construirSeccion({
    required String titulo,
    required List<Toma> tomas,
    required Color colorPunto,
    required bool esUltimaSeccionConDatos,
  }) {
    return [
      _construirEncabezadoSeccion(titulo: titulo, colorPunto: colorPunto),
      for (int i = 0; i < tomas.length; i++)
        _construirFilaTimeline(
          toma: tomas[i],
          colorLinea: colorPunto,
          esUltimaFila: esUltimaSeccionConDatos && i == tomas.length - 1,
        ),
    ];
  }

  Widget _construirEncabezadoSeccion({
    required String titulo,
    required Color colorPunto,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          const SizedBox(width: 45),
          Icon(Icons.circle, color: colorPunto, size: 10),
          const SizedBox(width: 10),
          Text(titulo,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        ],
      ),
    );
  }

  Widget _construirFilaTimeline({
    required Toma toma,
    required Color colorLinea,
    required bool esUltimaFila,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 45,
          child: Padding(
            padding: const EdgeInsets.only(top: 8.0),
            child: Text(
              _formatearHora24(toma.horaProgramada),
              style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: EstiloSenior.primarioOscuro),
            ),
          ),
        ),
        Container(
          width: 2,
          height: 70,
          color: esUltimaFila ? Colors.transparent : colorLinea.withAlpha(120),
          margin: const EdgeInsets.symmetric(horizontal: 4),
        ),
        const SizedBox(width: 10),
        Expanded(child: _construirTarjetaToma(toma)),
      ],
    );
  }

  Widget _construirTarjetaToma(Toma toma) {
    final ahora = DateTime.now();
    final vencida = !toma.tomada && toma.horaProgramada.isBefore(ahora);

    final Color colorFondo;
    final IconData icono;
    final Color colorIcono;
    final String etiquetaEstado;
    final Color colorEtiqueta;

    if (toma.tomada) {
      colorFondo = const Color(0xFFE6F2ED);
      icono = Icons.check_circle_rounded;
      colorIcono = EstiloSenior.exito;
      etiquetaEstado = 'TOMADO';
      colorEtiqueta = EstiloSenior.exito;
    } else if (vencida) {
      colorFondo = const Color(0xFFFBEAE8);
      icono = Icons.error_rounded;
      colorIcono = EstiloSenior.error;
      etiquetaEstado = 'NO TOMADO';
      colorEtiqueta = EstiloSenior.error;
    } else {
      colorFondo = const Color(0xFFEFF4F8);
      icono = Icons.radio_button_unchecked_rounded;
      colorIcono = EstiloSenior.textoSecundario;
      etiquetaEstado = 'PENDIENTE';
      colorEtiqueta = EstiloSenior.textoSecundario;
    }

    return GestureDetector(
      onTap: () {
        BaseDatosMedicamentos.marcarTomada(toma, tomada: !toma.tomada);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colorFondo,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black.withOpacity(0.04)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(etiquetaEstado,
                      style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                          color: colorEtiqueta)),
                  Text(toma.nombreMedicamento,
                      style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: EstiloSenior.textoOscuro)),
                  const SizedBox(height: 4),
                  Text('Dosis: ${toma.dosis}',
                      style: const TextStyle(
                          fontSize: 11, color: EstiloSenior.textoSecundario)),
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
        ),
      ),
    );
  }

  String _formatearHora24(DateTime hora) {
    final h = hora.hour.toString().padLeft(2, '0');
    final m = hora.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}