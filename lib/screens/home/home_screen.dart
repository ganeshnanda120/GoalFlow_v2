/// Home screen - main dashboard with quick access to all features.
/// Displays alarm bar, 2x2 grid with Reminder, Notes, Alarm, and Stopwatch cards.

import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/auth_provider.dart';
import '../../providers/alarm_provider.dart';
import '../../config/routes.dart';
import '../../widgets/alarm_bar.dart';
import '../../widgets/alarm_history.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({Key? key}) : super(key: key);

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late String _greeting;
  late String _quote;

  static const List<String> _motivationalQuotes = [
    'Believe you can and you\'re halfway there.',
    'Your only limit is your mind.',
    'Make today count!',
    'Action is the foundational key to all success.',
    'Focus on your goals, not your obstacles.',
    'You are capable of doing amazing things.',
    'Dream big. Start small. Act now.',
    'Every step forward is progress.',
    'Success is the sum of small efforts repeated day in and day out.',
    'Don\'t count the days, make the days count.',
    'The secret of getting ahead is getting started.',
    'It always seems impossible until it is done.',
    'You shine brighter when you are focused.',
    'Your potential is endless.',
  ];

  @override
  void initState() {
    super.initState();
    _updateGreetingAndQuote();
  }

  void _updateGreetingAndQuote() {
    final hour = DateTime.now().hour;
    if (hour >= 5 && hour < 12) {
      _greeting = 'Good morning';
    } else if (hour >= 12 && hour < 17) {
      _greeting = 'Good afternoon';
    } else {
      _greeting = 'Good evening';
    }

    final random = Random();
    _quote = _motivationalQuotes[random.nextInt(_motivationalQuotes.length)];
  }

  void _showAlarmHistory() {
    final alarmProvider = Provider.of<AlarmProvider>(context, listen: false);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => AlarmHistory(
          alarms: alarmProvider.alarms,
          onDelete: (alarmId) {
            alarmProvider.deleteAlarm(alarmId);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('GoalFlow'),
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome message
              Consumer<AuthProvider>(
                builder: (context, authProvider, _) {
                  final name = authProvider.currentUser?.displayName ?? 'User';
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Hello, $name!',
                        style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '$_greeting! $_quote',
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: Theme.of(context).textTheme.bodyMedium?.color?.withOpacity(0.7),
                              fontStyle: FontStyle.italic,
                            ),
                      ),
                    ],
                  );
                },
              ),
              const SizedBox(height: 24),

              // Alarm Bar Section
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color:
                        Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  ),
                ),
                child: AlarmBar(
                  onViewHistory: _showAlarmHistory,
                ),
              ),

              const SizedBox(height: 24),

              // Quick Access Cards - 2x2 Grid
              Text(
                'Features',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 12),
              GridView.count(
                crossAxisCount: 2,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                mainAxisSpacing: 16,
                crossAxisSpacing: 16,
                children: [
                  _buildFeatureCard(
                    context,
                    Icons.alarm,
                    'Alarms',
                    AppRoutes.alarms,
                  ),
                  _buildFeatureCard(
                    context,
                    Icons.notifications,
                    'Reminders',
                    AppRoutes.reminders,
                  ),
                  _buildFeatureCard(
                    context,
                    Icons.note,
                    'Notes',
                    AppRoutes.notes,
                  ),
                  _buildFeatureCard(
                    context,
                    Icons.timer,
                    'Stopwatch',
                    AppRoutes.stopwatch,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildFeatureCard(
    BuildContext context,
    IconData icon,
    String label,
    String route,
  ) {
    return GestureDetector(
      onTap: () => Navigator.pushNamed(context, route),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 40,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              label,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
