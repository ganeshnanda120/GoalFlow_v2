/// Day selector widget for selecting dates.
/// Provides an interactive date picker with visual feedback.

import 'package:flutter/material.dart';

class DaySelector extends StatefulWidget {
  final DateTime selectedDate;
  final ValueChanged<DateTime> onDateChanged;
  final int daysToShow; // Number of days to show in the selector

  const DaySelector({
    Key? key,
    required this.selectedDate,
    required this.onDateChanged,
    this.daysToShow = 7,
  }) : super(key: key);

  @override
  State<DaySelector> createState() => _DaySelectorState();
}

class _DaySelectorState extends State<DaySelector> {
  late DateTime _currentDate;

  @override
  void initState() {
    super.initState();
    _currentDate = widget.selectedDate;
  }

  /// Get list of dates to display
  List<DateTime> _getDatesToShow() {
    final List<DateTime> dates = [];
    final startDate = _currentDate.subtract(Duration(days: widget.daysToShow ~/ 2));
    for (int i = 0; i < widget.daysToShow; i++) {
      dates.add(startDate.add(Duration(days: i)));
    }
    return dates;
  }

  /// Check if two dates are the same day
  bool _isSameDay(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }

  @override
  Widget build(BuildContext context) {
    final datesToShow = _getDatesToShow();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Select Date',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              TextButton(
                onPressed: () {
                  setState(() {
                    _currentDate = DateTime.now();
                    widget.onDateChanged(_currentDate);
                  });
                },
                child: const Text('Today'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        SizedBox(
          height: 100,
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            scrollDirection: Axis.horizontal,
            itemCount: datesToShow.length,
            itemBuilder: (context, index) {
              final date = datesToShow[index];
              final isSelected = _isSameDay(date, _currentDate);
              final isToday = _isSameDay(date, DateTime.now());

              return GestureDetector(
                onTap: () {
                  setState(() {
                    _currentDate = date;
                    widget.onDateChanged(date);
                  });
                },
                child: Container(
                  width: 70,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? Theme.of(context).colorScheme.primary
                        : isToday
                            ? Theme.of(context).colorScheme.primary.withOpacity(0.1)
                            : Colors.transparent,
                    border: Border.all(
                      color: isSelected
                          ? Theme.of(context).colorScheme.primary
                          : Colors.grey[300]!,
                      width: 2,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        _getDayName(date.weekday),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: isSelected ? Colors.white : null,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        date.day.toString(),
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              color: isSelected ? Colors.white : null,
                              fontWeight: FontWeight.bold,
                            ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  /// Get day name abbreviation
  String _getDayName(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}
