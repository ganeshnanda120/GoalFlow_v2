/// Stopwatch preset selector widget for quick time selection.
/// Provides preset times and custom time input.

import 'package:flutter/material.dart';

class StopwatchPresetSelector extends StatefulWidget {
  final Function(int /* milliseconds */, bool /* isCountdown */) onTimeSelected;
  final bool showCountdown;

  const StopwatchPresetSelector({
    Key? key,
    required this.onTimeSelected,
    this.showCountdown = false,
  }) : super(key: key);

  @override
  State<StopwatchPresetSelector> createState() =>
      _StopwatchPresetSelectorState();
}

class _StopwatchPresetSelectorState extends State<StopwatchPresetSelector> {
  bool _isCountdown = false;
  final _customMinutesController = TextEditingController();
  final _customSecondsController = TextEditingController();

  final List<Map<String, dynamic>> _presets = [
    {'label': '30 sec', 'milliseconds': 30000, 'showCountdown': true},
    {'label': '1 min', 'milliseconds': 60000, 'showCountdown': true},
    {'label': '5 min', 'milliseconds': 300000, 'showCountdown': true},
    {'label': '10 min', 'milliseconds': 600000, 'showCountdown': true},
  ];

  @override
  void dispose() {
    _customMinutesController.dispose();
    _customSecondsController.dispose();
    super.dispose();
  }

  void _selectPreset(int milliseconds, bool enableCountdown) {
    widget.onTimeSelected(milliseconds, enableCountdown);
    Navigator.pop(context);
  }

  void _selectCustomTime() {
    final minutes = int.tryParse(_customMinutesController.text) ?? 0;
    final seconds = int.tryParse(_customSecondsController.text) ?? 0;

    if (minutes == 0 && seconds == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid time'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    final totalMilliseconds = (minutes * 60 + seconds) * 1000;
    widget.onTimeSelected(totalMilliseconds, _isCountdown);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          left: 16,
          right: 16,
          top: 16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Text(
              'Select Timer Duration',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 16),

            // Countdown toggle (visible by default since presets enable it)
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Row(
                    children: [
                      Icon(
                        Icons.hourglass_bottom,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                      const SizedBox(width: 12),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Countdown Mode',
                            style: Theme.of(context).textTheme.titleSmall
                                ?.copyWith(
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Text(
                            'Count down from selected time',
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                              color: Colors.grey[600],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Switch(
                    value: _isCountdown,
                    onChanged: (value) {
                      setState(() => _isCountdown = value);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Preset Times
            Text(
              'Quick Presets',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                childAspectRatio: 2.5,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
              ),
              itemCount: _presets.length,
              itemBuilder: (context, index) {
                final preset = _presets[index];
                return ElevatedButton(
                  onPressed: () {
                    _selectPreset(preset['milliseconds'], _isCountdown);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Theme.of(context)
                        .colorScheme
                        .primary
                        .withOpacity(0.1),
                    foregroundColor:
                        Theme.of(context).colorScheme.primary,
                  ),
                  child: Text(preset['label']),
                );
              },
            ),
            const SizedBox(height: 16),

            // Custom Time
            Text(
              'Custom Time',
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _customMinutesController,
                    decoration: InputDecoration(
                      labelText: 'Minutes',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      suffixText: 'm',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _customSecondsController,
                    decoration: InputDecoration(
                      labelText: 'Seconds',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      filled: true,
                      fillColor: Colors.grey[50],
                      suffixText: 's',
                    ),
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // Action Buttons
            Row(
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
                    onPressed: _selectCustomTime,
                    child: const Text('Set Custom Time'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
