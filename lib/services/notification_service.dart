import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class NotificationService {
  static NotificationService? _instance;
  static NotificationService get i => _instance ??= NotificationService._();
  NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  Future<void> init() async {
    const DarwinInitializationSettings iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const InitializationSettings settings = InitializationSettings(
      iOS: iosSettings,
    );

    await _plugin.initialize(settings);
  }

  Future<void> showPomodoroComplete() async {
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      iOS: iosDetails,
    );

    await _plugin.show(
      0,
      'Zaman Doldu! 🍅',
      'Pomodoro tamamlandı! Şimdi biraz ara verip oyun oynama vakti.',
      platformDetails,
    );
  }

  Future<void> showBreakComplete() async {
    const DarwinNotificationDetails iosDetails = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const NotificationDetails platformDetails = NotificationDetails(
      iOS: iosDetails,
    );

    await _plugin.show(
      1,
      'Mola Bitti! ⏰',
      'Yeniden odaklanma zamanı. Uygulamaları kilitle ve devam et!',
      platformDetails,
    );
  }
}
