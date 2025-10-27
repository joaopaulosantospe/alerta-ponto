import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:jornada/models/user_profile.dart';
import 'package:jornada/models/work_schedule.dart';
import 'package:jornada/models/alert_config.dart';

class StorageService {
  static const _userProfileKey = 'user_profile';
  static const _workScheduleKey = 'work_schedule';
  static const _alertConfigKey = 'alert_config';

  Future<UserProfile?> getUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_userProfileKey);
    if (jsonString == null) return null;
    return UserProfile.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveUserProfile(UserProfile profile) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_userProfileKey, jsonEncode(profile.toJson()));
  }

  Future<void> deleteUserProfile() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_userProfileKey);
  }

  Future<WorkSchedule?> getWorkSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_workScheduleKey);
    if (jsonString == null) return null;
    return WorkSchedule.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveWorkSchedule(WorkSchedule schedule) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_workScheduleKey, jsonEncode(schedule.toJson()));
  }

  Future<void> deleteWorkSchedule() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_workScheduleKey);
  }

  Future<AlertConfig> getAlertConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final jsonString = prefs.getString(_alertConfigKey);
    if (jsonString == null) {
      final defaultConfig = AlertConfig(
        isActive: false,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );
      return defaultConfig;
    }
    return AlertConfig.fromJson(jsonDecode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveAlertConfig(AlertConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_alertConfigKey, jsonEncode(config.toJson()));
  }
}
