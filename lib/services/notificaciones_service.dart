import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificacionesService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = 
      FlutterLocalNotificationsPlugin();

static Future<void> inicializar() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('America/El_Salvador'));

    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const DarwinInitializationSettings initializationSettingsIOS =
        DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
      iOS: initializationSettingsIOS,
    );

    await _notificationsPlugin.initialize(
      settings: initializationSettings,
    );

    // 👇 NUEVO: Pedimos los permisos a Android explícitamente
    final androidPlugin = _notificationsPlugin.resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>();
        
    if (androidPlugin != null) {
      await androidPlugin.requestNotificationsPermission();
      await androidPlugin.requestExactAlarmsPermission();
    }
  }

  static Future<void> programarRecordatoriosFijos({
    required int idEventoPrincipal, 
    required String titulo,
    required DateTime fechaEvento,
  }) async {
    final unDiaAntes = fechaEvento.subtract(const Duration(days: 1));
    final unaHoraAntes = fechaEvento.subtract(const Duration(hours: 1));

    final int idCorto = idEventoPrincipal.hashCode % 100000;

    await _programarUnaNotificacion(idCorto * 10 + 1, titulo, '¡Tu evento es mañana!', unDiaAntes);
    await _programarUnaNotificacion(idCorto * 10 + 2, titulo, 'Tu evento empieza en 1 hora.', unaHoraAntes);
    await _programarUnaNotificacion(idCorto * 10 + 3, titulo, '¡Tu evento está comenzando!', fechaEvento);
  }

  static Future<void> _programarUnaNotificacion(int id, String titulo, String cuerpo, DateTime fecha) async {
    if (fecha.isBefore(DateTime.now())) return;

    final NotificationDetails detallesNotificacion = NotificationDetails(
      android: const AndroidNotificationDetails(
        'canal_calendario',
        'Recordatorios de Eventos',
        importance: Importance.max,
        priority: Priority.high,
        icon: '@mipmap/ic_launcher',
      ),
      iOS: const DarwinNotificationDetails(),
    );

    // 👇 Corrección 2: Todos los datos ahora deben llevar su etiqueta (id:, title:, body:, etc.)
    // 👇 Corrección 3: Eliminamos la línea "uiLocalNotificationDateInterpretation"
    await _notificationsPlugin.zonedSchedule(
      id: id,
      title: titulo,
      body: cuerpo,
      scheduledDate: tz.TZDateTime.from(fecha, tz.local),
      notificationDetails: detallesNotificacion,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );
  }
}