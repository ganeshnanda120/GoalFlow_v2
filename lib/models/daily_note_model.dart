/// Daily Note data model for GoalFlow.
/// Represents a journal entry for a specific day stored in Hive.

import 'package:hive/hive.dart';

part 'daily_note_model.g.dart';

@HiveType(typeId: 4)
class DailyNoteModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final DateTime date;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final String? mood; // e.g., 'happy', 'sad', 'anxious', 'neutral'

  @HiveField(4)
  final List<String>? gratitudeItems;

  @HiveField(5)
  final List<String>? goals;

  @HiveField(6)
  final int? energyLevel; // 1-5

  @HiveField(7)
  final String? notes;

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final DateTime updatedAt;

  DailyNoteModel({
    required this.id,
    required this.date,
    required this.content,
    this.mood,
    this.gratitudeItems,
    this.goals,
    this.energyLevel,
    this.notes,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a copy of this model with modified fields
  DailyNoteModel copyWith({
    String? id,
    DateTime? date,
    String? content,
    String? mood,
    List<String>? gratitudeItems,
    List<String>? goals,
    int? energyLevel,
    String? notes,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return DailyNoteModel(
      id: id ?? this.id,
      date: date ?? this.date,
      content: content ?? this.content,
      mood: mood ?? this.mood,
      gratitudeItems: gratitudeItems ?? this.gratitudeItems,
      goals: goals ?? this.goals,
      energyLevel: energyLevel ?? this.energyLevel,
      notes: notes ?? this.notes,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'DailyNoteModel(id: $id, date: $date, mood: $mood, energyLevel: $energyLevel)';
}
