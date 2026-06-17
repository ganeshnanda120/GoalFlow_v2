/// Authentication provider for managing local profile state.
/// Handles loading and saving offline user profile details.

import 'package:flutter/foundation.dart';

import '../models/user_model.dart';
import '../services/local_storage_service.dart';

class AuthProvider extends ChangeNotifier {
  final LocalStorageService _storageService;
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  AuthProvider(this._storageService) {
    _loadUserData();
  }

  // Getters
  UserModel? get currentUser => _currentUser;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  
  // Authenticated means a profile exists in Hive
  bool get isAuthenticated => _currentUser != null;

  /// Load user data from local storage
  void _loadUserData() {
    _currentUser = _storageService.getUser('local_user');
  }

  /// Save new profile (Onboarding setup)
  Future<void> saveProfile({
    required String name,
    required int age,
    required String gender,
    String? hobbies,
    String? profileImagePath,
  }) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final user = UserModel(
        uid: 'local_user',
        email: 'local@goalflow.com',
        displayName: name,
        age: age,
        gender: gender,
        hobbies: hobbies,
        profileImagePath: profileImagePath,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
        hasSeenWelcome: true,
      );
      
      await _storageService.saveUser(user);
      _currentUser = user;
    } catch (e) {
      _errorMessage = 'Failed to save profile: ${e.toString()}';
    }

    _isLoading = false;
    notifyListeners();
  }

  /// Update existing user profile
  Future<void> updateProfile({
    String? displayName,
    int? age,
    String? gender,
    String? hobbies,
    String? profileImagePath,
    bool? hasSeenWelcome,
  }) async {
    if (_currentUser == null) return;

    try {
      _currentUser = _currentUser!.copyWith(
        displayName: displayName,
        age: age,
        gender: gender,
        hobbies: hobbies,
        profileImagePath: profileImagePath,
        hasSeenWelcome: hasSeenWelcome,
        updatedAt: DateTime.now(),
      );
      await _storageService.saveUser(_currentUser!);
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Failed to update profile: ${e.toString()}';
      notifyListeners();
    }
  }

  /// Clear error message
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
