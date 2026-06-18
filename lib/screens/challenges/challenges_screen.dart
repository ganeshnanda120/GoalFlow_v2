import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/challenge_model.dart';
import '../../providers/challenge_provider.dart';
import 'challenge_detail_screen.dart';

class ChallengesScreen extends StatefulWidget {
  const ChallengesScreen({Key? key}) : super(key: key);

  @override
  State<ChallengesScreen> createState() => _ChallengesScreenState();
}

class _ChallengesScreenState extends State<ChallengesScreen> {
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _customDaysController = TextEditingController();

  int _selectedDuration = 1;
  bool _isCustomDuration = false;
  DateTime _selectedStartDate = DateUtils.dateOnly(DateTime.now());

  // Multi-select state for challenges
  bool _isSelectionMode = false;
  final Set<String> _selectedChallengeIds = {};

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _customDaysController.dispose();
    super.dispose();
  }

  void _showAddChallengeDialog() {
    _nameController.clear();
    _descriptionController.clear();
    _customDaysController.clear();
    _selectedDuration = 1;
    _isCustomDuration = false;
    _selectedStartDate = DateUtils.dateOnly(DateTime.now());

    showDialog(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('Create Challenge'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Challenge Name',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _descriptionController,
                  decoration: const InputDecoration(
                    labelText: 'Description (Optional)',
                    border: OutlineInputBorder(),
                  ),
                  maxLines: 2,
                ),
                const SizedBox(height: 16),
                const Text('Duration', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    ChoiceChip(
                      label: const Text('1 Day'),
                      selected: _selectedDuration == 1 && !_isCustomDuration,
                      onSelected: (selected) {
                        if (selected) {
                          setDialogState(() {
                            _selectedDuration = 1;
                            _isCustomDuration = false;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('1 Week'),
                      selected: _selectedDuration == 7 && !_isCustomDuration,
                      onSelected: (selected) {
                        if (selected) {
                          setDialogState(() {
                            _selectedDuration = 7;
                            _isCustomDuration = false;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('15 Days'),
                      selected: _selectedDuration == 15 && !_isCustomDuration,
                      onSelected: (selected) {
                        if (selected) {
                          setDialogState(() {
                            _selectedDuration = 15;
                            _isCustomDuration = false;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('30 Days'),
                      selected: _selectedDuration == 30 && !_isCustomDuration,
                      onSelected: (selected) {
                        if (selected) {
                          setDialogState(() {
                            _selectedDuration = 30;
                            _isCustomDuration = false;
                          });
                        }
                      },
                    ),
                    ChoiceChip(
                      label: const Text('Custom'),
                      selected: _isCustomDuration,
                      onSelected: (selected) {
                        setDialogState(() {
                          _isCustomDuration = selected;
                        });
                      },
                    ),
                  ],
                ),
                if (_isCustomDuration) ...[
                  const SizedBox(height: 12),
                  TextField(
                    controller: _customDaysController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: 'Number of Days',
                      border: OutlineInputBorder(),
                      hintText: 'e.g. 10',
                    ),
                    onChanged: (val) {
                      final days = int.tryParse(val);
                      if (days != null && days > 0) {
                        setDialogState(() {
                          _selectedDuration = days;
                        });
                      }
                    },
                  ),
                ],
                const SizedBox(height: 16),
                const Text('Start Date', style: TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Today'),
                        selected: DateUtils.dateOnly(_selectedStartDate) == DateUtils.dateOnly(DateTime.now()),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() {
                              _selectedStartDate = DateUtils.dateOnly(DateTime.now());
                            });
                          }
                        },
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ChoiceChip(
                        label: const Text('Tomorrow'),
                        selected: DateUtils.dateOnly(_selectedStartDate) == DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1))),
                        onSelected: (selected) {
                          if (selected) {
                            setDialogState(() {
                              _selectedStartDate = DateUtils.dateOnly(DateTime.now().add(const Duration(days: 1)));
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () async {
                if (_nameController.text.trim().isEmpty) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a challenge name')),
                  );
                  return;
                }

                if (_isCustomDuration && int.tryParse(_customDaysController.text.trim()) == null) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Please enter a valid custom duration')),
                  );
                  return;
                }

                try {
                  await Provider.of<ChallengeProvider>(context, listen: false).createChallenge(
                    title: _nameController.text.trim(),
                    durationDays: _selectedDuration,
                    startDate: _selectedStartDate,
                    description: _descriptionController.text.trim().isNotEmpty 
                        ? _descriptionController.text.trim() 
                        : null,
                  );

                  if (mounted) {
                    Navigator.pop(context);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Challenge "${_nameController.text}" created!'),
                      ),
                    );
                  }
                } catch (e) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Error: $e')),
                  );
                }
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );
  }

  void _showEditChallengeDialog(ChallengeModel challenge) {
    final nameEditController = TextEditingController(text: challenge.title);
    final descEditController = TextEditingController(text: challenge.description ?? '');
    final durationEditController = TextEditingController(text: challenge.durationDays.toString());

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Challenge'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameEditController,
                decoration: const InputDecoration(
                  labelText: 'Challenge Name',
                  border: OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: descEditController,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              const SizedBox(height: 16),
              TextField(
                controller: durationEditController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Total Days',
                  border: OutlineInputBorder(),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final name = nameEditController.text.trim();
              final desc = descEditController.text.trim();
              final duration = int.tryParse(durationEditController.text.trim()) ?? 0;

              if (name.isEmpty) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Challenge name cannot be empty')),
                );
                return;
              }

              if (duration <= 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Total days must be positive')),
                );
                return;
              }

              Provider.of<ChallengeProvider>(context, listen: false).editChallenge(
                challenge.id,
                title: name,
                durationDays: duration,
                description: desc.isNotEmpty ? desc : null,
              );
              Navigator.pop(context);
            },
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }

  void _showShareExperienceDialog(
    ChallengeModel challenge,
    int dayIndex, {
    String? existingDayKey,
    String? existingText,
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
                    .addOrUpdateExperience(challenge.id, dayKey, text);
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

  void _toggleChallengeSelection(String challengeId) {
    setState(() {
      if (_selectedChallengeIds.contains(challengeId)) {
        _selectedChallengeIds.remove(challengeId);
        if (_selectedChallengeIds.isEmpty) {
          _isSelectionMode = false;
        }
      } else {
        _selectedChallengeIds.add(challengeId);
      }
    });
  }

  Widget _buildActiveTab(BuildContext context, ChallengeProvider provider) {
    final active = provider.activeChallenges;

    if (active.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.flag_outlined,
                size: 80,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No active challenges',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Tap + to start a new challenge today or tomorrow!',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: active.length,
      itemBuilder: (context, index) {
        final challenge = active[index];
        final dayIndex = provider.getChallengeDayIndex(challenge);
        final progress = challenge.progressPercentage;
        final isSelected = _selectedChallengeIds.contains(challenge.id);

        // Determine if they missed check-in
        final isWaitingDecision = challenge.status == 'waiting_decision';

        return GestureDetector(
          onLongPress: () {
            setState(() {
              _isSelectionMode = true;
              _selectedChallengeIds.add(challenge.id);
            });
          },
          onTap: _isSelectionMode ? () => _toggleChallengeSelection(challenge.id) : null,
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
                  : BorderSide(color: Colors.grey.shade200),
            ),
            color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.08) : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: _isSelectionMode
                      ? Icon(
                          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : Icon(
                          isWaitingDecision ? Icons.warning_amber_rounded : Icons.flag,
                          color: isWaitingDecision ? Colors.orange : Theme.of(context).colorScheme.primary,
                        ),
                  title: Text(
                    challenge.title,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                  subtitle: Text(
                    challenge.description ?? 'Daily check-in challenge',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: _isSelectionMode
                      ? null
                      : Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.edit_outlined, size: 20),
                              tooltip: 'Edit Challenge',
                              onPressed: () => _showEditChallengeDialog(challenge),
                            ),
                            const Icon(Icons.arrow_forward_ios, size: 14),
                          ],
                        ),
                  onTap: _isSelectionMode
                      ? () => _toggleChallengeSelection(challenge.id)
                      : () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => ChallengeDetailScreen(challengeId: challenge.id),
                            ),
                          );
                        },
                ),

                // Progress bar
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Day ${dayIndex < 0 ? 0 : (dayIndex + 1)} of ${challenge.durationDays}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                      Text(
                        '${progress.toStringAsFixed(0)}% Complete',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: progress / 100,
                      minHeight: 8,
                    ),
                  ),
                ),

                // Decision actions if waiting decision
                if (isWaitingDecision)
                  Container(
                    color: Colors.orange.withOpacity(0.1),
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          '⚠️ You missed a check-in day! The challenge has automatically paused.',
                          style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.deepOrange),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton(
                                onPressed: () => provider.cancelChallenge(challenge.id),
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
                                onPressed: () => provider.continueWithLose(challenge.id),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: Colors.orange,
                                  foregroundColor: Colors.white,
                                ),
                                child: const Text('Continue'),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  )
                else if (dayIndex >= 0 && !_isSelectionMode)
                  // Normal Check-in option + Share Experience Side-by-Side
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: ElevatedButton.icon(
                            onPressed: (dayIndex < challenge.durationDays && 
                                       challenge.dayStatuses[dayIndex] == 'pending')
                                ? () => provider.markDayComplete(challenge.id)
                                : null,
                            icon: const Icon(Icons.check_circle_outline, size: 18),
                            label: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                (dayIndex < challenge.durationDays && 
                                 challenge.dayStatuses[dayIndex] == 'completed')
                                    ? 'Checked In'
                                    : 'Check In',
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 2,
                          child: ElevatedButton.icon(
                            onPressed: () {
                              final activeDayIdx = dayIndex < 0 ? 0 : dayIndex;
                              _showShareExperienceDialog(challenge, activeDayIdx);
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Theme.of(context).colorScheme.secondary,
                              foregroundColor: Colors.white,
                            ),
                            icon: const Icon(Icons.rate_review, size: 18),
                            label: const FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text('Share Exp'),
                            ),
                          ),
                        ),
                      ],
                    ),
                  )
                else if (dayIndex < 0 && !_isSelectionMode)
                  // Future challenge
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Center(
                      child: Text(
                        'Starts ${DateFormat('MMM d, yyyy').format(challenge.startDate)}',
                        style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                      ),
                    ),
                  ),

              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab(BuildContext context, ChallengeProvider provider) {
    final history = provider.historicalChallenges;

    if (history.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.history,
                size: 80,
                color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
              ),
              const SizedBox(height: 16),
              Text(
                'No challenge history',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
              const SizedBox(height: 8),
              Text(
                'Once you complete or cancel a challenge, it will appear here.',
                style: Theme.of(context).textTheme.bodyMedium,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: history.length,
      itemBuilder: (context, index) {
        final challenge = history[index];
        final progress = challenge.progressPercentage;
        final isCompleted = challenge.status == 'completed';
        final isSelected = _selectedChallengeIds.contains(challenge.id);

        return GestureDetector(
          onLongPress: () {
            setState(() {
              _isSelectionMode = true;
              _selectedChallengeIds.add(challenge.id);
            });
          },
          onTap: _isSelectionMode ? () => _toggleChallengeSelection(challenge.id) : null,
          child: Card(
            margin: const EdgeInsets.only(bottom: 12),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: isSelected
                  ? BorderSide(color: Theme.of(context).colorScheme.primary, width: 2)
                  : BorderSide(color: Colors.grey.shade200),
            ),
            color: isSelected ? Theme.of(context).colorScheme.primary.withOpacity(0.08) : null,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ListTile(
                  leading: _isSelectionMode
                      ? Icon(
                          isSelected ? Icons.check_box : Icons.check_box_outline_blank,
                          color: Theme.of(context).colorScheme.primary,
                        )
                      : Icon(
                          isCompleted ? Icons.check_circle : Icons.cancel_outlined,
                          color: isCompleted ? Colors.green : Colors.red,
                        ),
                  title: Text(
                    challenge.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      Text('Duration: ${challenge.durationDays} days | Completed: ${challenge.completedDays} days'),
                      Text('Final Score: ${progress.toStringAsFixed(0)}%'),
                      Text(
                        'Status: ${challenge.status.toUpperCase()}',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          color: isCompleted ? Colors.green : Colors.red,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                  trailing: _isSelectionMode
                      ? null
                      : IconButton(
                          icon: const Icon(Icons.delete_outline, color: Colors.grey),
                          onPressed: () {
                            showDialog(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('Delete History'),
                                content: const Text('Are you sure you want to delete this challenge history record?'),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context),
                                    child: const Text('Cancel'),
                                  ),
                                  TextButton(
                                    onPressed: () {
                                      provider.deleteChallenge(challenge.id);
                                      Navigator.pop(context);
                                    },
                                    style: TextButton.styleFrom(foregroundColor: Colors.red),
                                    child: const Text('Delete'),
                                  ),
                                ],
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: _isSelectionMode
            ? AppBar(
                leading: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _isSelectionMode = false;
                      _selectedChallengeIds.clear();
                    });
                  },
                ),
                title: Text('${_selectedChallengeIds.length} Selected'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: 'Delete Selected Challenges',
                    onPressed: () {
                      showDialog(
                        context: context,
                        builder: (context) => AlertDialog(
                          title: const Text('Delete Challenges'),
                          content: Text('Are you sure you want to delete ${_selectedChallengeIds.length} challenge(s)? This cannot be undone.'),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(context),
                              child: const Text('Cancel'),
                            ),
                            TextButton(
                              onPressed: () {
                                final provider = Provider.of<ChallengeProvider>(context, listen: false);
                                provider.deleteMultipleChallenges(_selectedChallengeIds.toList());
                                setState(() {
                                  _isSelectionMode = false;
                                  _selectedChallengeIds.clear();
                                });
                                Navigator.pop(context);
                              },
                              style: TextButton.styleFrom(foregroundColor: Colors.red),
                              child: const Text('Delete'),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],
              )
            : AppBar(
                title: const Text('Challenges'),
                bottom: const TabBar(
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.white70,
                  indicatorColor: Colors.white,
                  tabs: [
                    Tab(text: 'Active'),
                    Tab(text: 'History'),
                  ],
                ),
              ),
        floatingActionButton: _isSelectionMode
            ? null
            : FloatingActionButton(
                onPressed: _showAddChallengeDialog,
                child: const Icon(Icons.add),
              ),
        body: Consumer<ChallengeProvider>(
          builder: (context, provider, _) {
            if (provider.isLoading) {
              return const Center(child: CircularProgressIndicator());
            }
            return TabBarView(
              children: [
                _buildActiveTab(context, provider),
                _buildHistoryTab(context, provider),
              ],
            );
          },
        ),
      ),
    );
  }
}
