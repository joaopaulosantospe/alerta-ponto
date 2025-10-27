import 'package:flutter/foundation.dart';
import 'package:jornada/models/user_profile.dart';
import 'package:jornada/models/work_schedule.dart';
import 'package:jornada/models/alert_config.dart';
import 'package:jornada/services/storage_service.dart';
import 'package:jornada/services/notification_service.dart';

class ScheduleService {
  final StorageService _storage = StorageService();
  final NotificationService _notifications = NotificationService();

  Future<void> initialize() async {
    await _notifications.initialize();
    await _notifications.requestPermissions();
  }

  Future<UserProfile?> getUserProfile() => _storage.getUserProfile();

  Future<void> saveUserProfile(String name) async {
    final now = DateTime.now();
    final profile = UserProfile(name: name, createdAt: now, updatedAt: now);
    await _storage.saveUserProfile(profile);
  }

  Future<void> updateUserProfile(String name) async {
    final existing = await _storage.getUserProfile();
    if (existing != null) {
      final updated = existing.copyWith(name: name, updatedAt: DateTime.now());
      await _storage.saveUserProfile(updated);
    } else {
      await saveUserProfile(name);
    }
  }

  Future<void> deleteUserProfile() => _storage.deleteUserProfile();

  Future<WorkSchedule?> getWorkSchedule() => _storage.getWorkSchedule();

  Future<void> saveWorkSchedule(Map<int, DaySchedule> days) async {
    final now = DateTime.now();
    final schedule = WorkSchedule(days: days, createdAt: now, updatedAt: now);
    await _storage.saveWorkSchedule(schedule);
  }

  Future<void> deleteWorkSchedule() async {
    await _storage.deleteWorkSchedule();
    await _notifications.cancelAllNotifications();
    final config = await _storage.getAlertConfig();
    await _storage.saveAlertConfig(config.copyWith(isActive: false, updatedAt: DateTime.now()));
  }

  Future<AlertConfig> getAlertConfig() => _storage.getAlertConfig();

  Future<void> activateAlerts() async {
    debugPrint('[ScheduleService] 🎯 activateAlerts called');
    final schedule = await getWorkSchedule();
    final profile = await getUserProfile();

    debugPrint('[ScheduleService] Schedule found: ${schedule != null}');
    debugPrint('[ScheduleService] Profile found: ${profile != null}');

    if (schedule == null || profile == null) {
      debugPrint('[ScheduleService] ❌ Missing schedule or profile, aborting');
      return;
    }

    debugPrint('[ScheduleService] 📱 Requesting notification permissions...');
    // Ensure permissions are requested right before activation (useful for web)
    await _notifications.requestPermissions();

    debugPrint('[ScheduleService] 🗑️ Clearing previous notifications...');
    // Clear any previous schedules
    await _notifications.cancelAllNotifications();

    debugPrint('[ScheduleService] 📋 Setting up notifications for ${schedule.days.length} days');
    int notificationId = 1000;
    for (final entry in schedule.days.entries) {
      final weekday = entry.key;
      final daySchedule = entry.value;

      debugPrint('[ScheduleService] 📅 Day $weekday: ${daySchedule.entryTime} - ${daySchedule.exitTime}');

      final entryParts = daySchedule.entryTime.split(':');
      final entryHour = int.parse(entryParts[0]);
      final entryMinute = int.parse(entryParts[1]);

      debugPrint('[ScheduleService] ⏰ Scheduling entry notification: $entryHour:$entryMinute (${_getGreetingMessage(entryHour)})');
      await _notifications.scheduleNotification(
        id: notificationId++,
        title: 'Hora do Ponto de Entrada',
        body: '${_getGreetingMessage(entryHour)}, ${profile.name}! Já está na hora de registrar seu ponto de entrada.',
        weekday: weekday,
        hour: entryHour,
        minute: entryMinute,
      );

      final exitParts = daySchedule.exitTime.split(':');
      final exitHour = int.parse(exitParts[0]);
      final exitMinute = int.parse(exitParts[1]);

      debugPrint('[ScheduleService] ⏰ Scheduling exit notification: $exitHour:$exitMinute (${_getGreetingMessage(exitHour)})');
      await _notifications.scheduleNotification(
        id: notificationId++,
        title: 'Hora do Ponto de Saída',
        body: '${_getGreetingMessage(exitHour)}, ${profile.name}! Já está na hora de registrar seu ponto de saída.',
        weekday: weekday,
        hour: exitHour,
        minute: exitMinute,
      );
    }

    debugPrint('[ScheduleService] 💾 Saving alert config as active');
    final config = AlertConfig(isActive: true, createdAt: DateTime.now(), updatedAt: DateTime.now());
    await _storage.saveAlertConfig(config);

    debugPrint('[ScheduleService] ✅ Alerts activated successfully');
  }

  String _getGreetingMessage(int hour) {
    if (hour < 12) {
      return 'Bom dia';
    } else if (hour < 18) {
      return 'Boa tarde';
    } else {
      return 'Boa noite';
    }
  }

  Future<void> deactivateAlerts() async {
    await _notifications.cancelAllNotifications();
    final config = await _storage.getAlertConfig();
    await _storage.saveAlertConfig(config.copyWith(isActive: false, updatedAt: DateTime.now()));
  }
}
