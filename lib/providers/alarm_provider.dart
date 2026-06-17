/// Alarm provider for managing alarms.
/// Handles CRUD operations for alarms stored in Hive.

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/alarm_model.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

class AlarmProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  List<AlarmModel> _alarms = [];
  bool _isLoading = false;
  String? _errorMessage;

  AlarmProvider(this._storageService) {
    _loadAlarms();
  }

  // Getters
  List<AlarmModel> get alarms => _alarms;
  List<AlarmModel> get enabledAlarms => _alarms.where((a) => a.isEnabled).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all alarms from storage
  void _loadAlarms() {
    _isLoading = true;
    notifyListeners();

    try {
      _alarms = _storageService.getAllAlarms();
      _alarms.sort((a, b) => a.time.compareTo(b.time));
    } catch (e) {
      _errorMessage = 'Failed to load alarms';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _scheduleAlarmNotification(AlarmModel alarm) async {
    if (!alarm.isEnabled) return;
    try {
      final notificationService = NotificationService();
      var alarmTime = alarm.time;
      if (alarmTime.isBefore(DateTime.now())) {
        // If the scheduled time is in the past today, schedule for tomorrow
        alarmTime = DateTime(
          DateTime.now().year,
          DateTime.now().month,
          DateTime.now().day + 1,
          alarm.time.hour,
          alarm.time.minute,
        );
      }
      await notificationService.scheduleNotification(
        id: alarm.id.hashCode,
        title: alarm.title,
        body: alarm.description ?? 'Alarm',
        scheduledDate: alarmTime,
        payload: alarm.id,
      );
    } catch (e) {
      if (kDebugMode) print('Error scheduling alarm: $e');
    }
  }

  Future<void> _cancelAlarmNotification(String id) async {
    try {
      await NotificationService().cancelNotification(id.hashCode);
    } catch (e) {
      if (kDebugMode) print('Error canceling alarm: $e');
    }
  }

  /// Create a new alarm
  Future<void> createAlarm({
    required String title,
    required DateTime time,
    String? description,
    List<int>? repeatDays,
    String? soundUri,
  }) async {
    try {
      final alarm = AlarmModel(
        id: const Uuid().v4(),
        title: title,
        description: description,
        time: time,
        isEnabled: true,
        repeatDays: repeatDays,
        soundUri: soundUri,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _storageService.saveAlarm(alarm);
      await _scheduleAlarmNotification(alarm);
      _alarms.add(alarm);
      _alarms.sort((a, b) => a.time.compareTo(b.time));
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to create alarm';
      notifyListeners();
    }
  }

  /// Update an existing alarm
  Future<void> updateAlarm({
    required String id,
    required String title,
    required DateTime time,
    String? description,
    List<int>? repeatDays,
    String? soundUri,
  }) async {
    try {
      final index = _alarms.indexWhere((a) => a.id == id);
      if (index != -1) {
        final updatedAlarm = _alarms[index].copyWith(
          title: title,
          time: time,
          description: description,
          repeatDays: repeatDays,
          soundUri: soundUri,
          updatedAt: DateTime.now(),
        );
        await _cancelAlarmNotification(id);
        await _storageService.saveAlarm(updatedAlarm);
        await _scheduleAlarmNotification(updatedAlarm);
        _alarms[index] = updatedAlarm;
        _alarms.sort((a, b) => a.time.compareTo(b.time));
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to update alarm';
    }
    notifyListeners();
  }

  /// Delete an alarm
  Future<void> deleteAlarm(String id) async {
    try {
      await _cancelAlarmNotification(id);
      await _storageService.deleteAlarm(id);
      _alarms.removeWhere((a) => a.id == id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete alarm';
    }
    notifyListeners();
  }

  /// Toggle alarm enabled status
  Future<void> toggleAlarm(String id) async {
    try {
      final index = _alarms.indexWhere((a) => a.id == id);
      if (index != -1) {
        final updatedAlarm = _alarms[index].copyWith(
          isEnabled: !_alarms[index].isEnabled,
          updatedAt: DateTime.now(),
        );
        await _cancelAlarmNotification(id);
        if (updatedAlarm.isEnabled) {
          await _scheduleAlarmNotification(updatedAlarm);
        }
        await _storageService.saveAlarm(updatedAlarm);
        _alarms[index] = updatedAlarm;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to toggle alarm';
    }
    notifyListeners();
  }

  /// Get alarm by ID
  AlarmModel? getAlarmById(String id) {
    try {
      return _alarms.firstWhere((a) => a.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Schedule notifications for enabled alarms
  Future<void> scheduleNotifications() async {
    for (var alarm in enabledAlarms) {
      await _scheduleAlarmNotification(alarm);
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
