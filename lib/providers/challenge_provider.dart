import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:uuid/uuid.dart';

import '../models/challenge_model.dart';
import '../services/local_storage_service.dart';

class ChallengeProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  List<ChallengeModel> _challenges = [];
  bool _isLoading = false;
  String? _errorMessage;

  ChallengeProvider(this._storageService) {
    _loadChallenges();
    _checkAllMissedDays();
  }

  // Getters
  List<ChallengeModel> get challenges => _challenges;
  List<ChallengeModel> get activeChallenges =>
      _challenges.where((c) => c.isActive).toList();
  List<ChallengeModel> get completedChallenges =>
      _challenges.where((c) => c.status == 'completed').toList();
  List<ChallengeModel> get historicalChallenges =>
      _challenges.where((c) => c.status == 'completed' || c.status == 'failed' || c.status == 'canceled').toList();
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get totalChallenges => _challenges.length;
  int get completedChallengesCount => completedChallenges.length;
  double get completionRate =>
      totalChallenges == 0 ? 0 : (completedChallengesCount / totalChallenges);

  /// Load all challenges from storage
  void _loadChallenges() {
    _isLoading = true;
    notifyListeners();

    try {
      _challenges = _storageService.getAllChallenges();
      _challenges.sort((a, b) => b.startDate.compareTo(a.startDate));
    } catch (e) {
      _errorMessage = 'Failed to load challenges';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Helper to calculate 0-indexed day of the challenge
  int getChallengeDayIndex(ChallengeModel challenge) {
    final today = DateUtils.dateOnly(DateTime.now());
    final start = DateUtils.dateOnly(challenge.startDate);
    return today.difference(start).inDays;
  }

  /// Check all challenges for missed days and mark them as waiting decision
  void _checkAllMissedDays() {
    bool updatedAny = false;
    for (int i = 0; i < _challenges.length; i++) {
      final challenge = _challenges[i];
      if (challenge.status != 'active') continue;

      final currentDay = getChallengeDayIndex(challenge);
      if (currentDay <= 0) continue; // First day or not started yet

      // Check if there are any pending days before currentDay
      final checkLimit = currentDay < challenge.durationDays ? currentDay : challenge.durationDays;
      bool hasMissed = false;
      for (int day = 0; day < checkLimit; day++) {
        if (challenge.dayStatuses[day] == 'pending') {
          hasMissed = true;
          break;
        }
      }

      if (hasMissed) {
        final updatedChallenge = challenge.copyWith(
          status: 'waiting_decision',
          updatedAt: DateTime.now(),
        );
        _storageService.saveChallenge(updatedChallenge);
        _challenges[i] = updatedChallenge;
        updatedAny = true;
      }
    }
    if (updatedAny) {
      notifyListeners();
    }
  }

  /// Create a new challenge (duration: 1, 7, 15, 30 or custom, start today or tomorrow)
  Future<void> createChallenge({
    required String title,
    required int durationDays,
    required DateTime startDate,
    String? description,
    String? category,
  }) async {
    try {
      final endDate = startDate.add(Duration(days: durationDays - 1));
      
      // Initialize all days to 'pending'
      final dayStatuses = List<String>.generate(durationDays, (_) => 'pending');

      final challenge = ChallengeModel(
        id: const Uuid().v4(),
        title: title,
        description: description,
        category: category,
        startDate: startDate,
        endDate: endDate,
        durationDays: durationDays,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        status: 'active',
        dayStatuses: dayStatuses,
        completedDays: 0,
        currentStreak: 0,
        longestStreak: 0,
        completionDates: [],
      );

      await _storageService.saveChallenge(challenge);
      _challenges.add(challenge);
      _challenges.sort((a, b) => b.startDate.compareTo(a.startDate));
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to create challenge';
      notifyListeners();
    }
  }

  /// Mark today's challenge day as completed
  Future<void> markDayComplete(String id) async {
    try {
      final index = _challenges.indexWhere((c) => c.id == id);
      if (index != -1) {
        final challenge = _challenges[index];
        if (challenge.status != 'active') return;

        final dayIdx = getChallengeDayIndex(challenge);
        if (dayIdx < 0 || dayIdx >= challenge.durationDays) return;

        if (challenge.dayStatuses[dayIdx] == 'pending') {
          final updatedStatuses = List<String>.from(challenge.dayStatuses);
          updatedStatuses[dayIdx] = 'completed';

          final today = DateTime.now();
          final todayNormalized = DateUtils.dateOnly(today);
          final completionDates = List<DateTime>.from(challenge.completionDates ?? []);
          
          if (!completionDates.any((d) => DateUtils.dateOnly(d) == todayNormalized)) {
            completionDates.add(today);
          }

          final newCompletedDays = updatedStatuses.where((s) => s == 'completed').length;
          
          // Check if this was the last day
          bool isNowComplete = true;
          for (var status in updatedStatuses) {
            if (status == 'pending') {
              isNowComplete = false;
              break;
            }
          }

          // Calculate current & longest streak
          int currentStreak = challenge.currentStreak;
          if (dayIdx > 0 && updatedStatuses[dayIdx - 1] == 'completed') {
            currentStreak += 1;
          } else {
            currentStreak = 1;
          }
          final longestStreak = currentStreak > challenge.longestStreak ? currentStreak : challenge.longestStreak;

          final updatedChallenge = challenge.copyWith(
            dayStatuses: updatedStatuses,
            completedDays: newCompletedDays,
            currentStreak: currentStreak,
            longestStreak: longestStreak,
            completionDates: completionDates,
            isCompleted: isNowComplete,
            status: isNowComplete ? 'completed' : 'active',
            lastCheckInDate: today,
            updatedAt: DateTime.now(),
          );

          await _storageService.saveChallenge(updatedChallenge);
          _challenges[index] = updatedChallenge;
          _errorMessage = null;
          notifyListeners();
        }
      }
    } catch (e) {
      _errorMessage = 'Failed to mark day complete';
      notifyListeners();
    }
  }

  /// Continue with Lose: mark missed days as 'lost' and resume challenge
  Future<void> continueWithLose(String id) async {
    try {
      final index = _challenges.indexWhere((c) => c.id == id);
      if (index != -1) {
        final challenge = _challenges[index];
        final currentDay = getChallengeDayIndex(challenge);

        final updatedStatuses = List<String>.from(challenge.dayStatuses);
        final checkLimit = currentDay < challenge.durationDays ? currentDay : challenge.durationDays;
        
        for (int i = 0; i < checkLimit; i++) {
          if (updatedStatuses[i] == 'pending') {
            updatedStatuses[i] = 'lost';
          }
        }

        // Streak is reset on lose
        int currentStreak = 0;

        // Check if this fully completes the challenge (if currentDay is past duration and no pending days remain)
        bool isNowComplete = true;
        for (var status in updatedStatuses) {
          if (status == 'pending') {
            isNowComplete = false;
            break;
          }
        }

        final updatedChallenge = challenge.copyWith(
          dayStatuses: updatedStatuses,
          currentStreak: currentStreak,
          status: isNowComplete ? 'completed' : 'active',
          updatedAt: DateTime.now(),
        );

        await _storageService.saveChallenge(updatedChallenge);
        _challenges[index] = updatedChallenge;
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to apply recovery';
      notifyListeners();
    }
  }

  /// Cancel Challenge: stop challenge and store status as failed/canceled
  Future<void> cancelChallenge(String id) async {
    try {
      final index = _challenges.indexWhere((c) => c.id == id);
      if (index != -1) {
        final challenge = _challenges[index];
        final updatedChallenge = challenge.copyWith(
          status: 'canceled',
          updatedAt: DateTime.now(),
        );

        await _storageService.saveChallenge(updatedChallenge);
        _challenges[index] = updatedChallenge;
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to cancel challenge';
      notifyListeners();
    }
  }

  /// Delete a challenge
  Future<void> deleteChallenge(String id) async {
    try {
      await _storageService.deleteChallenge(id);
      _challenges.removeWhere((c) => c.id == id);
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete challenge';
    }
    notifyListeners();
  }

  /// Delete multiple challenges
  Future<void> deleteMultipleChallenges(List<String> ids) async {
    try {
      for (final id in ids) {
        await _storageService.deleteChallenge(id);
        _challenges.removeWhere((c) => c.id == id);
      }
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Failed to delete selected challenges';
    }
    notifyListeners();
  }

  /// Edit a challenge (updates name, description, duration days, dayStatuses, and endDate)
  Future<void> editChallenge(
    String id, {
    required String title,
    required int durationDays,
    String? description,
  }) async {
    try {
      final index = _challenges.indexWhere((c) => c.id == id);
      if (index != -1) {
        final challenge = _challenges[index];
        
        // Adjust dayStatuses based on durationDays changes
        List<String> updatedStatuses = List<String>.from(challenge.dayStatuses);
        if (durationDays > challenge.durationDays) {
          // Append 'pending' for extra days
          updatedStatuses.addAll(
            List<String>.generate(durationDays - challenge.durationDays, (_) => 'pending'),
          );
        } else if (durationDays < challenge.durationDays) {
          // Truncate dayStatuses
          updatedStatuses = updatedStatuses.sublist(0, durationDays);
        }

        final newEndDate = challenge.startDate.add(Duration(days: durationDays - 1));
        
        // Recalculate completedDays based on new status list
        final completedDays = updatedStatuses.where((s) => s == 'completed').length;
        
        // Check completion state
        bool isNowComplete = true;
        for (var status in updatedStatuses) {
          if (status == 'pending') {
            isNowComplete = false;
            break;
          }
        }

        final updatedChallenge = challenge.copyWith(
          title: title,
          description: description,
          durationDays: durationDays,
          dayStatuses: updatedStatuses,
          endDate: newEndDate,
          completedDays: completedDays,
          isCompleted: isNowComplete,
          status: isNowComplete ? 'completed' : (challenge.status == 'completed' ? 'active' : challenge.status),
          updatedAt: DateTime.now(),
        );

        await _storageService.saveChallenge(updatedChallenge);
        _challenges[index] = updatedChallenge;
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to edit challenge';
      notifyListeners();
    }
  }

  /// Add or update an experience for a specific day of a challenge
  Future<void> addOrUpdateExperience(
    String challengeId,
    String dayKey,
    String experience, {
    String? existingUniqueKey,
  }) async {
    try {
      final index = _challenges.indexWhere((c) => c.id == challengeId);
      if (index != -1) {
        final challenge = _challenges[index];
        final updatedExperiences = Map<String, String>.from(challenge.dayExperiences ?? {});
        
        if (existingUniqueKey != null) {
          updatedExperiences[existingUniqueKey] = experience;
        } else {
          final uniqueKey = "${dayKey}_${DateTime.now().millisecondsSinceEpoch}";
          updatedExperiences[uniqueKey] = experience;
        }

        final updatedChallenge = challenge.copyWith(
          dayExperiences: updatedExperiences,
          updatedAt: DateTime.now(),
        );

        await _storageService.saveChallenge(updatedChallenge);
        _challenges[index] = updatedChallenge;
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to save experience';
      notifyListeners();
    }
  }

  /// Delete one or more experiences from a challenge
  Future<void> deleteExperiences(
    String challengeId,
    List<String> dayKeys,
  ) async {
    try {
      final index = _challenges.indexWhere((c) => c.id == challengeId);
      if (index != -1) {
        final challenge = _challenges[index];
        final updatedExperiences = Map<String, String>.from(challenge.dayExperiences ?? {});
        for (final key in dayKeys) {
          updatedExperiences.remove(key);
        }

        final updatedChallenge = challenge.copyWith(
          dayExperiences: updatedExperiences,
          updatedAt: DateTime.now(),
        );

        await _storageService.saveChallenge(updatedChallenge);
        _challenges[index] = updatedChallenge;
        _errorMessage = null;
        notifyListeners();
      }
    } catch (e) {
      _errorMessage = 'Failed to delete experience(s)';
      notifyListeners();
    }
  }

  /// Get challenge by ID
  ChallengeModel? getChallengeById(String id) {
    try {
      return _challenges.firstWhere((c) => c.id == id);
    } catch (e) {
      return null;
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
