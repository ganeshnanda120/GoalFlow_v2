/// About screen with app information and details.
import 'package:flutter/material.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('About GoalFlow')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(20),
                child: Image.asset(
                  'assets/logo.png',
                  width: 120,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ),
            const SizedBox(height: 24),
            Center(
              child: Text(
                'GoalFlow',
                style: Theme.of(context).textTheme.displaySmall,
              ),
            ),
            const SizedBox(height: 8),
            Center(
              child: Text(
                'Version 1.0.0',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
            const SizedBox(height: 32),
            Text(
              'About the App',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text(
              'GoalFlow helps you track goals and build better habits.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            Text(
              'Features',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 12),
            Text('📝 Notes', style: Theme.of(context).textTheme.titleSmall),
            Text('⏰ Alarms', style: Theme.of(context).textTheme.titleSmall),
            Text('🔔 Reminders', style: Theme.of(context).textTheme.titleSmall),
            Text('⏱️ Stopwatch', style: Theme.of(context).textTheme.titleSmall),
            Text('🎯 Challenges', style: Theme.of(context).textTheme.titleSmall),
            Text('📊 Progress', style: Theme.of(context).textTheme.titleSmall),
            Text('📓 Daily Notes', style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 24),
            Center(
              child: Text(
                '© 2026 GoalFlow',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
