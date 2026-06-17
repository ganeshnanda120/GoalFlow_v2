/// Challenge detail screen for viewing and managing a single challenge.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../providers/challenge_provider.dart';
import '../../widgets/progress_card.dart';

class ChallengeDetailScreen extends StatefulWidget {
  final String challengeId;
  const ChallengeDetailScreen({Key? key, required this.challengeId})
      : super(key: key);

  @override
  State<ChallengeDetailScreen> createState() => _ChallengeDetailScreenState();
}

class _ChallengeDetailScreenState extends State<ChallengeDetailScreen> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Challenge Details')),
      body: Consumer<ChallengeProvider>(
        builder: (context, provider, _) {
          final challenge = provider.getChallengeById(widget.challengeId);
          if (challenge == null) {
            return const Center(child: Text('Challenge not found'));
          }

          final dayIndex = provider.getChallengeDayIndex(challenge);
          final progress = challenge.progressPercentage;
          final isWaitingDecision = challenge.status == 'waiting_decision';
          final isCompleted = challenge.status == 'completed';

          return SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  challenge.title,
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                if (challenge.description != null)
                  Text(
                    challenge.description!,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                const SizedBox(height: 24),
                ProgressCard(
                  title: 'Progress',
                  progress: progress / 100,
                  completed: challenge.completedDays,
                  total: challenge.durationDays,
                  showLongStreak: true,
                  longestStreak: challenge.longestStreak,
                  currentStreak: challenge.currentStreak,
                ),
                const SizedBox(height: 24),

                // Decision Action Card if waiting decision
                if (isWaitingDecision) ...[
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: Colors.orange.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.orange.withOpacity(0.3)),
                    ),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: const [
                            Icon(Icons.warning_amber_rounded, color: Colors.orange),
                            SizedBox(width: 8),
                            Text(
                              'Check-in Missed!',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color: Colors.orange,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'You did not check in yesterday. You can choose to continue (the missed day will not count towards your progress score) or cancel the challenge entirely.',
                          style: TextStyle(color: Colors.grey[800], fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () {
                                  provider.cancelChallenge(challenge.id);
                                  Navigator.pop(context);
                                },
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                  side: const BorderSide(color: Colors.red),
                                ),
                                child: const Text('Cancel'),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton(
                                onPressed: () {
                                  provider.continueWithLose(challenge.id);
                                },
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Continue with Lose'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],

                Text('Details', style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 12),
                ListTile(
                  title: const Text('Start Date'),
                  subtitle: Text(DateFormat('EEEE, MMMM d, yyyy').format(challenge.startDate)),
                  leading: const Icon(Icons.calendar_today),
                ),
                ListTile(
                  title: const Text('End Date'),
                  subtitle: Text(challenge.endDate != null 
                      ? DateFormat('EEEE, MMMM d, yyyy').format(challenge.endDate!)
                      : 'None'),
                  leading: const Icon(Icons.event),
                ),
                ListTile(
                  title: const Text('Challenge Status'),
                  subtitle: Text(challenge.status.toUpperCase()),
                  leading: Icon(
                    isCompleted ? Icons.check_circle : (isWaitingDecision ? Icons.warning : Icons.play_arrow),
                    color: isCompleted ? Colors.green : (isWaitingDecision ? Colors.orange : Colors.blue),
                  ),
                ),
                const SizedBox(height: 24),

                if (challenge.status == 'active' && dayIndex >= 0)
                  ElevatedButton(
                    onPressed: (dayIndex < challenge.durationDays && 
                               challenge.dayStatuses[dayIndex] == 'pending')
                        ? () => provider.markDayComplete(challenge.id)
                        : null,
                    style: ElevatedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    child: Text(
                      (dayIndex < challenge.durationDays && 
                       challenge.dayStatuses[dayIndex] == 'completed')
                          ? 'Checked In Today'
                          : 'Mark Today Complete',
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}
