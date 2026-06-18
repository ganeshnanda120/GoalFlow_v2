/// Challenge data model for GoalFlow.
/// Represents a challenge with progress tracking stored in Hive.

import 'package:hive/hive.dart';

part 'challenge_model.g.dart';

@HiveType(typeId: 5)
class ChallengeModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String? description;

  @HiveField(3)
  final String? category; // e.g., 'health', 'fitness', 'learning'

  @HiveField(4)
  final DateTime startDate;

  @HiveField(5)
  final DateTime? endDate;

  @HiveField(6)
  final int durationDays; // Target number of days

  @HiveField(7)
  final int completedDays; // Number of days completed

  @HiveField(8)
  final int currentStreak; // Current consecutive days

  @HiveField(9)
  final int longestStreak; // Longest streak achieved

  @HiveField(10)
  final bool isCompleted;

  @HiveField(11)
  final List<DateTime>? completionDates; // Dates when challenge was completed

  @HiveField(12)
  final DateTime createdAt;

  @HiveField(13)
  final DateTime updatedAt;

  @HiveField(14)
  final String status; // 'active', 'completed', 'failed', 'canceled', 'waiting_decision'

  @HiveField(15)
  final List<String> dayStatuses; // 'pending', 'completed', 'lost'

  @HiveField(16)
  final DateTime? lastCheckInDate;

  @HiveField(17)
  final Map<String, String>? dayExperiences;

  ChallengeModel({
    required this.id,
    required this.title,
    this.description,
    this.category,
    required this.startDate,
    this.endDate,
    required this.durationDays,
    this.completedDays = 0,
    this.currentStreak = 0,
    this.longestStreak = 0,
    this.isCompleted = false,
    this.completionDates,
    required this.createdAt,
    required this.updatedAt,
    this.status = 'active',
    this.dayStatuses = const [],
    this.lastCheckInDate,
    this.dayExperiences = const {},
  });

  /// Calculate progress percentage based on completed days
  double get progressPercentage {
    if (durationDays <= 0) return 0;
    // Count 'completed' in dayStatuses
    final completedCount = dayStatuses.where((s) => s == 'completed').length;
    return (completedCount / durationDays * 100).clamp(0, 100);
  }

  /// Check if challenge is active
  bool get isActive => status == 'active' || status == 'waiting_decision';

  /// Creates a copy of this model with modified fields
  ChallengeModel copyWith({
    String? id,
    String? title,
    String? description,
    String? category,
    DateTime? startDate,
    DateTime? endDate,
    int? durationDays,
    int? completedDays,
    int? currentStreak,
    int? longestStreak,
    bool? isCompleted,
    List<DateTime>? completionDates,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? status,
    List<String>? dayStatuses,
    DateTime? lastCheckInDate,
    Map<String, String>? dayExperiences,
  }) {
    return ChallengeModel(
      id: id ?? this.id,
      title: title ?? this.title,
      description: description ?? this.description,
      category: category ?? this.category,
      startDate: startDate ?? this.startDate,
      endDate: endDate ?? this.endDate,
      durationDays: durationDays ?? this.durationDays,
      completedDays: completedDays ?? this.completedDays,
      currentStreak: currentStreak ?? this.currentStreak,
      longestStreak: longestStreak ?? this.longestStreak,
      isCompleted: isCompleted ?? this.isCompleted,
      completionDates: completionDates ?? this.completionDates,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      status: status ?? this.status,
      dayStatuses: dayStatuses ?? this.dayStatuses,
      lastCheckInDate: lastCheckInDate ?? this.lastCheckInDate,
      dayExperiences: dayExperiences ?? this.dayExperiences,
    );
  }

  @override
  String toString() => 'ChallengeModel(id: $id, title: $title, status: $status, progress: ${progressPercentage.toStringAsFixed(1)}%)';
}
