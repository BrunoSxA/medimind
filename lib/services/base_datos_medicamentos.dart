import 'package:hive_flutter/hive_flutter.dart';
import '../models/medicamento.dart';
import '../models/toma.dart';
import 'servicio_nube.dart';
import 'servicio_notificaciones.dart';

/// Capa de acceso a datos local con Hive. Guarda en disco (Android/iOS)
/// o IndexedDB (Web) sin código condicional por plataforma, empuja los
/// cambios a la nube (ServicioNube) y programa recordatorios locales
/// (ServicioNotificaciones) para cada toma.
class BaseDatosMedicamentos {
  static const String _cajaMedicamentosNombre = 'medicamentos';
  static const String _cajaTomasNombre = 'tomas';

  // Límite de seguridad para no generar miles de tomas por accidente.
  static const int _maxTomasPorTratamiento = 500;

  /// Debe llamarse una sola vez, antes de runApp(), en main().
  static Future<void> inicializar() async {
    await Hive.initFlutter();
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(MedicamentoAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(TomaAdapter());
    }
    await Hive.openBox<Medicamento>(_cajaMedicamentosNombre);
    await Hive.openBox<Toma>(_cajaTomasNombre);
  }

  static Box<Medicamento> get cajaMedicamentos =>
      Hive.box<Medicamento>(_cajaMedicamentosNombre);

  static Box<Toma> get cajaTomas => Hive.box<Toma>(_cajaTomasNombre);

  /// Guarda un tratamiento nuevo y genera automáticamente todas sus
  /// tomas programadas según intervaloHoras/duracionDias.
  static Future<void> registrarTratamiento({
    required String nombre,
    required String tipo,
    required String dosis,
    required DateTime primeraToma,
    required int intervaloHoras,
    required int duracionDias,
    String observaciones = '',
  }) async {
    final medicamento = Medicamento(
      nombre: nombre,
      tipo: tipo,
      dosis: dosis,
      intervaloHoras: intervaloHoras,
      duracionDias: duracionDias,
      fechaInicio: primeraToma,
      observaciones: observaciones,
    );
    await cajaMedicamentos.add(medicamento);

    final nuevasTomas =
        _generarTomasParaMedicamento(medicamento, medicamento.key as int);
    for (final toma in nuevasTomas) {
      await cajaTomas.add(toma);
      await ServicioNotificaciones.programarParaToma(toma);
    }
    _sincronizarEnSegundoPlano();
  }

  /// Actualiza un tratamiento existente. Vuelve a generar sus tomas
  /// futuras (conserva el historial de tomas ya pasadas/confirmadas).
  static Future<void> editarTratamiento({
    required Medicamento medicamento,
    required String nombre,
    required String tipo,
    required String dosis,
    required DateTime primeraToma,
    required int intervaloHoras,
    required int duracionDias,
    String observaciones = '',
  }) async {
    final key = medicamento.key as int;
    final ahora = DateTime.now();

    // Borra solo las tomas futuras/pendientes; conserva el historial.
    final tomasABorrar = cajaTomas.values
        .where((t) => t.medicamentoKey == key && !t.tomada)
        .toList();
    final keysBorradas = <int>[];
    for (final t in tomasABorrar) {
      keysBorradas.add(t.key as int);
      await t.delete();
    }
    if (keysBorradas.isNotEmpty) {
      await ServicioNube.eliminarTomasDeNube(keysBorradas);
      await ServicioNotificaciones.cancelarVarias(keysBorradas);
    }

    medicamento.nombre = nombre;
    medicamento.tipo = tipo;
    medicamento.dosis = dosis;
    medicamento.intervaloHoras = intervaloHoras;
    medicamento.duracionDias = duracionDias;
    medicamento.fechaInicio = primeraToma;
    medicamento.observaciones = observaciones;
    await medicamento.save();

    final nuevasTomas = _generarTomasParaMedicamento(medicamento, key)
        .where((t) => t.horaProgramada.isAfter(ahora))
        .toList();
    for (final toma in nuevasTomas) {
      await cajaTomas.add(toma);
      await ServicioNotificaciones.programarParaToma(toma);
    }
    _sincronizarEnSegundoPlano();
  }

  static List<Toma> _generarTomasParaMedicamento(
      Medicamento medicamento, int medicamentoKey) {
    final totalHoras = medicamento.duracionDias * 24;
    final cantidadTomasCalculada = medicamento.intervaloHoras > 0
        ? (totalHoras / medicamento.intervaloHoras).floor() + 1
        : 1;
    final cantidadTomas = cantidadTomasCalculada > _maxTomasPorTratamiento
        ? _maxTomasPorTratamiento
        : cantidadTomasCalculada;

    return List.generate(cantidadTomas, (i) {
      final horaToma = medicamento.fechaInicio
          .add(Duration(hours: medicamento.intervaloHoras * i));
      return Toma(
        medicamentoKey: medicamentoKey,
        nombreMedicamento: medicamento.nombre,
        dosis: medicamento.dosis,
        horaProgramada: horaToma,
      );
    });
  }

  /// Todas las tomas programadas para un día específico, ordenadas por hora.
  static List<Toma> tomasDeUnDia(DateTime dia) {
    return cajaTomas.values
        .where((t) =>
            t.horaProgramada.year == dia.year &&
            t.horaProgramada.month == dia.month &&
            t.horaProgramada.day == dia.day)
        .toList()
      ..sort((a, b) => a.horaProgramada.compareTo(b.horaProgramada));
  }

  /// Progreso (0.0 a 1.0) de los últimos 7 días, con la FECHA real de cada
  /// día (no solo un índice), para que la gráfica pueda mostrar el nombre
  /// de día correcto sin importar en qué día de la semana estemos hoy.
  static Map<DateTime, double> progresoUltimaSemana() {
    final hoy = DateTime.now();
    final resultado = <DateTime, double>{};
    for (int i = 6; i >= 0; i--) {
      final dia = DateTime(hoy.year, hoy.month, hoy.day)
          .subtract(Duration(days: i));
      final tomasDia = tomasDeUnDia(dia);
      if (tomasDia.isEmpty) {
        resultado[dia] = -1; // sin datos ese día
      } else {
        final completadas = tomasDia.where((t) => t.tomada).length;
        resultado[dia] = completadas / tomasDia.length;
      }
    }
    return resultado;
  }

  /// Marca (o desmarca) una toma como realizada.
  static Future<void> marcarTomada(Toma toma, {bool tomada = true}) async {
    toma.tomada = tomada;
    toma.horaConfirmacion = tomada ? DateTime.now() : null;
    await toma.save();

    if (tomada) {
      // Ya no hace falta recordarle algo que ya hizo.
      await ServicioNotificaciones.cancelarParaToma(toma.key as int);
    } else if (toma.horaProgramada.isAfter(DateTime.now())) {
      // Se desmarcó y la hora sigue siendo futura: reprogramamos el aviso.
      await ServicioNotificaciones.programarParaToma(toma);
    }
    _sincronizarEnSegundoPlano();
  }

  /// Borra un tratamiento y todas sus tomas asociadas.
  static Future<void> eliminarTratamiento(Medicamento medicamento) async {
    final key = medicamento.key as int;
    final tomasRelacionadas =
        cajaTomas.values.where((t) => t.medicamentoKey == key).toList();
    final keysBorradas = <int>[];
    for (final toma in tomasRelacionadas) {
      keysBorradas.add(toma.key as int);
      await toma.delete();
    }
    await medicamento.delete();
    if (keysBorradas.isNotEmpty) {
      await ServicioNube.eliminarTomasDeNube(keysBorradas);
      await ServicioNotificaciones.cancelarVarias(keysBorradas);
    }
  }

  /// Sube todas las tomas actuales a la nube. No bloquea la UI: si falla
  /// (sin internet, por ejemplo) simplemente se reintentará en el
  /// siguiente cambio, la app sigue funcionando 100% local mientras tanto.
  static void _sincronizarEnSegundoPlano() {
    ServicioNube.sincronizarTomas(cajaTomas.values.toList()).catchError((e) {
      // Silencioso a propósito: la app debe seguir funcionando sin conexión.
    });
  }
}