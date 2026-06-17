/// Main app widget for GoalFlow.
/// Configures theme, routes, and sets up the root navigation structure.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'config/theme.dart';
import 'config/routes.dart';
import 'providers/auth_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/auth/profile_setup_screen.dart';
import 'screens/main_shell.dart';

class GoalFlowApp extends StatelessWidget {
  const GoalFlowApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Consumer2<ThemeProvider, AuthProvider>(
      builder: (context, themeProvider, authProvider, _) {
        // Determine which screen to show
        Widget homeScreen;
        
        if (!authProvider.isAuthenticated) {
          // No profile set up yet - show setup screen
          homeScreen = const ProfileSetupScreen();
        } else {
          // Returning user - show main app
          homeScreen = const MainShell();
        }

        return MaterialApp(
          title: 'GoalFlow',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: themeProvider.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: homeScreen,
          routes: AppRoutes.routes,
          onGenerateRoute: AppRoutes.onGenerateRoute,
        );
      },
    );
  }
}
