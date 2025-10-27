import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest_all.dart' as tzdata;
// Conditional import: use browser notifications on web, no-op elsewhere
import 'package:jornada/services/web_notifications_stub.dart'
    if (dart.library.html) 'package:jornada/services/web_notifications.dart'
    as webnot;
import 'package:jornada/services/visual_notification_service.dart';

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  // Lazily created only on non-web platforms to avoid touching the plugin on web
  FlutterLocalNotificationsPlugin? _plugin;
  bool _initialized = false;
  Timer? _webTicker;
  FlutterTts? _tts; // mobile/desktop TTS

  final List<_WebScheduleItem> _webSchedules = [];
  final Map<int, int> _webLastFiredKey = {};

  Future<void> initialize() async {
    if (_initialized) return;
    
    if (kIsWeb) {
      // Web: use browser notifications only; do NOT touch the plugin
      debugPrint('[NotificationService] initialize (web)');
      await webnot.BrowserNotifications.requestPermission();
      _startWebTicker();
      _initialized = true;
      return;
    }

    // Mobile/desktop: set up timezone and plugin
    debugPrint('[NotificationService] initialize (mobile/desktop)');
    tzdata.initializeTimeZones();
    const androidSettings = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: androidSettings, iOS: iosSettings);
    _plugin = FlutterLocalNotificationsPlugin();
    await _plugin!.initialize(settings);
    // Initialize TTS for voice alerts
    _tts = FlutterTts();
    try {
      await _tts!.setLanguage('pt-BR');
      await _tts!.setSpeechRate(0.9);
      await _tts!.setPitch(1.0);
      await _tts!.setVolume(1.0);
    } catch (e) {
      debugPrint('[NotificationService] TTS init error: $e');
    }
    _initialized = true;
  }

  Future<void> requestPermissions() async {
    if (kIsWeb) {
      debugPrint('[NotificationService] requestPermissions (web)');
      await webnot.BrowserNotifications.requestPermission();
      return;
    }
    debugPrint('[NotificationService] requestPermissions (mobile/desktop)');
    final android = _plugin?.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await android?.requestNotificationsPermission();
    final ios = _plugin?.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    await ios?.requestPermissions(alert: true, badge: true, sound: true);
    // Note: _plugin may still be null if initialize() wasn't called yet
  }

  Future<void> scheduleNotification({
    required int id,
    required String title,
    required String body,
    required int weekday,
    required int hour,
    required int minute,
  }) async {
    if (kIsWeb) {
      // Store schedule locally; ticker will trigger it at the right minute while app is open
      debugPrint('[NotificationService] schedule (web) id=$id d=$weekday $hour:$minute');
      _webSchedules.add(_WebScheduleItem(
        id: id,
        title: title,
        body: body,
        weekday: weekday,
        hour: hour,
        minute: minute,
      ));
      // Don't kick the ticker here - let it run naturally
    } else {
      debugPrint('[NotificationService] schedule (mobile/desktop) id=$id d=$weekday $hour:$minute');
      if (_plugin == null) {
        debugPrint('[NotificationService] WARN: plugin is null; initialize() may not have run');
        return;
      }
      await _plugin!.zonedSchedule(
        id,
        title,
        body,
        _nextInstanceOfWeekdayTime(weekday, hour, minute),
        NotificationDetails(
          android: AndroidNotificationDetails(
            'work_alerts',
            'Alertas de Ponto',
            channelDescription: 'Notificações para lembrete de ponto',
            importance: Importance.high,
            priority: Priority.high,
            ongoing: true,
            autoCancel: false,
          ),
          iOS: const DarwinNotificationDetails(
            presentAlert: true,
            presentBadge: true,
            presentSound: true,
          ),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    }
  }

  tz.TZDateTime _nextInstanceOfWeekdayTime(int weekday, int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    tz.TZDateTime scheduledDate = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour, minute);
    
    while (scheduledDate.weekday != weekday || scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }
    
    return scheduledDate;
  }

  Future<void> cancelNotification(int id) async {
    if (!kIsWeb) {
      try {
        if (_plugin != null) {
          await _plugin!.cancel(id);
        }
      } catch (e) {
        debugPrint('[NotificationService] cancel($id) error: $e');
      }
    }
    if (kIsWeb) {
      _webSchedules.removeWhere((e) => e.id == id);
      _webLastFiredKey.remove(id);
    }
  }

  Future<void> cancelAllNotifications() async {
    if (!kIsWeb) {
      try {
        if (_plugin != null) {
          await _plugin!.cancelAll();
        }
      } catch (e) {
        debugPrint('[NotificationService] cancelAll error: $e');
      }
    }
    if (kIsWeb) {
      _webSchedules.clear();
      _webLastFiredKey.clear();
    }
  }

  // --- Web fallback helpers ---
  void _startWebTicker() {
    _webTicker?.cancel();
    // Ultra-precise timing with 10ms intervals
    _webTicker = Timer.periodic(const Duration(milliseconds: 10), (_) => _tickWeb());
  }

  void _tickWeb() {
    if (_webSchedules.isEmpty) return;

    final now = DateTime.now();
    final currentMinute = now.minute;

    // Check if it's time to fire any notification (by minute)
    for (final s in _webSchedules) {
      if (s.weekday == now.weekday && s.hour == now.hour && s.minute == currentMinute) {
        // Check if we haven't fired this yet this minute
        final lastFired = _webLastFiredKey[s.id];
        if (lastFired != currentMinute) {
          _webLastFiredKey[s.id] = currentMinute;
          debugPrint('[NotificationService] 🎯 EXACT TIME MATCH -> show id=${s.id} at ${now.hour}:${now.minute}:${now.second}.${now.millisecond}');
          _showNow(s.id, s.title, s.body);
        }
      }
    }
  }

  Future<void> _showNow(int id, String title, String body) async {
    // Show visual notification first and play audio when dialog appears
    await _showVisualAndAudio(id, title, body);
  }

  Future<void> _showVisualAndAudio(int id, String title, String body) async {
    if (kIsWeb) {
      debugPrint('[NotificationService] 🚀 STARTING NOTIFICATION id=$id (web)');
      // Show browser notification
      await webnot.BrowserNotifications.show(title: title, body: body);

      debugPrint('[NotificationService] 📱 Browser notification shown, starting visual+audio');
      // Show visual notification and speak simultaneously
      VisualNotificationService.instance.showNotificationWithAudio(
        title: title,
        message: body,
        audioText: body,
        onDismiss: () {
          debugPrint('[NotificationService] ✅ Visual notification dismissed by user');
        },
        onAction: () {
          debugPrint('[NotificationService] ✅ Visual notification action taken by user');
        },
      );
      debugPrint('[NotificationService] 🎯 NOTIFICATION COMPLETE id=$id (web)');
      return;
    }

    if (_plugin == null) {
      debugPrint('[NotificationService] ⚠️ WARN: plugin is null');
      return;
    }

    debugPrint('[NotificationService] 📱 STARTING NOTIFICATION id=$id (mobile/desktop)');
    // Mobile/desktop: show system notification and visual+audio
    await _plugin!.show(
      id,
      title,
      body,
      NotificationDetails(
        android: const AndroidNotificationDetails(
          'work_alerts',
          'Alertas de Ponto',
          channelDescription: 'Notificações para lembrete de ponto',
          importance: Importance.high,
          priority: Priority.high,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentBadge: true,
          presentSound: true,
        ),
      ),
    );

    debugPrint('[NotificationService] 📱 System notification shown, starting visual+audio');
    // Show visual notification with synchronized audio
    VisualNotificationService.instance.showNotificationWithAudio(
      title: title,
      message: body,
      audioText: body,
      onDismiss: () {
        debugPrint('[NotificationService] ✅ Visual notification dismissed by user');
      },
      onAction: () {
        debugPrint('[NotificationService] ✅ Visual notification action taken by user');
      },
    );
    debugPrint('[NotificationService] 🎯 NOTIFICATION COMPLETE id=$id (mobile/desktop)');
  }

  // Public API to show an instant notification across platforms
  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    debugPrint('[NotificationService] showInstantNotification id=$id');
    await _showNow(id, title, body);
  }

  // Play a short test beep to prime audio permissions (especially for web)
  Future<void> playTestBeep() async {
    // For web, initiate a brief voice to prime audio. Avoid beep per user request.
    if (kIsWeb) {
      await webnot.BrowserNotifications.speak(text: 'Teste de voz ativado para os alertas.');
    }
  }
}

class _WebScheduleItem {
  final int id;
  final String title;
  final String body;
  final int weekday;
  final int hour;
  final int minute;

  _WebScheduleItem({
    required this.id,
    required this.title,
    required this.body,
    required this.weekday,
    required this.hour,
    required this.minute,
  });
}
