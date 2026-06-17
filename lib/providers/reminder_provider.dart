/// Reminder provider for managing reminders.
/// Handles CRUD operations for reminders stored in Hive.

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/reminder_model.dart';
import '../services/local_storage_service.dart';
import '../services/notification_service.dart';

class ReminderProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  List<ReminderModel> _reminders = [];
  bool _isLoading = false;
  String? _errorMessage;

  ReminderProvider(this._storageService) {
    _loadReminders();
  }

  // Getters
  List<ReminderModel> get reminders => _reminders;
  List<ReminderModel> get enabledReminders =>
      _reminders.where((r) => r.isEnabled).toList();
  List<ReminderModel> get upcomingReminders =>
      _reminders.where((r) => r.isEnabled && r.reminderTime.isAfter(DateTime.now())).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all reminders from storage
  void _loadReminders() {
    _isLoading = true;
    notifyListeners();

    try {
      _reminders = _storageService.getAllReminders();
      _reminders.sort((a, b) => b.priority.compareTo(a.priority));
    } catch (e) {
      _errorMessage = 'Failed to load reminders';
    }

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _scheduleReminderNotification(ReminderModel reminder) async {
    if (!reminder.isEnabled) return;
    try {
      if (reminder.reminderTime.isAfter(DateTime.now())) {
        await NotificationService().scheduleNotification(
          id: reminder.id.hashCode,
          title: reminder.title,
          body: reminder.description ?? 'Reminder',
          scheduledDate: reminder.reminderTime,
          payload: reminder.id,
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error scheduling reminder: $e');
    }
  }

  Future<void> _cancelReminderNotification(String id) async {
    try {
      await NotificationService().cancelNotification(id.hashCode);
    } catch (e) {
      if (kDebugMode) print('Error canceling reminder: $e');
    }
  }

  /// Create a new reminder
  Future<void> createReminder({
    required String title,
    required DateTime reminderTime,
    String? description,
    String? category,
    int priority = 3,
  }) async {
    try {
      final reminder = ReminderModel(
        id: const Uuid().v4(),
        title: title,
        description: description,
        reminderTime: reminderTime,
        isEnabled: true,
        category: category,
        priority: priority.clamp(1, 5),
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _storageService.saveReminder(reminder);
      await _scheduleReminderNotification(reminder);
      _reminders.add(reminder);
      _reminders.sort((a, b) => b.priority.compareTo(a.priority));
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to create reminder';
      notifyListeners();
    }
  }

  /// Update an existing reminder
  Future<void> updateReminder({
    required String id,
    required String title,
    required DateTime reminderTime,
    String? description,
    String? category,
    int priority = 3,
  }) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final updatedReminder = _reminders[index].copyWith(
          title: title,
          reminderTime: reminderTime,
          description: description,
          category: category,
          priority: priority.clamp(1, 5),
          updatedAt: DateTime.now(),
        );
        await _cancelReminderNotification(id);
        await _storageService.saveReminder(updatedReminder);
        await _scheduleReminderNotification(updatedReminder);
        _reminders[index] = updatedReminder;
        _reminders.sort((a, b) => b.priority.compareTo(a.priority));
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to update reminder';
    }
    notifyListeners();
  }

  /// Delete a reminder
  Future<void> deleteReminder(String id) async {
    try {
      await _cancelReminderNotification(id);
      await _storageService.deleteReminder(id);
      _reminders.removeWhere((r) => r.id == id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete reminder';
    }
    notifyListeners();
  }

  /// Toggle reminder enabled status
  Future<void> toggleReminder(String id) async {
    try {
      final index = _reminders.indexWhere((r) => r.id == id);
      if (index != -1) {
        final updatedReminder = _reminders[index].copyWith(
          isEnabled: !_reminders[index].isEnabled,
          updatedAt: DateTime.now(),
        );
        await _cancelReminderNotification(id);
        if (updatedReminder.isEnabled) {
          await _scheduleReminderNotification(updatedReminder);
        }
        await _storageService.saveReminder(updatedReminder);
        _reminders[index] = updatedReminder;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to toggle reminder';
    }
    notifyListeners();
  }

  /// Get reminder by ID
  ReminderModel? getReminderById(String id) {
    try {
      return _reminders.firstWhere((r) => r.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get reminders by category
  List<ReminderModel> getRemindersByCategory(String category) {
    return _reminders.where((r) => r.category == category).toList();
  }

  /// Get reminders by priority
  List<ReminderModel> getRemindersByPriority(int priority) {
    return _reminders.where((r) => r.priority == priority).toList();
  }

  /// Schedule notifications for reminders
  Future<void> scheduleNotifications() async {
    for (var reminder in enabledReminders) {
      await _scheduleReminderNotification(reminder);
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
