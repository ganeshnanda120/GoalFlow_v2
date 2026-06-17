/// Local storage service using Hive.
/// Provides a wrapper for all local database operations.

import 'package:hive_flutter/hive_flutter.dart';

import '../models/user_model.dart';
import '../models/alarm_model.dart';
import '../models/reminder_model.dart';
import '../models/note_model.dart';
import '../models/daily_note_model.dart';
import '../models/challenge_model.dart';

class LocalStorageService {
  static final LocalStorageService _instance = LocalStorageService._internal();
  late Box<UserModel> _userBox;
  late Box<AlarmModel> _alarmBox;
  late Box<ReminderModel> _reminderBox;
  late Box<NoteModel> _noteBox;
  late Box<DailyNoteModel> _dailyNoteBox;
  late Box<ChallengeModel> _challengeBox;

  factory LocalStorageService() {
    return _instance;
  }

  LocalStorageService._internal();

  // Getters
  Box<UserModel> get userBox => _userBox;
  Box<AlarmModel> get alarmBox => _alarmBox;
  Box<ReminderModel> get reminderBox => _reminderBox;
  Box<NoteModel> get noteBox => _noteBox;
  Box<DailyNoteModel> get dailyNoteBox => _dailyNoteBox;
  Box<ChallengeModel> get challengeBox => _challengeBox;

  /// Initialize all Hive boxes
  Future<void> init() async {
    _userBox = await Hive.openBox<UserModel>('users');
    _alarmBox = await Hive.openBox<AlarmModel>('alarms');
    _reminderBox = await Hive.openBox<ReminderModel>('reminders');
    _noteBox = await Hive.openBox<NoteModel>('notes');
    _dailyNoteBox = await Hive.openBox<DailyNoteModel>('daily_notes');
    _challengeBox = await Hive.openBox<ChallengeModel>('challenges');
  }

  // ============ USER OPERATIONS ============

  /// Save user data
  Future<void> saveUser(UserModel user) async {
    await _userBox.put(user.uid, user);
  }

  /// Get user by UID
  UserModel? getUser(String uid) {
    return _userBox.get(uid);
  }

  /// Delete user
  Future<void> deleteUser(String uid) async {
    await _userBox.delete(uid);
  }

  /// Clear all users
  Future<void> clearAllUsers() async {
    await _userBox.clear();
  }

  // ============ ALARM OPERATIONS ============

  /// Save alarm
  Future<void> saveAlarm(AlarmModel alarm) async {
    await _alarmBox.put(alarm.id, alarm);
  }

  /// Get all alarms
  List<AlarmModel> getAllAlarms() {
    return _alarmBox.values.toList();
  }

  /// Get alarm by ID
  AlarmModel? getAlarm(String id) {
    return _alarmBox.get(id);
  }

  /// Delete alarm
  Future<void> deleteAlarm(String id) async {
    await _alarmBox.delete(id);
  }

  /// Delete all alarms
  Future<void> deleteAllAlarms() async {
    await _alarmBox.clear();
  }

  // ============ REMINDER OPERATIONS ============

  /// Save reminder
  Future<void> saveReminder(ReminderModel reminder) async {
    await _reminderBox.put(reminder.id, reminder);
  }

  /// Get all reminders
  List<ReminderModel> getAllReminders() {
    return _reminderBox.values.toList();
  }

  /// Get reminder by ID
  ReminderModel? getReminder(String id) {
    return _reminderBox.get(id);
  }

  /// Get reminders by category
  List<ReminderModel> getRemindersByCategory(String category) {
    return _reminderBox.values
        .where((reminder) => reminder.category == category)
        .toList();
  }

  /// Delete reminder
  Future<void> deleteReminder(String id) async {
    await _reminderBox.delete(id);
  }

  /// Delete all reminders
  Future<void> deleteAllReminders() async {
    await _reminderBox.clear();
  }

  // ============ NOTE OPERATIONS ============

  /// Save note
  Future<void> saveNote(NoteModel note) async {
    await _noteBox.put(note.id, note);
  }

  /// Get all notes
  List<NoteModel> getAllNotes() {
    return _noteBox.values.toList();
  }

  /// Get active notes (not archived)
  List<NoteModel> getActiveNotes() {
    return _noteBox.values.where((note) => !note.isArchived).toList();
  }

  /// Get archived notes
  List<NoteModel> getArchivedNotes() {
    return _noteBox.values.where((note) => note.isArchived).toList();
  }

  /// Get pinned notes
  List<NoteModel> getPinnedNotes() {
    return _noteBox.values.where((note) => note.isPinned && !note.isArchived).toList();
  }

  /// Get note by ID
  NoteModel? getNote(String id) {
    return _noteBox.get(id);
  }

  /// Get notes by category
  List<NoteModel> getNotesByCategory(String category) {
    return _noteBox.values
        .where((note) => note.category == category && !note.isArchived)
        .toList();
  }

  /// Delete note
  Future<void> deleteNote(String id) async {
    await _noteBox.delete(id);
  }

  /// Delete all notes
  Future<void> deleteAllNotes() async {
    await _noteBox.clear();
  }

  // ============ DAILY NOTE OPERATIONS ============

  /// Save daily note
  Future<void> saveDailyNote(DailyNoteModel dailyNote) async {
    await _dailyNoteBox.put(dailyNote.id, dailyNote);
  }

  /// Get all daily notes
  List<DailyNoteModel> getAllDailyNotes() {
    return _dailyNoteBox.values.toList();
  }

  /// Get daily note by ID
  DailyNoteModel? getDailyNote(String id) {
    return _dailyNoteBox.get(id);
  }

  /// Get daily note by date
  DailyNoteModel? getDailyNoteByDate(DateTime date) {
    final dateStr = '${date.year}-${date.month}-${date.day}';
    for (var note in _dailyNoteBox.values) {
      final noteDateStr = '${note.date.year}-${note.date.month}-${note.date.day}';
      if (noteDateStr == dateStr) {
        return note;
      }
    }
    return null;
  }

  /// Delete daily note
  Future<void> deleteDailyNote(String id) async {
    await _dailyNoteBox.delete(id);
  }

  /// Delete all daily notes
  Future<void> deleteAllDailyNotes() async {
    await _dailyNoteBox.clear();
  }

  // ============ CHALLENGE OPERATIONS ============

  /// Save challenge
  Future<void> saveChallenge(ChallengeModel challenge) async {
    await _challengeBox.put(challenge.id, challenge);
  }

  /// Get all challenges
  List<ChallengeModel> getAllChallenges() {
    return _challengeBox.values.toList();
  }

  /// Get active challenges
  List<ChallengeModel> getActiveChallenges() {
    return _challengeBox.values
        .where((challenge) => challenge.isActive)
        .toList();
  }

  /// Get completed challenges
  List<ChallengeModel> getCompletedChallenges() {
    return _challengeBox.values.where((challenge) => challenge.isCompleted).toList();
  }

  /// Get challenge by ID
  ChallengeModel? getChallenge(String id) {
    return _challengeBox.get(id);
  }

  /// Get challenges by category
  List<ChallengeModel> getChallengesByCategory(String category) {
    return _challengeBox.values
        .where((challenge) => challenge.category == category)
        .toList();
  }

  /// Delete challenge
  Future<void> deleteChallenge(String id) async {
    await _challengeBox.delete(id);
  }

  /// Delete all challenges
  Future<void> deleteAllChallenges() async {
    await _challengeBox.clear();
  }

  /// Clear all data
  Future<void> clearAllData() async {
    await _userBox.clear();
    await _alarmBox.clear();
    await _reminderBox.clear();
    await _noteBox.clear();
    await _dailyNoteBox.clear();
    await _challengeBox.clear();
  }
}
