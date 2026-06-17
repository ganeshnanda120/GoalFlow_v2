/// Notes provider for managing regular notes.
/// Handles CRUD operations for notes stored in Hive.

import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../models/note_model.dart';
import '../services/local_storage_service.dart';

class NotesProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  List<NoteModel> _notes = [];
  bool _isLoading = false;
  String? _errorMessage;

  NotesProvider(this._storageService) {
    _loadNotes();
  }

  // Getters
  List<NoteModel> get notes => _notes;
  List<NoteModel> get activeNotes => _notes.where((n) => !n.isArchived).toList();
  List<NoteModel> get archivedNotes => _notes.where((n) => n.isArchived).toList();
  List<NoteModel> get pinnedNotes => _notes.where((n) => n.isPinned && !n.isArchived).toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Load all notes from storage
  void _loadNotes() {
    _isLoading = true;
    notifyListeners();

    try {
      _notes = _storageService.getAllNotes();
      _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } catch (e) {
      _errorMessage = 'Failed to load notes';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Create a new note
  Future<void> createNote({
    required String title,
    required String content,
    String? category,
    List<String>? tags,
    String? backgroundColor,
  }) async {
    try {
      final note = NoteModel(
        id: const Uuid().v4(),
        title: title,
        content: content,
        category: category,
        tags: tags,
        isArchived: false,
        isPinned: false,
        backgroundColor: backgroundColor,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      await _storageService.saveNote(note);
      _notes.add(note);
      _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to create note';
      notifyListeners();
    }
  }

  /// Update an existing note
  Future<void> updateNote({
    required String id,
    required String title,
    required String content,
    String? category,
    List<String>? tags,
    String? backgroundColor,
  }) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final updatedNote = _notes[index].copyWith(
          title: title,
          content: content,
          category: category,
          tags: tags,
          backgroundColor: backgroundColor,
          updatedAt: DateTime.now(),
        );
        await _storageService.saveNote(updatedNote);
        _notes[index] = updatedNote;
        _notes.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to update note';
    }
    notifyListeners();
  }

  /// Delete a note
  Future<void> deleteNote(String id) async {
    try {
      await _storageService.deleteNote(id);
      _notes.removeWhere((n) => n.id == id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete note';
    }
    notifyListeners();
  }

  /// Archive a note
  Future<void> archiveNote(String id) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final updatedNote = _notes[index].copyWith(
          isArchived: true,
          updatedAt: DateTime.now(),
        );
        await _storageService.saveNote(updatedNote);
        _notes[index] = updatedNote;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to archive note';
    }
    notifyListeners();
  }

  /// Unarchive a note
  Future<void> unarchiveNote(String id) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final updatedNote = _notes[index].copyWith(
          isArchived: false,
          updatedAt: DateTime.now(),
        );
        await _storageService.saveNote(updatedNote);
        _notes[index] = updatedNote;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to unarchive note';
    }
    notifyListeners();
  }

  /// Toggle pin status
  Future<void> togglePinNote(String id) async {
    try {
      final index = _notes.indexWhere((n) => n.id == id);
      if (index != -1) {
        final updatedNote = _notes[index].copyWith(
          isPinned: !_notes[index].isPinned,
          updatedAt: DateTime.now(),
        );
        await _storageService.saveNote(updatedNote);
        _notes[index] = updatedNote;
        _errorMessage = null;
      }
    } catch (e) {
      _errorMessage = 'Failed to toggle pin status';
    }
    notifyListeners();
  }

  /// Get note by ID
  NoteModel? getNoteById(String id) {
    try {
      return _notes.firstWhere((n) => n.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Get notes by category
  List<NoteModel> getNotesByCategory(String category) {
    return _notes.where((n) => n.category == category && !n.isArchived).toList();
  }

  /// Search notes by title or content
  List<NoteModel> searchNotes(String query) {
    final searchQuery = query.toLowerCase();
    return _notes
        .where((n) =>
            !n.isArchived &&
            (n.title.toLowerCase().contains(searchQuery) ||
                n.content.toLowerCase().contains(searchQuery)))
        .toList();
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
