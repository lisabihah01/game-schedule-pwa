import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  NotificationService._();
  static final NotificationService instance = NotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const String _channelId = 'game_schedule_channel';
  static const String _channelName = 'Game Schedule Reminders';
  static const String _channelDesc =
      'Notifikasi peringatan jadual permainan';

  Future<void> init() async {
    tz_data.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidSettings,
      iOS: iosSettings,
    );

    await _plugin.initialize(initSettings);
    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
    await _plugin
        .resolvePlatformSpecificImplementation<
            IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  NotificationDetails get _details => const NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription: _channelDesc,
          importance: Importance.high,
          priority: Priority.high,
          icon: '@mipmap/ic_launcher',
          // Note: color field removed — use colorized notification if needed
          playSound: true,
          enableVibration: true,
        ),
        iOS: DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      );

  /// Schedule a reminder notification before the game starts.
  Future<void> scheduleReminder({
    required int id,
    required String gameName,
    required DateTime gameStart,
    required int minutesBefore,
  }) async {
    final scheduledTime =
        gameStart.subtract(Duration(minutes: minutesBefore));

    if (scheduledTime.isBefore(DateTime.now())) return;

    final body = minutesBefore == 0
        ? 'Sudah tiba masa untuk bermain $gameName!'
        : '$gameName akan bermula dalam $minutesBefore minit.';

    await _plugin.zonedSchedule(
      id,
      'Peringatan Game 🎮',
      body,
      tz.TZDateTime.from(scheduledTime, tz.local),
      _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Schedule "game started" notification.
  Future<void> scheduleGameStart({
    required int id,
    required String gameName,
    required DateTime gameStart,
  }) async {
    if (gameStart.isBefore(DateTime.now())) return;

    await _plugin.zonedSchedule(
      id,
      'Masa Bermain! 🎮',
      'Sudah tiba masa untuk bermain $gameName!',
      tz.TZDateTime.from(gameStart, tz.local),
      _details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation:
          UILocalNotificationDateInterpretation.absoluteTime,
    );
  }

  /// Show instant notification (e.g. for change request to owner).
  Future<void> showInstant({
    required int id,
    required String title,
    required String body,
  }) async {
    await _plugin.show(id, title, body, _details);
  }

  /// Cancel notification by ID.
  Future<void> cancelById(int id) => _plugin.cancel(id);

  /// Cancel a list of notification IDs.
  Future<void> cancelRange(List<int> ids) async {
    for (final id in ids) {
      await _plugin.cancel(id);
    }
  }

  /// Cancel all notifications.
  Future<void> cancelAll() => _plugin.cancelAll();

  /// Generate stable notification ID from schedule ID + minute offset.
  static int reminderNotifId(String scheduleId, int minutes) {
    return scheduleId.hashCode ^ minutes.hashCode;
  }

  static int startNotifId(String scheduleId) {
    return scheduleId.hashCode ^ 0xFFFF;
  }
}
