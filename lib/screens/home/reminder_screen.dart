/// Calendar-based reminder system screen.
/// Users select dates and create multiple reminders with optional times.
/// Reminders repeat 5x throughout the day if no time is set.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../models/reminder_model.dart';
import '../../providers/reminder_provider.dart';
import '../../widgets/reminder_calendar.dart';
import '../../widgets/reminder_form.dart';

class ReminderScreen extends StatefulWidget {
  const ReminderScreen({Key? key}) : super(key: key);

  @override
  State<ReminderScreen> createState() => _ReminderScreenState();
}

class _ReminderScreenState extends State<ReminderScreen> {
  late DateTime _selectedDate;
  late ReminderProvider _reminderProvider;

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
    _reminderProvider = Provider.of<ReminderProvider>(context, listen: false);
  }

  void _showReminderForm() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => ReminderForm(
        selectedDate: _selectedDate,
        onSubmit: _handleCreateReminder,
      ),
    ).then((result) {
      if (result != null && result is Map) {
        _handleFormSubmit(Map<String, dynamic>.from(result));
      }
    });
  }

  void _handleFormSubmit(Map<String, dynamic> formData) {
    final purpose = formData['purpose'] as String;
    final hasCustomTime = formData['hasCustomTime'] as bool;
    final time = formData['time'] as TimeOfDay?;
    final date = formData['date'] as DateTime? ?? _selectedDate;

    if (hasCustomTime && time != null) {
      // Single reminder at specific time
      _createSingleReminder(purpose, time, date);
    } else {
      // Repeating reminders 5 times throughout the day
      _createRepeatingReminders(purpose, date);
    }
  }

  void _createSingleReminder(String purpose, TimeOfDay time, DateTime date) {
    final reminderDateTime = DateTime(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );

    _reminderProvider.createReminder(
      title: purpose,
      reminderTime: reminderDateTime,
      description: purpose,
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminder "$purpose" created for ${time.format(context)}',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _createRepeatingReminders(String purpose, DateTime date) {
    // Create 5 reminders throughout the day
    final times = [0, 6, 12, 18, 23]; // Hours: midnight, 6am, noon, 6pm, 11pm

    for (int hour in times) {
      final reminderDateTime = DateTime(
        date.year,
        date.month,
        date.day,
        hour,
        0,
      );

      _reminderProvider.createReminder(
        title: purpose,
        reminderTime: reminderDateTime,
        description: '$purpose (${hour}:00)',
      );
    }

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Reminder "$purpose" will repeat 5 times throughout the day',
        ),
        behavior: SnackBarBehavior.floating,
        backgroundColor: Colors.green[600],
      ),
    );
  }

  void _handleCreateReminder() {
    // Refresh the UI
    setState(() {});
  }

  Map<DateTime, int> _getRemindersPerDay() {
    final reminderCounts = <DateTime, int>{};
    for (var reminder in _reminderProvider.reminders) {
      final dateKey = DateTime(
        reminder.reminderTime.year,
        reminder.reminderTime.month,
        reminder.reminderTime.day,
      );
      reminderCounts[dateKey] = (reminderCounts[dateKey] ?? 0) + 1;
    }
    return reminderCounts;
  }

  List<ReminderModel> _getRemindersForSelectedDate() {
    return _reminderProvider.reminders.where((reminder) {
      final reminderDate = DateTime(
        reminder.reminderTime.year,
        reminder.reminderTime.month,
        reminder.reminderTime.day,
      );
      final selectedDateOnly = DateTime(
        _selectedDate.year,
        _selectedDate.month,
        _selectedDate.day,
      );
      return reminderDate == selectedDateOnly && reminder.isEnabled;
    }).toList();
  }

  List<ReminderModel> _getScheduledReminders() {
    return _reminderProvider.reminders
        .where((reminder) => reminder.isEnabled)
        .toList();
  }

  List<ReminderModel> _getCompletedReminders() {
    return _reminderProvider.reminders
        .where((reminder) => !reminder.isEnabled)
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ReminderProvider>(
      builder: (context, reminderProvider, _) {
        final selectedDateReminders = _getRemindersForSelectedDate();
        final reminderCounts = _getRemindersPerDay();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Reminders'),
            elevation: 0,
            actions: [
              // Three dots menu button
              PopupMenuButton<dynamic>(
                itemBuilder: (context) => <PopupMenuEntry<dynamic>>[
                  PopupMenuItem<dynamic>(
                    child: const Row(
                      children: [
                        Icon(Icons.list_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('My Reminders'),
                      ],
                    ),
                    onTap: () {
                      _showReminderMenu(context, 0);
                    },
                  ),
                  PopupMenuItem<dynamic>(
                    child: const Row(
                      children: [
                        Icon(Icons.history_outlined, size: 20),
                        SizedBox(width: 12),
                        Text('Reminder History'),
                      ],
                    ),
                    onTap: () {
                      _showReminderMenu(context, 1);
                    },
                  ),
                  PopupMenuDivider(),
                  PopupMenuItem<dynamic>(
                    child: const Row(
                      children: [
                        Icon(Icons.delete_sweep_outlined,
                            size: 20, color: Colors.red),
                        SizedBox(width: 12),
                        Text('Clear All Scheduled',
                            style: TextStyle(color: Colors.red)),
                      ],
                    ),
                    onTap: () => _showClearAllDialog(context),
                  ),
                ],
                tooltip: 'More options',
              ),
            ],
          ),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _showReminderForm,
            icon: const Icon(Icons.add),
            label: const Text('New Reminder'),
          ),
          body: reminderProvider.isLoading
              ? const Center(child: CircularProgressIndicator())
              : SingleChildScrollView(
                  child: Column(
                    children: [
                      // Calendar
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Card(
                          elevation: 2,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: ReminderCalendar(
                            selectedDate: _selectedDate,
                            reminderCountPerDay: reminderCounts,
                            onDateSelected: (date) {
                              setState(() => _selectedDate = date);
                            },
                          ),
                        ),
                      ),

                      const SizedBox(height: 16),

                      // Selected Date Reminders
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      _formatDateHeader(_selectedDate),
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleMedium
                                          ?.copyWith(
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                    Text(
                                      '${selectedDateReminders.length} reminder${selectedDateReminders.length != 1 ? 's' : ''}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: Colors.grey[600],
                                          ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            if (selectedDateReminders.isEmpty)
                              Container(
                                padding: const EdgeInsets.all(24),
                                decoration: BoxDecoration(
                                  color: Colors.grey[50],
                                  borderRadius: BorderRadius.circular(8),
                                  border: Border.all(
                                    color: Colors.grey[300]!,
                                  ),
                                ),
                                child: Center(
                                  child: Text(
                                    'No reminders for this date',
                                    style: Theme.of(context)
                                        .textTheme
                                        .bodyMedium
                                        ?.copyWith(
                                          color: Colors.grey[600],
                                        ),
                                  ),
                                ),
                              )
                            else
                              ListView.builder(
                                shrinkWrap: true,
                                physics:
                                    const NeverScrollableScrollPhysics(),
                                itemCount: selectedDateReminders.length,
                                itemBuilder: (context, index) {
                                  final reminder =
                                      selectedDateReminders[index];
                                  return Card(
                                    margin: const EdgeInsets.only(bottom: 8),
                                    child: Padding(
                                      padding: const EdgeInsets.all(12),
                                      child: Row(
                                        children: [
                                          Container(
                                            padding: const EdgeInsets.all(8),
                                            decoration: BoxDecoration(
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary
                                                  .withOpacity(0.1),
                                              borderRadius:
                                                  BorderRadius.circular(8),
                                            ),
                                            child: Icon(
                                              Icons.notifications_outlined,
                                              color: Theme.of(context)
                                                  .colorScheme
                                                  .primary,
                                              size: 20,
                                            ),
                                          ),
                                          const SizedBox(width: 12),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  reminder.title,
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .titleSmall
                                                      ?.copyWith(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                      ),
                                                ),
                                                Text(
                                                  '${reminder.reminderTime.hour.toString().padLeft(2, '0')}:${reminder.reminderTime.minute.toString().padLeft(2, '0')}',
                                                  style: Theme.of(context)
                                                      .textTheme
                                                      .labelSmall
                                                      ?.copyWith(
                                                        color:
                                                            Colors.grey[600],
                                                      ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          PopupMenuButton(
                                            itemBuilder: (context) => [
                                              PopupMenuItem(
                                                child: const Row(
                                                  children: [
                                                    Icon(
                                                      Icons
                                                          .check_circle_outline,
                                                      size: 20,
                                                    ),
                                                    SizedBox(width: 8),
                                                    Text('Completed'),
                                                  ],
                                                ),
                                                onTap: () {
                                                  reminderProvider
                                                      .toggleReminder(
                                                        reminder.id,
                                                      );
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    SnackBar(
                                                      content: Text(
                                                        'Reminder marked as completed',
                                                      ),
                                                      behavior:
                                                          SnackBarBehavior
                                                              .floating,
                                                    ),
                                                  );
                                                },
                                              ),
                                              PopupMenuItem(
                                                child: const Row(
                                                  children: [
                                                    Icon(Icons.delete_outline,
                                                        size: 20,
                                                        color: Colors.red),
                                                    SizedBox(width: 8),
                                                    Text('Delete',
                                                        style: TextStyle(
                                                            color:
                                                                Colors.red)),
                                                  ],
                                                ),
                                                onTap: () {
                                                  reminderProvider
                                                      .deleteReminder(
                                                        reminder.id,
                                                      );
                                                  ScaffoldMessenger.of(context)
                                                      .showSnackBar(
                                                    const SnackBar(
                                                      content: Text(
                                                        'Reminder deleted',
                                                      ),
                                                      behavior:
                                                          SnackBarBehavior
                                                              .floating,
                                                    ),
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
        );
      },
    );
  }

  void _showReminderMenu(BuildContext context, int tabIndex) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => DefaultTabController(
        length: 2,
        initialIndex: tabIndex,
        child: Scaffold(
          appBar: AppBar(
            title: const Text('Reminder Management'),
            bottom: const TabBar(
              labelColor: Colors.white,
              unselectedLabelColor: Colors.white70,
              indicatorColor: Colors.white,
              tabs: [
                Tab(text: 'My Reminders'),
                Tab(text: 'History'),
              ],
            ),
            elevation: 0,
          ),
          body: TabBarView(
            children: [
              _buildMyRemindersTab(context),
              _buildHistoryTab(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildMyRemindersTab(BuildContext context) {
    final scheduledReminders = _getScheduledReminders();
    final reminderProvider =
        Provider.of<ReminderProvider>(context, listen: false);

    if (scheduledReminders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.inbox_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No scheduled reminders',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: scheduledReminders.length + 1,
      itemBuilder: (context, index) {
        if (index == scheduledReminders.length) {
          return Padding(
            padding: const EdgeInsets.all(16),
            child: ElevatedButton.icon(
              onPressed: () => _showClearAllDialog(context),
              icon: const Icon(Icons.delete_sweep),
              label: const Text('Clear All Scheduled Reminders'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red[100],
                foregroundColor: Colors.red[700],
              ),
            ),
          );
        }

        final reminder = scheduledReminders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM d, yyyy HH:mm')
                            .format(reminder.reminderTime),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                PopupMenuButton(
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.check_circle_outline, size: 20),
                          SizedBox(width: 8),
                          Text('Mark Completed'),
                        ],
                      ),
                      onTap: () {
                        reminderProvider.toggleReminder(reminder.id);
                        Navigator.pop(context);
                      },
                    ),
                    PopupMenuItem(
                      child: const Row(
                        children: [
                          Icon(Icons.delete_outline,
                              size: 20, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete',
                              style: TextStyle(color: Colors.red)),
                        ],
                      ),
                      onTap: () {
                        reminderProvider.deleteReminder(reminder.id);
                        Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHistoryTab(BuildContext context) {
    final completedReminders = _getCompletedReminders();
    final reminderProvider =
        Provider.of<ReminderProvider>(context, listen: false);

    if (completedReminders.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.history_outlined,
              size: 64,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              'No completed reminders',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: completedReminders.length,
      itemBuilder: (context, index) {
        final reminder = completedReminders[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          color: Colors.green[50],
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Icon(
                  Icons.check_circle,
                  color: Colors.green[600],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        DateFormat('MMM d, yyyy').format(reminder.updatedAt),
                        style: Theme.of(context).textTheme.labelSmall
                            ?.copyWith(color: Colors.grey[600]),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () {
                    reminderProvider.deleteReminder(reminder.id);
                    Navigator.pop(context);
                  },
                  tooltip: 'Delete',
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _showClearAllDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Scheduled Reminders'),
        content: const Text(
          'This will delete all scheduled reminders. Completed reminders will not be affected.\n\nAre you sure?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              final reminderProvider =
                  Provider.of<ReminderProvider>(context, listen: false);
              final scheduledReminders = _getScheduledReminders();
              for (var reminder in scheduledReminders) {
                reminderProvider.deleteReminder(reminder.id);
              }
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('All scheduled reminders cleared'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Clear All', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  String _formatDateHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    String dateStr;
    if (dateOnly == today) {
      dateStr = 'Today';
    } else if (dateOnly == tomorrow) {
      dateStr = 'Tomorrow';
    } else {
      dateStr = DateFormat('EEEE, MMMM d, y').format(date);
    }

    return 'Reminders for $dateStr';
  }
}
