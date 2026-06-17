/// Named routes configuration for GoalFlow.
/// Defines all named routes used throughout the application for navigation.

import 'package:flutter/material.dart';

import '../screens/auth/profile_setup_screen.dart';
import '../screens/main_shell.dart';
import '../screens/home/home_screen.dart';
import '../screens/home/alarm_screen.dart';
import '../screens/home/reminder_screen.dart';
import '../screens/home/notes_screen.dart';
import '../screens/home/note_detail_screen.dart';
import '../screens/home/note_edit_screen.dart';
import '../screens/home/stopwatch_screen.dart';
import '../screens/home/progress_screen.dart';
import '../screens/daily_notes/daily_notes_screen.dart';
import '../screens/challenges/challenges_screen.dart';
import '../screens/challenges/challenge_detail_screen.dart';
import '../screens/profile/profile_screen.dart';
import '../screens/profile/about_screen.dart';

class AppRoutes {
  // Route names
  static const String welcome = '/welcome';
  static const String profileSetup = '/profile-setup';
  static const String mainShell = '/main-shell';
  static const String home = '/home';
  static const String alarms = '/alarms';
  static const String reminders = '/reminders';
  static const String notes = '/notes';
  static const String noteDetail = '/note-detail';
  static const String noteEdit = '/note-edit';
  static const String stopwatch = '/stopwatch';
  static const String progress = '/progress';
  static const String dailyNotes = '/daily-notes';
  static const String challenges = '/challenges';
  static const String challengeDetail = '/challenge-detail';
  static const String profile = '/profile';
  static const String about = '/about';

  /// Static named routes mapping
  static Map<String, WidgetBuilder> get routes => {
    welcome: (context) => const ProfileSetupScreen(),
    profileSetup: (context) => const ProfileSetupScreen(),
    mainShell: (context) => const MainShell(),
    home: (context) => const HomeScreen(),
    alarms: (context) => const AlarmScreen(),
    reminders: (context) => const ReminderScreen(),
    notes: (context) => const NotesScreen(),
    stopwatch: (context) => const StopwatchScreen(),
    progress: (context) => const ProgressScreen(),
    dailyNotes: (context) => const DailyNotesScreen(),
    challenges: (context) => const ChallengesScreen(),
    profile: (context) => const ProfileScreen(),
    about: (context) => const AboutScreen(),
  };

  /// Dynamic route generation with arguments
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case noteDetail:
        final args = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (context) => NoteDetailScreen(noteId: args ?? ''),
        );
      case noteEdit:
        final args = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (context) => NoteEditScreen(noteId: args ?? ''),
        );
      case challengeDetail:
        final args = settings.arguments as String?;
        return MaterialPageRoute(
          builder: (context) => ChallengeDetailScreen(challengeId: args ?? ''),
        );
      default:
        return MaterialPageRoute(
          builder: (context) => const Scaffold(
            body: Center(child: Text('Route not found')),
          ),
        );
    }
  }
}
