/// Reminder data model for GoalFlow.
/// Represents a reminder with notification configuration stored in Hive.

import 'package:hive/hive.dart';

part 'reminder_model.g.dart';

@HiveType(typeId: 2)
class ReminderModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final DateTime reminderTime;

  @HiveField(4)
  final bool isEnabled;

  @HiveField(5)
  final String? category; // e.g., 'work', 'personal', 'health'

  @HiveField(6)
  final int priority; // 1 (low) - 5 (high)

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final DateTime updatedAt;

  ReminderModel({
    required this.id,
    required this.title,
    this.description,
    required this.reminderTime,
    this.isEnabled = true,
    this.category,
    this.priority = 3,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a copy of this model with modified fields
  ReminderModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? reminderTime,
    bool? isEnabled,
    String? category,
    int? priority,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return ReminderModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      reminderTime: reminderTime ?? this.reminderTime,
      isEnabled: isEnabled ?? this.isEnabled,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'ReminderModel(id: $id, title: $title, time: $reminderTime, priority: $priority)';
}
