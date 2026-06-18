/// Enhanced stopwatch screen with countdown timer support.
/// Shows minutes:seconds:milliseconds, with hours and days sections appearing as needed.
/// Includes countdown mode toggle for preset and custom times.

import 'package:flutter/material.dart';
import 'dart:async';

import '../../widgets/stopwatch_timer_display.dart';
import '../../widgets/stopwatch_preset_selector.dart';

class StopwatchScreen extends StatefulWidget {
  const StopwatchScreen({Key? key}) : super(key: key);

  @override
  State<StopwatchScreen> createState() => _StopwatchScreenState();
}

class _StopwatchScreenState extends State<StopwatchScreen> {
  late Stopwatch _stopwatch;
  Timer? _timer;
  int _elapsedMilliseconds = 0;
  
  // Countdown mode
  bool _isCountdownMode = false;
  int _countdownDurationMs = 0;
  
  bool _isRunning = false;

  // Custom timer controllers
  final _hoursController = TextEditingController();
  final _minutesController = TextEditingController();
  final _secondsController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = null;
  }

  @override
  void dispose() {
    _hoursController.dispose();
    _minutesController.dispose();
    _secondsController.dispose();
    _timer?.cancel();
    _stopwatch.stop();
    super.dispose();
  }

  void _startTimer() {
    if (_isRunning) return;
    
    _stopwatch.start();
    _isRunning = true;
    
    _timer = Timer.periodic(const Duration(milliseconds: 30), (timer) {
      if (!mounted) return;
      
      setState(() {
        _elapsedMilliseconds = _stopwatch.elapsedMilliseconds;
        
        // Auto stop countdown when reaching 0
        if (_isCountdownMode && 
            _elapsedMilliseconds >= _countdownDurationMs) {
          _pauseTimer();
          _showCountdownComplete();
        }
      });
    });
  }

  void _pauseTimer() {
    _stopwatch.stop();
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    setState(() {});
  }

  void _resetTimer() {
    _stopwatch.stop();
    _stopwatch.reset();
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    _elapsedMilliseconds = 0;
    _isCountdownMode = false;
    _countdownDurationMs = 0;
    setState(() {});
  }

  /// Sets the countdown time (without starting automatically)
  void _setPreset(int durationMs) {
    _stopwatch.stop();
    _stopwatch.reset();
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _isCountdownMode = true;
      _countdownDurationMs = durationMs;
      _elapsedMilliseconds = 0;
    });
  }

  /// Sets the countdown time and starts immediately
  void _startCustomTimer(int durationMs) {
    _stopwatch.stop();
    _stopwatch.reset();
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    setState(() {
      _isCountdownMode = true;
      _countdownDurationMs = durationMs;
      _elapsedMilliseconds = 0;
    });
    _startTimer();
  }

  void _showCountdownComplete() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('⏱️ Time\'s Up!'),
        content: const Text('Your countdown timer has finished.'),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _resetTimer();
            },
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  Widget _buildInputCard(String label, TextEditingController controller, String suffix) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(left: 4, bottom: 4),
          child: Text(
            label,
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
          ),
        ),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          textAlign: TextAlign.center,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          decoration: InputDecoration(
            hintText: '0',
            suffixText: suffix,
            contentPadding: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Stopwatch'),
        elevation: 0,
        actions: [
          if (_isCountdownMode)
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Chip(
                  label: const Text('Countdown'),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Timer Display
              Container(
                padding: const EdgeInsets.symmetric(vertical: 24),
                child: StopwatchTimerDisplay(
                  elapsedMilliseconds: _elapsedMilliseconds,
                  isCountdown: _isCountdownMode,
                  countdownDurationMs: _countdownDurationMs,
                ),
              ),
              
              const SizedBox(height: 24),

              // Mode indicator
              if (_isCountdownMode)
                Container(
                  margin: const EdgeInsets.only(bottom: 24),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    border: Border.all(color: Colors.orange.shade200),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.hourglass_bottom, color: Colors.orange.shade800),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Countdown mode set from preset/custom time.',
                          style: TextStyle(
                            color: Colors.orange.shade900,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

              // Control Buttons
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Start
                  _buildCircularButton(
                    icon: Icons.play_arrow,
                    color: Colors.green,
                    tooltip: 'Start',
                    onPressed: _isRunning ? null : _startTimer,
                  ),
                  const SizedBox(width: 24),
                  // Pause
                  _buildCircularButton(
                    icon: Icons.pause,
                    color: Colors.orange,
                    tooltip: 'Pause',
                    onPressed: _isRunning ? _pauseTimer : null,
                  ),
                  const SizedBox(width: 24),
                  // Restart
                  _buildCircularButton(
                    icon: Icons.restart_alt,
                    color: Colors.grey.shade600,
                    tooltip: 'Restart',
                    onPressed: _resetTimer,
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // Quick Presets Section
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Quick Presets',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _buildPresetChip('30 Seconds', 30000),
                      _buildPresetChip('1 Minute', 60000),
                      _buildPresetChip('5 Minutes', 300000),
                      _buildPresetChip('10 Minutes', 600000),
                    ],
                  ),
                ],
              ),

              const SizedBox(height: 36),

              // Custom Time Input
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Custom Timer',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _buildInputCard('Hours', _hoursController, 'h'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInputCard('Minutes', _minutesController, 'm'),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _buildInputCard('Seconds', _secondsController, 's'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        final hours = int.tryParse(_hoursController.text) ?? 0;
                        final minutes = int.tryParse(_minutesController.text) ?? 0;
                        final seconds = int.tryParse(_secondsController.text) ?? 0;

                        if (hours == 0 && minutes == 0 && seconds == 0) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please enter a valid time'),
                              behavior: SnackBarBehavior.floating,
                            ),
                          );
                          return;
                        }

                        final durationMs = (hours * 3600 + minutes * 60 + seconds) * 1000;
                        _startCustomTimer(durationMs);
                      },
                      icon: const Icon(Icons.timer_outlined),
                      label: const Text(
                        'Start Timer',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildCircularButton({
    required IconData icon,
    required Color color,
    required String tooltip,
    required VoidCallback? onPressed,
  }) {
    final bool isEnabled = onPressed != null;
    return Container(
      width: 68,
      height: 68,
      decoration: BoxDecoration(
        color: isEnabled ? color.withOpacity(0.15) : Colors.grey.shade100,
        shape: BoxShape.circle,
        border: Border.all(
          color: isEnabled ? color.withOpacity(0.5) : Colors.grey.shade300,
          width: 2,
        ),
      ),
      child: Center(
        child: IconButton(
          icon: Icon(icon),
          color: isEnabled ? color : Colors.grey.shade400,
          iconSize: 32,
          tooltip: tooltip,
          onPressed: onPressed,
        ),
      ),
    );
  }

  Widget _buildPresetChip(String label, int ms) {
    return ActionChip(
      avatar: const Icon(Icons.alarm, size: 16),
      label: Text(label),
      onPressed: () {
        _setPreset(ms);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$label preset loaded. Tap Start to begin.'),
            duration: const Duration(seconds: 2),
            behavior: SnackBarBehavior.floating,
          ),
        );
      },
    );
  }
}
