import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../styles/estilo.dart';
import '../models/toma.dart';
import '../services/base_datos_medicamentos.dart';
import '../services/servicio_nube.dart';
import 'registro_medicina.dart';
import 'lista_horarios.dart';
import 'contacto.dart';
import 'vinculados.dart';
import 'perfil_usuario.dart';

const List<String> _letrasDia = ['L', 'M', 'M', 'J', 'V', 'S', 'D'];

class PaginaInicio extends StatefulWidget {
  const PaginaInicio({super.key});

  @override
  State<PaginaInicio> createState() => _PaginaInicioState();
}

class _PaginaInicioState extends State<PaginaInicio> {
  Future<void> _abrirRegistroMedicina() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const RegistroMedicina()),
    );
  }

  Future<void> _abrirPerfil() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const PantallaPerfil()),
    );
    // El nombre pudo haber cambiado: refrescamos el saludo.
    if (mounted) setState(() {});
  }

  void _confirmarToma(Toma toma) {
    BaseDatosMedicamentos.marcarTomada(toma);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${toma.nombreMedicamento} marcado como tomado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final nombre = ServicioNube.miNombre;
    final saludo = nombre == 'Usuario MediMind' ? 'HOLA' : 'HOLA, ${nombre.toUpperCase()}';

    return Scaffold(
      backgroundColor: EstiloSenior.fondoGris,
      body: ValueListenableBuilder<Box<Toma>>(
        valueListenable: BaseDatosMedicamentos.cajaTomas.listenable(),
        builder: (context, caja, _) {
          final tomasHoy = BaseDatosMedicamentos.tomasDeUnDia(DateTime.now());
          final progresoSemana = BaseDatosMedicamentos.progresoUltimaSemana();
          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 55),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              saludo,
                              style: const TextStyle(
                                fontSize: 26,
                                fontWeight: FontWeight.w900,
                                color: EstiloSenior.primario,
                                letterSpacing: 0.5,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'Este es tu resumen de hoy',
                              style: TextStyle(
                                fontSize: 14,
                                color: EstiloSenior.textoSecundario,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                      IconButton(
                        onPressed: _abrirPerfil,
                        tooltip: 'Mi perfil',
                        icon: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: EstiloSenior.primario.withOpacity(0.1),
                            shape: BoxShape.circle,
                          ),
                          child: const Icon(Icons.person_rounded,
                              color: EstiloSenior.primario, size: 26),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _construirAnilloProgreso(tomasHoy),
                  const SizedBox(height: 20),
                  _construirGraficaSemana(progresoSemana),
                  const SizedBox(height: 20),
                  _construirAlertaProximaToma(tomasHoy),
                  const SizedBox(height: 25),
                  const Text(
                    'Acciones Rápidas',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: EstiloSenior.textoOscuro,
                    ),
                  ),
                  const SizedBox(height: 12),
                  GridView.count(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    crossAxisCount: 2,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                    childAspectRatio: 1.4,
                    children: [
                      _construirBotonAccion(
                        icono: Icons.add_circle_outline_rounded,
                        titulo: 'Registrar\nMedicina',
                        alPresionar: _abrirRegistroMedicina,
                      ),
                      _construirBotonAccion(
                        icono: Icons.calendar_month_rounded,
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
                        titulo: 'Contacto\nMédico',
                        alPresionar: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) =>
                                  const PantallaContactoMedico(),
                            ),
                          );
                        },
                      ),
                      _construirBotonAccion(
                        icono: Icons.diversity_3_rounded,
                        titulo: 'Vinculados',
                        alPresionar: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const PantallaVinculados(),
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
          );
        },
      ),
    );
  }

  Widget _construirAnilloProgreso(List<Toma> tomas) {
    final completadas = tomas.where((t) => t.tomada).length;
    final total = tomas.length;
    final progreso = total == 0 ? 0.0 : completadas / total;
    final porcentajeTexto = '${(progreso * 100).round()}%';

    final String mensajeAnimo;
    if (total == 0) {
      mensajeAnimo = 'SIN TOMAS\nHOY';
    } else if (progreso >= 1) {
      mensajeAnimo = '¡TODO\nCOMPLETADO!';
    } else if (progreso >= 0.5) {
      mensajeAnimo = '¡BUEN\nPROGRESO!';
    } else {
      mensajeAnimo = 'SIGUE\nASÍ';
    }

    return Center(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: EstiloSenior.decoracionTarjeta(radio: 26),
        child: Column(
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  width: 150,
                  height: 150,
                  child: CircularProgressIndicator(
                    value: total == 0 ? 0 : progreso,
                    strokeWidth: 12,
                    backgroundColor: EstiloSenior.bordeSuave,
                    valueColor: const AlwaysStoppedAnimation<Color>(
                      EstiloSenior.acento,
                    ),
                  ),
                ),
                Column(
                  children: [
                    Text(
                      porcentajeTexto,
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        color: EstiloSenior.textoOscuro,
                      ),
                    ),
                    Text(
                      mensajeAnimo,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        color: EstiloSenior.primario,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 15),
            Text(
              total == 0
                  ? 'No tienes tomas programadas para hoy'
                  : 'HOY: $completadas de $total tomas realizadas',
              style: const TextStyle(
                fontSize: 13,
                color: EstiloSenior.textoSecundario,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Gráfica de barras con el avance de los últimos 7 días. CORREGIDO:
  /// ahora cada barra usa la fecha real (t.key, un DateTime) para saber
  /// qué día de la semana le toca mostrar, en vez de un orden fijo L-D.
  Widget _construirGraficaSemana(Map<DateTime, double> progreso) {
    final hoy = DateTime.now();
    final hoySinHora = DateTime(hoy.year, hoy.month, hoy.day);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: EstiloSenior.decoracionTarjeta(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Avance de la última semana',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: EstiloSenior.textoOscuro,
            ),
          ),
          const SizedBox(height: 18),
          SizedBox(
            height: 95,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: progreso.entries.map((entrada) {
                final fecha = entrada.key;
                final valor = entrada.value;
                final sinDatos = valor < 0;
                final alturaBarra = sinDatos ? 6.0 : 6.0 + (valor * 60);
                final esHoy = fecha == hoySinHora;
                // fecha.weekday: 1 = lunes ... 7 = domingo → índice 0-6
                final letra = _letrasDia[fecha.weekday - 1];

                return Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 400),
                          height: alturaBarra,
                          decoration: BoxDecoration(
                            color: sinDatos
                                ? EstiloSenior.bordeSuave
                                : (valor >= 1
                                    ? EstiloSenior.acento
                                    : EstiloSenior.primarioClaro),
                            borderRadius: BorderRadius.circular(6),
                            border: esHoy
                                ? Border.all(color: EstiloSenior.primarioOscuro, width: 1.5)
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          letra,
                          style: TextStyle(
                            fontSize: 11,
                            fontWeight: esHoy ? FontWeight.w900 : FontWeight.w600,
                            color: esHoy
                                ? EstiloSenior.primarioOscuro
                                : EstiloSenior.textoSecundario,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _construirAlertaProximaToma(List<Toma> tomasHoy) {
    final pendientes = tomasHoy.where((t) => !t.tomada).toList();
    final Toma? proxima = pendientes.isEmpty ? null : pendientes.first;

    return Container(
      decoration: EstiloSenior.decoracionTarjeta(),
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 16),
            decoration: const BoxDecoration(
              color: EstiloSenior.primario,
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
          if (proxima == null)
            const Padding(
              padding: EdgeInsets.all(20.0),
              child: Text(
                '¡Estás al día! No tienes tomas pendientes.',
                style: TextStyle(
                  color: EstiloSenior.textoOscuro,
                  fontWeight: FontWeight.w600,
                  fontSize: 14,
                ),
              ),
            )
          else ...[
            Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: EstiloSenior.acento.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.medication_liquid_rounded,
                      color: EstiloSenior.primario,
                      size: 36,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${proxima.nombreMedicamento}: ${proxima.dosis}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: EstiloSenior.textoOscuro,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'HORA: ${_formatearHora(proxima.horaProgramada)}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w900,
                            fontSize: 16,
                            color: EstiloSenior.primarioOscuro,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
              child: SizedBox(
                width: double.infinity,
                height: 48,
                child: ElevatedButton.icon(
                  onPressed: () => _confirmarToma(proxima),
                  icon: const Icon(Icons.check_rounded, color: Colors.white),
                  label: const Text(
                    'CONFIRMAR TOMA',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _construirBotonAccion({
    required IconData icono,
    required String titulo,
    required VoidCallback alPresionar,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: EstiloSenior.primario,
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

  String _formatearHora(DateTime hora) {
    final h = hora.hour % 12 == 0 ? 12 : hora.hour % 12;
    final m = hora.minute.toString().padLeft(2, '0');
    final sufijo = hora.hour >= 12 ? 'PM' : 'AM';
    return '$h:$m $sufijo';
  }
}