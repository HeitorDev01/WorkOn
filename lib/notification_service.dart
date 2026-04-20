import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz_data;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notificationsPlugin = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz_data.initializeTimeZones(); // Inicializa fusos horários
    
    // Configuração para Android (o ícone tem de existir na pasta res/drawable ou mipmap)
    const AndroidInitializationSettings initializationSettingsAndroid =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const InitializationSettings initializationSettings = InitializationSettings(
      android: initializationSettingsAndroid,
    );

    // Inicializa o plugin com as configurações
    await _notificationsPlugin.initialize(
      settings: initializationSettings,
    );
  }

  // --- NOVA FUNÇÃO DE PERMISSÕES ADICIONADA AQUI ---
  static Future<void> solicitarPermissoes() async {
    final androidImplementation = _notificationsPlugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
        
    // Pede permissão para mostrar a notificação no ecrã (Necessário no Android 13+)
    await androidImplementation?.requestNotificationsPermission();
    
    // Pede permissão para disparar no segundo exato (Necessário no Android 12+)
    await androidImplementation?.requestExactAlarmsPermission();
  }
  // ------------------------------------------------

  static Future<void> agendarNotificacao({
    required int id,
    required String titulo,
    required String corpo,
    required DateTime dataAgendada,
  }) async {
    await _notificationsPlugin.zonedSchedule(
      id: id, 
      title: titulo, 
      body: corpo, 
      scheduledDate: tz.TZDateTime.from(dataAgendada, tz.local), 
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'canal_tarefas',
          'Lembretes de Tarefas',
          channelDescription: 'Notificações de tarefas do WorkOn',
          importance: Importance.max,
          priority: Priority.high,
        ),
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle, 
    );
  }
  // --- FUNÇÃO PARA TESTE IMEDIATO ---
  static Future<void> mostrarNotificacaoImediata() async {
    await _notificationsPlugin.show(
      id: 0, // ID
      title: 'Teste Imediato WorkOn!', // Título
      body: 'A notificação apareceu na hora certa!', // Corpo
      notificationDetails:  NotificationDetails(
        android: AndroidNotificationDetails(
          'canal_imediato',
          'Notificações Imediatas',
          importance: Importance.max,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher', // Forçando o ícone por precaução
        ),
      ),
    );
  }
}