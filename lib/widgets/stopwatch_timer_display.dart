/// Stopwatch timer display widget that shows time with dynamic sections.
/// Shows minutes:seconds:milliseconds by default.
/// Shows hours when >= 60 minutes, and days when >= 24 hours.

import 'package:flutter/material.dart';

class StopwatchTimerDisplay extends StatelessWidget {
  final int elapsedMilliseconds;
  final bool isCountdown;
  final int? countdownDurationMs;

  const StopwatchTimerDisplay({
    Key? key,
    required this.elapsedMilliseconds,
    this.isCountdown = false,
    this.countdownDurationMs,
  }) : super(key: key);

  Map<String, int> _calculateTimeComponents(int totalMs) {
    final milliseconds = (totalMs ~/ 10) % 100; // centiseconds
    final seconds = (totalMs ~/ 1000) % 60;
    final minutes = (totalMs ~/ (1000 * 60)) % 60;
    final hours = (totalMs ~/ (1000 * 60 * 60)) % 24;
    final days = (totalMs ~/ (1000 * 60 * 60 * 24));

    return {
      'days': days,
      'hours': hours,
      'minutes': minutes,
      'seconds': seconds,
      'milliseconds': milliseconds,
    };
  }

  @override
  Widget build(BuildContext context) {
    final timeMs = isCountdown && countdownDurationMs != null
        ? (countdownDurationMs! - elapsedMilliseconds).clamp(0, countdownDurationMs!)
        : elapsedMilliseconds;

    final components = _calculateTimeComponents(timeMs.abs());
    final days = components['days']!;
    final hours = components['hours']!;
    final minutes = components['minutes']!;
    final seconds = components['seconds']!;
    final milliseconds = components['milliseconds']!;

    return FittedBox(
      fit: BoxFit.scaleDown,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Day section (only shown if days > 0)
          if (days > 0)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _buildTimeSection(
                context,
                days,
                'day${days == 1 ? '' : 's'}',
                timeMs,
              ),
            ),
  
          // Main time display
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              // Hour section (only shown if hours > 0 or days > 0)
              if (hours > 0 || days > 0) ...[
                _buildTimeUnit(context, hours, 'h'),
                const SizedBox(width: 8),
                Text(
                  ':',
                  style: Theme.of(context).textTheme.displayLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).colorScheme.primary,
                      ),
                ),
                const SizedBox(width: 8),
              ],
  
              // Minutes
              _buildTimeUnit(context, minutes, 'm'),
              const SizedBox(width: 8),
              Text(
                ':',
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
              ),
              const SizedBox(width: 8),
  
              // Seconds
              _buildTimeUnit(context, seconds, 's'),
              const SizedBox(width: 8),
  
              // Milliseconds (smaller size)
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    milliseconds.toString().padLeft(2, '0'),
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          fontFamily: 'monospace',
                        ),
                  ),
                  Text(
                    'ms',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildTimeUnit(
    BuildContext context,
    int value,
    String label,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Text(
          value.toString().padLeft(2, '0'),
          style: Theme.of(context).textTheme.displayLarge?.copyWith(
                fontWeight: FontWeight.bold,
                fontFamily: 'monospace',
              ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelMedium?.copyWith(
                color: Colors.grey[600],
              ),
        ),
      ],
    );
  }

  Widget _buildTimeSection(
    BuildContext context,
    int value,
    String label,
    int totalMs,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.calendar_today,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 8),
          Text(
            '$value ${label.toLowerCase()}',
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
          ),
        ],
      ),
    );
  }
}
