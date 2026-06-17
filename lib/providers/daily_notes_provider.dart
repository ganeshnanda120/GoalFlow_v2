/// Daily Notes provider for managing journal entries.
/// Handles CRUD operations for daily notes stored in Hive.

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/daily_note_model.dart';
import '../services/local_storage_service.dart';

class DailyNotesProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  List<DailyNoteModel> _dailyNotes = [];
  bool _isLoading = false;
  String? _errorMessage;

  DailyNotesProvider(this._storageService) {
    _loadDailyNotes();
  }

  // Getters
  List<DailyNoteModel> get dailyNotes => _dailyNotes;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all daily notes from storage
  void _loadDailyNotes() {
    _isLoading = true;
    notifyListeners();

    try {
      _dailyNotes = _storageService.getAllDailyNotes();
      _dailyNotes.sort((a, b) => b.date.compareTo(a.date));
    } catch (e) {
      _errorMessage = 'Failed to load daily notes';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Create a new daily note
  Future<void> createDailyNote({
    required DateTime date,
    required String content,
    String? mood,
    List<String>? gratitudeItems,
    List<String>? goals,
    int? energyLevel,
    String? notes,
  }) async {
    try {
      final dailyNote = DailyNoteModel(
        id: const Uuid().v4(),
        date: date,
        content: content,
        mood: mood,
        gratitudeItems: gratitudeItems,
        goals: goals,
        energyLevel: energyLevel?.clamp(1, 5),
        notes: notes,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _storageService.saveDailyNote(dailyNote);
      _dailyNotes.add(dailyNote);
      _dailyNotes.sort((a, b) => b.date.compareTo(a.date));
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to create daily note';
      notifyListeners();
    }
  }

  /// Update an existing daily note
  Future<void> updateDailyNote({
    required String id,
    required DateTime date,
    required String content,
    String? mood,
    List<String>? gratitudeItems,
    List<String>? goals,
    int? energyLevel,
    String? notes,
  }) async {
    try {
      final index = _dailyNotes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final updatedNote = _dailyNotes[index].copyWith(
          date: date,
          content: content,
          mood: mood,
          gratitudeItems: gratitudeItems,
          goals: goals,
          energyLevel: energyLevel?.clamp(1, 5),
          notes: notes,
          updatedAt: DateTime.now(),
        );
        await _storageService.saveDailyNote(updatedNote);
        _dailyNotes[index] = updatedNote;
        _dailyNotes.sort((a, b) => b.date.compareTo(a.date));
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to update daily note';
    }
    notifyListeners();
  }

  /// Delete a daily note
  Future<void> deleteDailyNote(String id) async {
    try {
      await _storageService.deleteDailyNote(id);
      _dailyNotes.removeWhere((n) => n.id == id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete daily note';
    }
    notifyListeners();
  }

  /// Get daily note by ID
  DailyNoteModel? getDailyNoteById(String id) {
    try {
      return _dailyNotes.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get daily note for a specific date
  DailyNoteModel? getDailyNoteByDate(DateTime date) {
    try {
      return _storageService.getDailyNoteByDate(date);
    } catch (e) {
      return null;
    }
  }

  /// Check if entry exists for today
  bool hasEntryForToday() {
    final today = DateTime.now();
    return getDailyNoteByDate(today) != null;
  }

  /// Get notes from the last N days
  List<DailyNoteModel> getNotesFromLastDays(int days) {
    final now = DateTime.now();
    final targetDate = now.subtract(Duration(days: days));
    return _dailyNotes.where((n) => n.date.isAfter(targetDate)).toList();
  }

  /// Get average mood for last N days
  String? getAverageMood(int days) {
    final notes = getNotesFromLastDays(days);
    if (notes.isEmpty) return null;
    // This is a simplified version - implement mood aggregation as needed
    return notes.first.mood;
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
