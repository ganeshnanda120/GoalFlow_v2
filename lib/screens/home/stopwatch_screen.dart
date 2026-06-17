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

  @override
  void initState() {
    super.initState();
    _stopwatch = Stopwatch();
    _timer = null;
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
    _stopwatch.reset();
    _isRunning = false;
    _timer?.cancel();
    _timer = null;
    _elapsedMilliseconds = 0;
    _isCountdownMode = false;
    _countdownDurationMs = 0;
    setState(() {});
  }

  /// Starts a countdown from the specified duration in milliseconds
  void _startCountdown(int durationMs) {
    _resetTimer();
    setState(() {
      _isCountdownMode = true;
      _countdownDurationMs = durationMs;
    });
    _startTimer();
  }

  void _showPresetSelector() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) => StopwatchPresetSelector(
        onTimeSelected: (milliseconds, isCountdown) {
          _resetTimer();
          setState(() {
            _isCountdownMode = isCountdown;
            _countdownDurationMs = milliseconds;
          });
        },
      ),
    );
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

  Widget _buildCustomTimerInput() {
    final minutesController = TextEditingController();
    final secondsController = TextEditingController();

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: minutesController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Minutes',
                  hintText: '0',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: TextField(
                controller: secondsController,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: 'Seconds',
                  hintText: '0',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: () {
              final minutes = int.tryParse(minutesController.text) ?? 0;
              final seconds = int.tryParse(secondsController.text) ?? 0;

              if (minutes == 0 && seconds == 0) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please enter a valid time'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
                return;
              }

              // Calculate duration and start countdown
              final durationMs = (minutes * 60 + seconds) * 1000;
              Navigator.pop(context); // Close the modal
              _startCountdown(durationMs); // Start countdown immediately
            },
            style: ElevatedButton.styleFrom(
              backgroundColor:
                  Theme.of(context).colorScheme.primary,
            ),
            child: const Text('Start Custom Timer'),
          ),
        ),
      ],
    );
  }

  @override
  void dispose() {
    if (_isRunning) {
      _timer?.cancel();
    }
    _stopwatch.stop();
    super.dispose();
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
              padding: const EdgeInsets.all(16),
              child: Center(
                child: Chip(
                  label: const Text('Countdown Mode'),
                  backgroundColor: Theme.of(context)
                      .colorScheme
                      .primary
                      .withOpacity(0.2),
                  labelStyle: TextStyle(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              
              // Timer Display
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: StopwatchTimerDisplay(
                  elapsedMilliseconds: _elapsedMilliseconds,
                  isCountdown: _isCountdownMode,
                  countdownDurationMs: _countdownDurationMs,
                ),
              ),
              
              const SizedBox(height: 48),

              // Mode indicator
              if (_isCountdownMode)
                Container(
                  margin: const EdgeInsets.symmetric(horizontal: 16),
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    border: Border.all(color: Colors.orange[300]!),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.info_outline, color: Colors.orange[700]),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Counting down from ${(_countdownDurationMs ~/ 1000).toString()} seconds',
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(color: Colors.orange[900]),
                        ),
                      ),
                    ],
                  ),
                ),

              const SizedBox(height: 32),

              // Control Buttons
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: _isRunning ? null : _startTimer,
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('Start'),
                    ),
                    const SizedBox(width: 12),
                    ElevatedButton.icon(
                      onPressed: _isRunning ? _pauseTimer : null,
                      icon: const Icon(Icons.pause),
                      label: const Text('Pause'),
                    ),
                    const SizedBox(width: 12),
                    OutlinedButton.icon(
                      onPressed: _resetTimer,
                      icon: const Icon(Icons.restart_alt),
                      label: const Text('Reset'),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Quick Presets Section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Quick Presets',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    GridView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 2,
                        mainAxisSpacing: 8,
                        crossAxisSpacing: 8,
                      ),
                      itemCount: 4,
                      itemBuilder: (context, index) {
                        final presets = [
                          {'label': '30 sec', 'milliseconds': 30000},
                          {'label': '1 min', 'milliseconds': 60000},
                          {'label': '5 min', 'milliseconds': 300000},
                          {'label': '10 min', 'milliseconds': 600000},
                        ];
                        final preset = presets[index];
                        return ElevatedButton(
                          onPressed: () {
                            // Immediately start countdown from preset
                            _startCountdown(preset['milliseconds'] as int);
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Theme.of(context)
                                .colorScheme
                                .secondary
                                .withOpacity(0.8),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          child: Text(preset['label'] as String),
                        );
                      },
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Custom Time Input
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Custom Timer',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                    const SizedBox(height: 12),
                    _buildCustomTimerInput(),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Info section
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary
                        .withOpacity(0.05),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: Theme.of(context).colorScheme.primary
                          .withOpacity(0.2),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'How It Works',
                        style: Theme.of(context).textTheme.titleSmall
                            ?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 8),
                      _buildInfoBullet(
                        '📊 Shows minutes, seconds, milliseconds',
                      ),
                      _buildInfoBullet(
                        '⏰ Hours section appears at 60+ minutes',
                      ),
                      _buildInfoBullet(
                        '📅 Days section appears at 24+ hours',
                      ),
                      _buildInfoBullet(
                        '⏱️ Countdown mode with presets or custom time',
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInfoBullet(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        text,
        style: Theme.of(context).textTheme.bodySmall,
      ),
    );
  }
}
