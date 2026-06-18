/// Challenge detail screen for viewing and managing a single challenge.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/challenge_model.dart';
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
  final Set<String> _selectedExperienceKeys = {};

  void _showShareExperienceDialog(
    BuildContext context,
    ChallengeModel challenge,
    int dayIndex, {
    String? existingDayKey,
    String? existingText,
    String? existingUniqueKey,
  }) {
    final isEditing = existingDayKey != null;
    final dayKey = existingDayKey ?? 'Day ${dayIndex + 1}';
    final controller = TextEditingController(text: existingText ?? '');

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(isEditing ? 'Edit $dayKey Experience' : 'Share $dayKey Experience'),
        content: TextField(
          controller: controller,
          maxLines: 5,
          decoration: const InputDecoration(
            hintText: 'How was your experience today?',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                Provider.of<ChallengeProvider>(context, listen: false)
                    .addOrUpdateExperience(
                      challenge.id,
                      dayKey,
                      text,
                      existingUniqueKey: existingUniqueKey,
                    );
                Navigator.pop(context);
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Experience details cannot be empty')),
                );
              }
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showReadExperienceDialog(BuildContext context, String dayKey, String text) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$dayKey Experience'),
        content: SingleChildScrollView(
          child: Text(
            text,
            style: const TextStyle(fontSize: 16, height: 1.4),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Widget _buildExperienceSection(ChallengeModel challenge, ChallengeProvider provider) {
    final experiences = challenge.dayExperiences ?? {};
    if (experiences.isEmpty) return const SizedBox.shrink();

    final selectedKeys = _selectedExperienceKeys.toList();

    return Padding(
      padding: const EdgeInsets.only(top: 24, bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Divider(),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Expanded(
                child: Text(
                  '💡 Shared Experiences',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (selectedKeys.isNotEmpty)
                TextButton.icon(
                  style: TextButton.styleFrom(
                    foregroundColor: Colors.red,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                  ),
                  onPressed: () {
                    provider.deleteExperiences(challenge.id, selectedKeys);
                    setState(() {
                      _selectedExperienceKeys.clear();
                    });
                  },
                  icon: const Icon(Icons.delete_sweep, size: 20),
                  label: Text('Delete Selected (${selectedKeys.length})'),
                ),
            ],
          ),
          const SizedBox(height: 12),
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: experiences.length,
            itemBuilder: (context, idx) {
              final sortedKeys = experiences.keys.toList()
                ..sort((a, b) {
                  final timeA = int.tryParse(a.split('_').last) ?? 0;
                  final timeB = int.tryParse(b.split('_').last) ?? 0;
                  return timeB.compareTo(timeA); // Descending (newest first)
                });
              final uniqueKey = sortedKeys[idx];
              final text = experiences[uniqueKey]!;
              final dayKey = uniqueKey.contains('_') ? uniqueKey.split('_')[0] : uniqueKey;
              final isChecked = _selectedExperienceKeys.contains(uniqueKey);

              return GestureDetector(
                onLongPress: () {
                  setState(() {
                    if (isChecked) {
                      _selectedExperienceKeys.remove(uniqueKey);
                    } else {
                      _selectedExperienceKeys.add(uniqueKey);
                    }
                  });
                },
                child: Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  color: isChecked ? Theme.of(context).colorScheme.primary.withOpacity(0.08) : Colors.grey.shade50,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8),
                    side: isChecked
                        ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
                        : BorderSide(color: Colors.grey.shade200),
                  ),
                  child: ListTile(
                    dense: true,
                    visualDensity: VisualDensity.compact,
                    leading: Icon(
                      isChecked ? Icons.check_circle : Icons.rate_review_outlined,
                      color: isChecked ? Theme.of(context).colorScheme.primary : Colors.grey.shade400,
                    ),
                    title: Text(
                      '$dayKey Experience',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      text,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.edit_note, size: 22),
                          tooltip: 'Edit Experience',
                          onPressed: () => _showShareExperienceDialog(
                            context,
                            challenge,
                            -1,
                            existingDayKey: dayKey,
                            existingText: text,
                            existingUniqueKey: uniqueKey,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete_outline, size: 22, color: Colors.redAccent),
                          tooltip: 'Delete Experience',
                          onPressed: () {
                            provider.deleteExperiences(challenge.id, [uniqueKey]);
                            setState(() {
                              _selectedExperienceKeys.remove(uniqueKey);
                            });
                          },
                        ),
                      ],
                    ),
                    onTap: () {
                      if (_selectedExperienceKeys.isNotEmpty) {
                        setState(() {
                          if (isChecked) {
                            _selectedExperienceKeys.remove(uniqueKey);
                          } else {
                            _selectedExperienceKeys.add(uniqueKey);
                          }
                        });
                      } else {
                        _showReadExperienceDialog(context, dayKey, text);
                      }
                    },
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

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

                if (challenge.status == 'active' && dayIndex >= 0) ...[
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
                  const SizedBox(height: 12),
                  ElevatedButton.icon(
                    onPressed: () {
                      final activeDayIdx = dayIndex < 0 ? 0 : dayIndex;
                      _showShareExperienceDialog(context, challenge, activeDayIdx);
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.secondary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(double.infinity, 50),
                    ),
                    icon: const Icon(Icons.rate_review),
                    label: const Text('Share Experience'),
                  ),
                ],

                // Experiences list display inside details screen
                _buildExperienceSection(challenge, provider),
              ],
            ),
          );
        },
      ),
    );
  }
}
