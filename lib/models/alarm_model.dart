/// Alarm data model for GoalFlow.
/// Represents an alarm with time and configuration stored in Hive.

import 'package:hive/hive.dart';

part 'alarm_model.g.dart';

@HiveType(typeId: 1)
class AlarmModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final DateTime time;

  @HiveField(4)
  final bool isEnabled;

  @HiveField(5)
  final List<int>? repeatDays; // 0-6 for Mon-Sun

  @HiveField(6)
  final String? soundUri;

  @HiveField(7)
  final DateTime createdAt;

  @HiveField(8)
  final DateTime updatedAt;

  AlarmModel({
    required this.id,
    required this.title,
    this.description,
    required this.time,
    this.isEnabled = true,
    this.repeatDays,
    this.soundUri,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a copy of this model with modified fields
  AlarmModel copyWith({
    String? id,
    String? title,
    String? description,
    DateTime? time,
    bool? isEnabled,
    List<int>? repeatDays,
    String? soundUri,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return AlarmModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      time: time ?? this.time,
      isEnabled: isEnabled ?? this.isEnabled,
      repeatDays: repeatDays ?? this.repeatDays,
      soundUri: soundUri ?? this.soundUri,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'AlarmModel(id: $id, title: $title, time: $time, enabled: $isEnabled)';
}
