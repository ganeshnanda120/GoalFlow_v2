/// Entry point of the GoalFlow application.
/// Initializes Hive and sets up the app with Provider state management.

import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'models/user_model.dart';
import 'models/alarm_model.dart';
import 'models/reminder_model.dart';
import 'models/note_model.dart';
import 'models/daily_note_model.dart';
import 'models/challenge_model.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'providers/alarm_provider.dart';
import 'providers/reminder_provider.dart';
import 'providers/notes_provider.dart';
import 'providers/daily_notes_provider.dart';
import 'providers/challenge_provider.dart';
import 'services/notification_service.dart';
import 'services/local_storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize Hive
  await Hive.initFlutter();

  // Register Hive adapters for models
  Hive.registerAdapter(UserModelAdapter());
  Hive.registerAdapter(AlarmModelAdapter());
  Hive.registerAdapter(ReminderModelAdapter());
  Hive.registerAdapter(NoteModelAdapter());
  Hive.registerAdapter(DailyNoteModelAdapter());
  Hive.registerAdapter(ChallengeModelAdapter());

  // Initialize local storage
  final storageService = LocalStorageService();
  await storageService.init();

  // Initialize notification service
  final notificationService = NotificationService();
  await notificationService.init();

  runApp(
    MultiProvider(
      providers: [
        // Services
        Provider<LocalStorageService>(create: (_) => storageService),
        Provider<NotificationService>(create: (_) => notificationService),

        // Providers
        ChangeNotifierProvider<ThemeProvider>(
          create: (_) => ThemeProvider(),
        ),
        ChangeNotifierProvider<AuthProvider>(
          create: (context) => AuthProvider(storageService),
        ),
        ChangeNotifierProvider<AlarmProvider>(
          create: (context) => AlarmProvider(storageService),
        ),
        ChangeNotifierProvider<ReminderProvider>(
          create: (context) => ReminderProvider(storageService),
        ),
        ChangeNotifierProvider<NotesProvider>(
          create: (context) => NotesProvider(storageService),
        ),
        ChangeNotifierProvider<DailyNotesProvider>(
          create: (context) => DailyNotesProvider(storageService),
        ),
        ChangeNotifierProvider<ChallengeProvider>(
          create: (context) => ChallengeProvider(storageService),
        ),
      ],
      child: const GoalFlowApp(),
    ),
  );
}