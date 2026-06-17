/// Comprehensive alarm form widget for creating and editing alarms.
/// Provides UI for selecting time, date, purpose, and recurring days.

import 'package:flutter/material.dart';

class AlarmForm extends StatefulWidget {
  final Function()? onSubmit;  // Optional callback for immediate save
  final Function(TimeOfDay, DateTime, String, List<int>)? onData;  // New callback to pass data
  final TimeOfDay? initialTime;
  final DateTime? initialDate;
  final String? initialPurpose;
  final List<int>? initialRepeatDays;
  final String submitButtonLabel;

  const AlarmForm({
    Key? key,
    this.onSubmit,
    this.onData,
    this.initialTime,
    this.initialDate,
    this.initialPurpose,
    this.initialRepeatDays,
    this.submitButtonLabel = 'Create Alarm',
  }) : super(key: key);

  @override
  State<AlarmForm> createState() => _AlarmFormState();
}

class _AlarmFormState extends State<AlarmForm> {
  late TimeOfDay _selectedTime;
  late DateTime _selectedDate;
  late TextEditingController _purposeController;
  late List<int> _selectedRepeatDays;
  final List<String> _daysOfWeek = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  bool _setRepeat = false;

  @override
  void initState() {
    super.initState();
    _selectedTime = widget.initialTime ?? TimeOfDay.now();
    _selectedDate = widget.initialDate ?? DateTime.now();
    _purposeController = TextEditingController(text: widget.initialPurpose ?? '');
    _selectedRepeatDays = widget.initialRepeatDays ?? [];
    _setRepeat = _selectedRepeatDays.isNotEmpty;
  }

  @override
  void dispose() {
    _purposeController.dispose();
    super.dispose();
  }

  Future<void> _showTimePicker() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (time != null) {
      setState(() => _selectedTime = time);
    }
  }

  Future<void> _showDatePicker() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (date != null) {
      setState(() => _selectedDate = date);
    }
  }

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final dateOnly = DateTime(date.year, date.month, date.day);

    if (dateOnly == today) {
      return 'Today';
    } else if (dateOnly == tomorrow) {
      return 'Tomorrow';
    } else {
      return '${date.day}/${date.month}/${date.year}';
    }
  }

  void _toggleDay(int dayIndex) {
    setState(() {
      if (_selectedRepeatDays.contains(dayIndex)) {
        _selectedRepeatDays.remove(dayIndex);
      } else {
        _selectedRepeatDays.add(dayIndex);
        _selectedRepeatDays.sort();
      }
    });
  }

  void _selectAllWeekdays() {
    setState(() {
      _selectedRepeatDays = [0, 1, 2, 3, 4]; // Mon-Fri
    });
  }

  void _selectWeekends() {
    setState(() {
      _selectedRepeatDays = [5, 6]; // Sat-Sun
    });
  }

  void _selectAll() {
    setState(() {
      _selectedRepeatDays = [0, 1, 2, 3, 4, 5, 6];
    });
  }

  void _clearSelection() {
    setState(() {
      _selectedRepeatDays = [];
      _setRepeat = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Purpose/Title Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Purpose',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _purposeController,
                  onChanged: (val) {
                    setState(() {});
                  },
                  decoration: InputDecoration(
                    hintText: 'e.g., Team meeting, Workout, Take medication',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.text_fields),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  maxLines: 1,
                ),
              ],
            ),
          ),

          // Time Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Time',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _showTimePicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[50],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.access_time,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedTime.format(context),
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              Text(
                                'Tap to change',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Date Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Date',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                GestureDetector(
                  onTap: _showDatePicker,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
                    decoration: BoxDecoration(
                      border: Border.all(color: Colors.grey[300]!),
                      borderRadius: BorderRadius.circular(8),
                      color: Colors.grey[50],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.calendar_today,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatDate(_selectedDate),
                                style: Theme.of(context).textTheme.headlineSmall
                                    ?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              Text(
                                '${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}',
                                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                      color: Colors.grey[600],
                                    ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.arrow_forward_ios,
                          size: 16,
                          color: Colors.grey[400],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Repeat Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Repeat',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                Switch(
                  value: _setRepeat,
                  onChanged: (value) {
                    setState(() => _setRepeat = value);
                    if (!value) {
                      _selectedRepeatDays.clear();
                    }
                  },
                ),
              ],
            ),
          ),

          // Days of Week Selector (shows only if repeat is enabled)
          if (_setRepeat)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Quick select buttons
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        ElevatedButton.icon(
                          onPressed: _selectAllWeekdays,
                          icon: const Icon(Icons.work, size: 16),
                          label: const Text('Weekdays'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedRepeatDays.length == 5 &&
                                    !_selectedRepeatDays.contains(5) &&
                                    !_selectedRepeatDays.contains(6)
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300],
                            foregroundColor: _selectedRepeatDays.length == 5 &&
                                    !_selectedRepeatDays.contains(5) &&
                                    !_selectedRepeatDays.contains(6)
                                ? Colors.white
                                : Colors.black87,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _selectWeekends,
                          icon: const Icon(Icons.beach_access, size: 16),
                          label: const Text('Weekends'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedRepeatDays.length == 2 &&
                                    _selectedRepeatDays.contains(5) &&
                                    _selectedRepeatDays.contains(6)
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300],
                            foregroundColor: _selectedRepeatDays.length == 2 &&
                                    _selectedRepeatDays.contains(5) &&
                                    _selectedRepeatDays.contains(6)
                                ? Colors.white
                                : Colors.black87,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                        const SizedBox(width: 8),
                        ElevatedButton.icon(
                          onPressed: _selectAll,
                          icon: const Icon(Icons.calendar_month, size: 16),
                          label: const Text('Daily'),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: _selectedRepeatDays.length == 7
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300],
                            foregroundColor: _selectedRepeatDays.length == 7
                                ? Colors.white
                                : Colors.black87,
                            visualDensity: VisualDensity.compact,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Individual day buttons
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: List.generate(
                      _daysOfWeek.length,
                      (index) => FilterChip(
                        label: Text(_daysOfWeek[index]),
                        selected: _selectedRepeatDays.contains(index),
                        onSelected: (_) {
                          _toggleDay(index);
                        },
                        backgroundColor: Colors.grey[200],
                        selectedColor: Theme.of(context)
                            .colorScheme
                            .primary
                            .withOpacity(0.3),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  // Clear button
                  if (_selectedRepeatDays.isNotEmpty)
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                        onPressed: _clearSelection,
                        icon: const Icon(Icons.clear),
                        label: const Text('Clear Selection'),
                      ),
                    ),
                ],
              ),
            ),

          // Summary Section
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            child: Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
                border: Border.all(
                  color:
                      Theme.of(context).colorScheme.primary.withOpacity(0.3),
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.primary,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      _buildSummary(),
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ),
            ),
          ),

          // Buttons
          Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () {
                      // Return form data to parent through onData callback
                      if (widget.onData != null) {
                        widget.onData!(_selectedTime, _selectedDate, _purposeController.text, _selectedRepeatDays);
                      } else if (widget.onSubmit != null) {
                        widget.onSubmit!();
                      }
                      // Pop after callback so parent can access form state if needed
                      Navigator.pop(context);
                    },
                    child: Text(widget.submitButtonLabel),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _buildSummary() {
    String purpose = _purposeController.text.isEmpty ? 'Untitled Alarm' : '"${_purposeController.text}"';
    String summary = '$purpose at ${_selectedTime.format(context)} on ${_formatDate(_selectedDate)}';

    if (_setRepeat && _selectedRepeatDays.isNotEmpty) {
      if (_selectedRepeatDays.length == 7) {
        summary += ' • Every day';
      } else if (_selectedRepeatDays.length == 5 &&
          !_selectedRepeatDays.contains(5) &&
          !_selectedRepeatDays.contains(6)) {
        summary += ' • Weekdays';
      } else if (_selectedRepeatDays.length == 2 &&
          _selectedRepeatDays.contains(5) &&
          _selectedRepeatDays.contains(6)) {
        summary += ' • Weekends';
      } else {
        final days = _selectedRepeatDays
            .map((i) => _daysOfWeek[i])
            .join(', ');
        summary += ' • $days';
      }
    }

    return summary;
  }

  // Expose getters for parent widget
  TimeOfDay get selectedTime => _selectedTime;
  DateTime get selectedDate => _selectedDate;
  String get purpose => _purposeController.text;
  List<int> get selectedRepeatDays => _selectedRepeatDays;
}
