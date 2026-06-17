/// User data model for GoalFlow.
/// Represents a user's authentication and profile information stored in Hive.

import 'package:hive/hive.dart';

part 'user_model.g.dart';

@HiveType(typeId: 0)
class UserModel {
  @HiveField(0)
  final String uid;

  @HiveField(1)
  final String email;

  @HiveField(2)
  final String? displayName;

  @HiveField(3)
  final String? profileImagePath;

  @HiveField(4)
  final DateTime createdAt;

  @HiveField(5)
  final DateTime updatedAt;

  @HiveField(6)
  final bool hasSeenWelcome;

  @HiveField(7)
  final int? age;

  @HiveField(8)
  final String? gender;

  @HiveField(9)
  final String? hobbies;

  UserModel({
    required this.uid,
    required this.email,
    this.displayName,
    this.profileImagePath,
    required this.createdAt,
    required this.updatedAt,
    this.hasSeenWelcome = false,
    this.age,
    this.gender,
    this.hobbies,
  });

  /// Creates a copy of this model with modified fields
  UserModel copyWith({
    String? uid,
    String? email,
    String? displayName,
    String? profileImagePath,
    DateTime? createdAt,
    DateTime? updatedAt,
    bool? hasSeenWelcome,
    int? age,
    String? gender,
    String? hobbies,
  }) {
    return UserModel(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      profileImagePath: profileImagePath ?? this.profileImagePath,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      hasSeenWelcome: hasSeenWelcome ?? this.hasSeenWelcome,
      age: age ?? this.age,
      gender: gender ?? this.gender,
      hobbies: hobbies ?? this.hobbies,
    );
  }

  @override
  String toString() => 'UserModel(uid: $uid, email: $email, displayName: $displayName, age: $age, gender: $gender)';
}
