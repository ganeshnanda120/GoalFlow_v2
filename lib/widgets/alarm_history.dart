/// Alarm history widget for displaying past and deleted alarms.
/// Shows a scrollable list of alarm history with delete options.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/alarm_model.dart';

class AlarmHistory extends StatefulWidget {
  final List<AlarmModel> alarms;
  final Function(String alarmId) onDelete;

  const AlarmHistory({
    Key? key,
    required this.alarms,
    required this.onDelete,
  }) : super(key: key);

  @override
  State<AlarmHistory> createState() => _AlarmHistoryState();
}

class _AlarmHistoryState extends State<AlarmHistory> {
  late List<AlarmModel> _filteredAlarms;
  String _filterType = 'all'; // all, active, disabled

  @override
  void initState() {
    super.initState();
    _applyFilter();
  }

  void _applyFilter() {
    _filteredAlarms = widget.alarms.where((alarm) {
      if (_filterType == 'active') return alarm.isEnabled;
      if (_filterType == 'disabled') return !alarm.isEnabled;
      return true;
    }).toList();

    _filteredAlarms.sort((a, b) => b.createdAt.compareTo(a.createdAt));
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final alarmDate = DateTime(dateTime.year, dateTime.month, dateTime.day);

    if (alarmDate == today) {
      return 'Today at ${DateFormat('HH:mm').format(dateTime)}';
    } else if (alarmDate == yesterday) {
      return 'Yesterday at ${DateFormat('HH:mm').format(dateTime)}';
    } else {
      return DateFormat('MMM d, y HH:mm').format(dateTime);
    }
  }

  String _getRepeatDaysLabel(List<int>? repeatDays) {
    if (repeatDays == null || repeatDays.isEmpty) {
      return 'Once';
    }
    if (repeatDays.length == 7) {
      return 'Daily';
    }
    if (repeatDays.length == 5 &&
        !repeatDays.contains(5) &&
        !repeatDays.contains(6)) {
      return 'Weekdays';
    }
    if (repeatDays.length == 2 && repeatDays.contains(5) && repeatDays.contains(6)) {
      return 'Weekends';
    }

    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    final dayLabels =
        repeatDays.map((d) => days[d % 7]).join(', ');
    return dayLabels;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Alarm History'),
        elevation: 0,
      ),
      body: Column(
        children: [
          // Filter chips
          Padding(
            padding: const EdgeInsets.all(16),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilterChip(
                    label: const Text('All'),
                    selected: _filterType == 'all',
                    onSelected: (selected) {
                      setState(() {
                        _filterType = 'all';
                        _applyFilter();
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Active'),
                    selected: _filterType == 'active',
                    onSelected: (selected) {
                      setState(() {
                        _filterType = 'active';
                        _applyFilter();
                      });
                    },
                  ),
                  const SizedBox(width: 8),
                  FilterChip(
                    label: const Text('Disabled'),
                    selected: _filterType == 'disabled',
                    onSelected: (selected) {
                      setState(() {
                        _filterType = 'disabled';
                        _applyFilter();
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          // History list
          Expanded(
            child: _filteredAlarms.isEmpty
                ? Center(
                    child: Text(
                      'No alarms in history',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    itemCount: _filteredAlarms.length,
                    itemBuilder: (context, index) {
                      final alarm = _filteredAlarms[index];
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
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
                          title: Text(alarm.title),
                          subtitle: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const SizedBox(height: 4),
                              Text(
                                _formatDateTime(alarm.createdAt),
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                              Text(
                                _getRepeatDaysLabel(alarm.repeatDays),
                                style: Theme.of(context)
                                    .textTheme
                                    .bodySmall
                                    ?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                          trailing: Chip(
                            label: Text(
                              alarm.isEnabled ? 'Active' : 'Disabled',
                              style: const TextStyle(fontSize: 12),
                            ),
                            backgroundColor: alarm.isEnabled
                                ? Colors.green[100]
                                : Colors.grey[300],
                            labelStyle:
                                TextStyle(fontSize: 12, color: Colors.grey[700]),
                          ),
                          isThreeLine: true,
                          onLongPress: () {
                            _showDeleteOption(context, alarm.id, alarm.title);
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  void _showDeleteOption(
    BuildContext context,
    String alarmId,
    String alarmTitle,
  ) {
    showModalBottomSheet(
      context: context,
      builder: (context) => Container(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Delete from History'),
              onTap: () {
                Navigator.pop(context);
                _confirmDelete(context, alarmId, alarmTitle);
              },
            ),
            ListTile(
              leading: const Icon(Icons.close),
              title: const Text('Cancel'),
              onTap: () => Navigator.pop(context),
            ),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(
    BuildContext context,
    String alarmId,
    String alarmTitle,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete from History'),
        content: Text('Remove "$alarmTitle" from history?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () {
              widget.onDelete(alarmId);
              Navigator.pop(context);
              setState(() {
                _applyFilter();
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('Alarm "$alarmTitle" removed from history'),
                  duration: const Duration(seconds: 2),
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
