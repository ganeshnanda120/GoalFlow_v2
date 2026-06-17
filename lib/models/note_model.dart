/// Note data model for GoalFlow.
/// Represents a note with content stored in Hive.

import 'package:hive/hive.dart';

part 'note_model.g.dart';

@HiveType(typeId: 3)
class NoteModel {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String title;

  @HiveField(2)
  final String content;

  @HiveField(3)
  final String? category; // e.g., 'work', 'personal', 'ideas'

  @HiveField(4)
  final List<String>? tags;

  @HiveField(5)
  final bool isArchived;

  @HiveField(6)
  final bool isPinned;

  @HiveField(7)
  final String? backgroundColor; // Hexadecimal color

  @HiveField(8)
  final DateTime createdAt;

  @HiveField(9)
  final DateTime updatedAt;

  NoteModel({
    required this.id,
    required this.title,
    required this.content,
    this.category,
    this.tags,
    this.isArchived = false,
    this.isPinned = false,
    this.backgroundColor,
    required this.createdAt,
    required this.updatedAt,
  });

  /// Creates a copy of this model with modified fields
  NoteModel copyWith({
    String? id,
    String? title,
    String? content,
    String? category,
    List<String>? tags,
    bool? isArchived,
    bool? isPinned,
    String? backgroundColor,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return NoteModel(
      id: id ?? this.id,
      title: title ?? this.title,
      content: content ?? this.content,
      category: category ?? this.category,
      tags: tags ?? this.tags,
      isArchived: isArchived ?? this.isArchived,
      isPinned: isPinned ?? this.isPinned,
      backgroundColor: backgroundColor ?? this.backgroundColor,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  String toString() => 'NoteModel(id: $id, title: $title, pinned: $isPinned, archived: $isArchived)';
}
