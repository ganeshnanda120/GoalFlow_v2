/// Alarms screen for viewing and managing alarms.
/// Comprehensive UI for creating, viewing, and managing alarms with history.

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/alarm_provider.dart';
import '../../widgets/alarm_bar.dart';
import '../../widgets/alarm_form.dart';
import '../../widgets/alarm_history.dart';

class AlarmScreen extends StatefulWidget {
  const AlarmScreen({Key? key}) : super(key: key);

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  String? _lastCreatedAlarmId;

  void _showCreateAlarmDialog() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: AlarmForm(
          onData: (time, date, purpose, repeatDays) {
            _handleCreateAlarm(time, date, purpose, repeatDays);
          },
          submitButtonLabel: 'Create Alarm',
        ),
      ),
    );
  }

  Future<void> _handleCreateAlarm(TimeOfDay time, DateTime date, String purpose, List<int> repeatDays) async {

    try {
      final dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );

      final alarmProvider = Provider.of<AlarmProvider>(context, listen: false);
      final title = purpose.isEmpty ? 'Untitled Alarm' : purpose;
      
      await alarmProvider.createAlarm(
        title: title,
        time: dateTime,
        description: purpose,
        repeatDays:
            repeatDays.isNotEmpty ? repeatDays : null,
      );

      if (mounted) {
        // Get the last created alarm ID
        if (alarmProvider.alarms.isNotEmpty) {
          _lastCreatedAlarmId = alarmProvider.alarms.last.id;
        }

        ScaffoldMessenger.of(context).clearSnackBars();
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Alarm "$title" set for ${time.format(context)}',
            ),
            backgroundColor: Colors.green[600],
            behavior: SnackBarBehavior.floating,
            duration: const Duration(seconds: 5),
            action: SnackBarAction(
              label: 'Edit',
              textColor: Colors.white,
              onPressed: () {
                if (_lastCreatedAlarmId != null) {
                  _showEditAlarmDialog(_lastCreatedAlarmId!);
                }
              },
            ),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error creating alarm: $e'),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  void _showEditAlarmDialog(String alarmId) {
    final alarmProvider = Provider.of<AlarmProvider>(context, listen: false);
    try {
      final alarm = alarmProvider.alarms.firstWhere(
        (a) => a.id == alarmId,
        orElse: () => throw Exception('Alarm not found'),
      );

      showModalBottomSheet(
        context: context,
        isScrollControlled: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (context) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: AlarmForm(
            initialTime: TimeOfDay.fromDateTime(alarm.time),
            initialDate: alarm.time,
            initialPurpose: alarm.description ?? alarm.title,
            initialRepeatDays: alarm.repeatDays,
            onData: (time, date, purpose, repeatDays) {
              _handleUpdateAlarm(alarmId, time, date, purpose, repeatDays);
            },
            submitButtonLabel: 'Save Changes',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error loading alarm: $e'),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
  }

  Future<void> _handleUpdateAlarm(String alarmId, TimeOfDay time, DateTime date, String purpose, List<int> repeatDays) async {
    try {
      final dateTime = DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      );

      final title = purpose.isEmpty ? 'Untitled Alarm' : purpose;
      
      await Provider.of<AlarmProvider>(context, listen: false).updateAlarm(
        id: alarmId,
        title: title,
        time: dateTime,
        description: purpose,
        repeatDays:
            repeatDays.isNotEmpty ? repeatDays : null,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Alarm "$title" updated successfully',
            ),
            backgroundColor: Colors.blue[600],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Error updating alarm: $e'),
            backgroundColor: Colors.red[600],
            behavior: SnackBarBehavior.floating,
          ),
        );
      }
    }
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
        title: const Text('Alarms'),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: _showAlarmHistory,
            tooltip: 'View History',
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateAlarmDialog,
        icon: const Icon(Icons.add),
        label: const Text('New Alarm'),
      ),
      body: Consumer<AlarmProvider>(
        builder: (context, alarmProvider, _) {
          if (alarmProvider.isLoading) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          return SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Alarm Bar
                AlarmBar(
                  onViewHistory: _showAlarmHistory,
                  onEditAlarm: _showEditAlarmDialog,
                ),

                const SizedBox(height: 16),

                // Detailed List View
                if (alarmProvider.alarms.isNotEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Details',
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 12),
                        ListView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: alarmProvider.alarms.length,
                          itemBuilder: (context, index) {
                            final alarm = alarmProvider.alarms[index];
                            return Card(
                              margin: const EdgeInsets.only(bottom: 8),
                              child: ListTile(
                                leading: Container(
                                  padding: const EdgeInsets.all(8),
                                  decoration: BoxDecoration(
                                    color: alarm.isEnabled
                                        ? Theme.of(context)
                                            .colorScheme
                                            .primary
                                            .withOpacity(0.1)
                                        : Colors.grey[200],
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Icon(
                                    Icons.alarm,
                                    color: alarm.isEnabled
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.grey[600],
                                  ),
                                ),
                                title: Text(
                                  alarm.title,
                                  style: TextStyle(
                                    decoration: alarm.isEnabled
                                        ? null
                                        : TextDecoration.lineThrough,
                                    color: alarm.isEnabled
                                        ? null
                                        : Colors.grey[600],
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text(
                                      '${alarm.time.hour.toString().padLeft(2, '0')}:${alarm.time.minute.toString().padLeft(2, '0')}',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      icon: const Icon(Icons.edit),
                                      color: Colors.blue[600],
                                      onPressed: () {
                                        _showEditAlarmDialog(alarm.id);
                                      },
                                      tooltip: 'Edit',
                                    ),
                                    IconButton(
                                      icon: Icon(
                                        alarm.isEnabled
                                            ? Icons.toggle_on
                                            : Icons.toggle_off,
                                        color: alarm.isEnabled
                                            ? Theme.of(context)
                                                .colorScheme
                                                .primary
                                            : Colors.grey[400],
                                      ),
                                      onPressed: () {
                                        alarmProvider.toggleAlarm(alarm.id);
                                      },
                                      tooltip: alarm.isEnabled
                                          ? 'Turn off'
                                          : 'Turn on',
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.delete),
                                      color: Colors.red[600],
                                      onPressed: () {
                                        _showDeleteConfirmation(
                                          context,
                                          alarm.id,
                                          alarm.title,
                                          alarmProvider,
                                        );
                                      },
                                      tooltip: 'Delete',
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  )
                else
                  Center(
                    child: Padding(
                      padding: const EdgeInsets.all(48),
                      child: Column(
                        children: [
                          Icon(
                            Icons.alarm_off,
                            size: 64,
                            color: Colors.grey[400],
                          ),
                          const SizedBox(height: 16),
                          Text(
                            'No alarms yet',
                            style: Theme.of(context)
                                .textTheme
                                .titleMedium
                                ?.copyWith(
                                  color: Colors.grey[600],
                                ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Tap the button below to create your first alarm',
                            style: Theme.of(context)
                                .textTheme
                                .bodyMedium
                                ?.copyWith(
                                  color: Colors.grey[500],
                                ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  void _showDeleteConfirmation(
    BuildContext context,
    String alarmId,
    String alarmTitle,
    AlarmProvider provider,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Alarm'),
        content: Text('Delete alarm "$alarmTitle"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              provider.deleteAlarm(alarmId);
              Navigator.pop(context);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Alarm "$alarmTitle" deleted'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            child: const Text('Delete', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}
