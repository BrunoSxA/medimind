import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;
import '../models/toma.dart';

/// Recordatorios locales (en el propio teléfono) para cada toma programada.
/// Funcionan aunque la app esté cerrada o en segundo plano, porque el
/// sistema operativo (Android/iOS) es quien dispara la notificación en la
/// hora exacta, no la app.
///
/// Esto NO requiere internet ni Firebase: es 100% local a cada dispositivo.
class ServicioNotificaciones {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static bool _listo = false;

  /// Debe llamarse una sola vez en main(), después de runApp() o antes,
  /// no importa el orden respecto a Hive/Firebase.
  static Future<void> inicializar() async {
    tz_data.initializeTimeZones();

    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const initSettings =
        InitializationSettings(android: androidInit, iOS: iosInit);

    await _plugin.initialize(initSettings);

    // Permisos explícitos requeridos en Android 13+ y en iOS.
    final androidImpl = _plugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
    await androidImpl?.requestNotificationsPermission();
    await androidImpl?.requestExactAlarmsPermission();

    final iosImpl = _plugin.resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin>();
    await iosImpl?.requestPermissions(alert: true, badge: true, sound: true);

    _listo = true;
  }

  static const AndroidNotificationDetails _detalleAndroid =
      AndroidNotificationDetails(
    'canal_tomas_medimind',
    'Recordatorios de tomas',
    channelDescription: 'Avisa cuando toca tomar un medicamento registrado',
    importance: Importance.max,
    priority: Priority.high,
  );

  /// Programa una notificación para el momento exacto de [toma]. Si la
  /// hora ya pasó, no hace nada (no tiene sentido notificar algo pasado).
  static Future<void> programarParaToma(Toma toma) async {
    if (!_listo) return;
    if (toma.horaProgramada.isBefore(DateTime.now())) return;

    final id = toma.key as int;
    await _plugin.zonedSchedule(
      id,
      'Hora de tu medicamento 💊',
      '${toma.nombreMedicamento} • Dosis: ${toma.dosis}',
      tz.TZDateTime.from(toma.horaProgramada, tz.local),
      const NotificationDetails(
        android: _detalleAndroid,
        iOS: DarwinNotificationDetails(),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  static Future<void> cancelarParaToma(int idToma) async {
    await _plugin.cancel(idToma);
  }

  static Future<void> cancelarVarias(List<int> ids) async {
    for (final id in ids) {
      await _plugin.cancel(id);
    }
  }

  /// Reprograma TODAS las notificaciones futuras pendientes. Se llama una
  /// vez al abrir la app, como red de seguridad por si el sistema operativo
  /// borró las alarmas (por ejemplo, tras reiniciar el teléfono en algunos
  /// fabricantes que no respetan el permiso de arranque automático).
  static Future<void> reprogramarTodasLasPendientes(
      List<Toma> todasLasTomas) async {
    if (!_listo) return;
    final ahora = DateTime.now();
    for (final toma in todasLasTomas) {
      if (!toma.tomada && toma.horaProgramada.isAfter(ahora)) {
        await programarParaToma(toma);
      }
    }
  }
}