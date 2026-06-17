/// Daily notes/journal screen for date-wise journal entries.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

import '../../providers/daily_notes_provider.dart';

class DailyNotesScreen extends StatefulWidget {
  const DailyNotesScreen({Key? key}) : super(key: key);

  @override
  State<DailyNotesScreen> createState() => _DailyNotesScreenState();
}

class _DailyNotesScreenState extends State<DailyNotesScreen> {
  late DateTime _selectedDate;
  final _contentController = TextEditingController();
  String _selectedMood = '😊';
  String? _editingNoteId;

  final List<String> _moods = ['😊', '😢', '😡', '😴', '😍', '🤔', '😴', '🤗'];

  @override
  void initState() {
    super.initState();
    _selectedDate = DateTime.now();
  }

  @override
  void dispose() {
    _contentController.dispose();
    super.dispose();
  }

  void _resetForm() {
    _selectedDate = DateTime.now();
    _contentController.clear();
    _selectedMood = '😊';
    _editingNoteId = null;
  }

  void _saveNote(DailyNotesProvider provider) async {
    if (_contentController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter some content')),
      );
      return;
    }

    try {
      if (_editingNoteId != null) {
        // Update existing entry
        await provider.updateDailyNote(
          id: _editingNoteId!,
          date: _selectedDate,
          content: _contentController.text,
          mood: _selectedMood,
        );
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Entry updated successfully!')),
        );
      } else {
        // Check if entry exists for this date
        final existingEntry = provider.dailyNotes
            .where((note) =>
                note.date.year == _selectedDate.year &&
                note.date.month == _selectedDate.month &&
                note.date.day == _selectedDate.day)
            .firstOrNull;

        if (existingEntry != null) {
          // Update existing entry
          await provider.updateDailyNote(
            id: existingEntry.id,
            date: _selectedDate,
            content: _contentController.text,
            mood: _selectedMood,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entry updated successfully!')),
          );
        } else {
          // Create new entry
          await provider.createDailyNote(
            date: _selectedDate,
            content: _contentController.text,
            mood: _selectedMood,
          );
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Entry saved successfully!')),
          );
        }
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final dateFormat = DateFormat('MMM d, yyyy');

    return Scaffold(
      appBar: AppBar(
        title: const Text('Daily Notes'),
        elevation: 0,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          showDialog(
            context: context,
            builder: (context) => Consumer<DailyNotesProvider>(
              builder: (context, provider, _) {
                return StatefulBuilder(
                  builder: (context, setState) {
                    return AlertDialog(
                      title: const Text('Add Note'),
                      content: SingleChildScrollView(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Date picker
                            Card(
                              child: ListTile(
                                leading: const Icon(Icons.calendar_today),
                                title: Text(dateFormat.format(_selectedDate)),
                                trailing: const Icon(Icons.arrow_forward),
                                onTap: () async {
                                  final date = await showDatePicker(
                                    context: context,
                                    initialDate: _selectedDate,
                                    firstDate: DateTime(2020),
                                    lastDate: DateTime.now(),
                                  );
                                  if (date != null) {
                                    setState(() {
                                      _selectedDate = date;
                                      _contentController.clear();
                                      // Load existing note if available
                                      final existing = provider.dailyNotes
                                          .where((note) =>
                                              note.date.year == date.year &&
                                              note.date.month == date.month &&
                                              note.date.day == date.day)
                                          .firstOrNull;
                                      if (existing != null) {
                                        _contentController.text = existing.content;
                                        _selectedMood = existing.mood ?? '😊';
                                      }
                                    });
                                  }
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            // Mood selector
                            const Text(
                              'How are you feeling?',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            Wrap(
                              spacing: 8,
                              children: _moods
                                  .map((mood) => GestureDetector(
                                        onTap: () => setState(() => _selectedMood = mood),
                                        child: Container(
                                          padding: const EdgeInsets.all(8),
                                          decoration: BoxDecoration(
                                            border: Border.all(
                                              color: _selectedMood == mood
                                                  ? Theme.of(context).colorScheme.primary
                                                  : Colors.grey,
                                              width: _selectedMood == mood ? 2 : 1,
                                            ),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: Text(mood, style: const TextStyle(fontSize: 28)),
                                        ),
                                      ))
                                  .toList(),
                            ),
                            const SizedBox(height: 16),
                            // Note content
                            TextField(
                              controller: _contentController,
                              decoration: InputDecoration(
                                hintText: 'Write your thoughts...',
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                contentPadding: const EdgeInsets.all(12),
                              ),
                              maxLines: 5,
                            ),
                          ],
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () {
                            Navigator.pop(context);
                            _resetForm();
                          },
                          child: const Text('Cancel'),
                        ),
                        TextButton(
                          onPressed: () {
                            _saveNote(provider);
                            Navigator.pop(context);
                            _resetForm();
                          },
                          child: const Text('Save'),
                        ),
                      ],
                    );
                  },
                );
              },
            ),
          );
        },
        tooltip: 'Add Note',
        child: const Icon(Icons.add),
      ),
      body: Consumer<DailyNotesProvider>(
        builder: (context, dailyNotesProvider, _) {
          if (dailyNotesProvider.dailyNotes.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.book_outlined,
                      size: 80,
                      color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No notes yet',
                      style: Theme.of(context).textTheme.headlineSmall,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Tap + to add your first note',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
            );
          }

          // Sort notes by date descending
          final sortedNotes = List<dynamic>.from(dailyNotesProvider.dailyNotes)
            ..sort((a, b) => b.date.compareTo(a.date));

          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: sortedNotes.length,
            itemBuilder: (context, index) {
              final note = sortedNotes[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  leading: Text(
                    note.mood ?? '😊',
                    style: const TextStyle(fontSize: 28),
                  ),
                  title: Text(
                    dateFormat.format(note.date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    note.content,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      PopupMenuItem(
                        child: const Text('Edit'),
                        onTap: () {
                          _selectedDate = note.date;
                          _contentController.text = note.content;
                          _selectedMood = note.mood ?? '😊';
                          _editingNoteId = note.id;
                          Future.delayed(const Duration(milliseconds: 100), () {
                            showDialog(
                              context: context,
                              builder: (context) => Consumer<DailyNotesProvider>(
                                builder: (context, provider, _) {
                                  return StatefulBuilder(
                                    builder: (context, setState) {
                                      return AlertDialog(
                                        title: const Text('Edit Note'),
                                        content: SingleChildScrollView(
                                          child: Column(
                                            mainAxisSize: MainAxisSize.min,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Card(
                                                child: ListTile(
                                                  leading: const Icon(Icons.calendar_today),
                                                  title: Text(dateFormat.format(_selectedDate)),
                                                ),
                                              ),
                                              const SizedBox(height: 16),
                                              const Text(
                                                'How are you feeling?',
                                                style: TextStyle(fontWeight: FontWeight.bold),
                                              ),
                                              const SizedBox(height: 8),
                                              Wrap(
                                                spacing: 8,
                                                children: _moods
                                                    .map((mood) => GestureDetector(
                                                          onTap: () => setState(() => _selectedMood = mood),
                                                          child: Container(
                                                            padding: const EdgeInsets.all(8),
                                                            decoration: BoxDecoration(
                                                              border: Border.all(
                                                                color: _selectedMood == mood
                                                                    ? Theme.of(context).colorScheme.primary
                                                                    : Colors.grey,
                                                                width: _selectedMood == mood ? 2 : 1,
                                                              ),
                                                              borderRadius: BorderRadius.circular(12),
                                                            ),
                                                            child: Text(mood, style: const TextStyle(fontSize: 28)),
                                                          ),
                                                        ))
                                                    .toList(),
                                              ),
                                              const SizedBox(height: 16),
                                              TextField(
                                                controller: _contentController,
                                                decoration: InputDecoration(
                                                  hintText: 'Write your thoughts...',
                                                  border: OutlineInputBorder(
                                                    borderRadius: BorderRadius.circular(8),
                                                  ),
                                                  contentPadding: const EdgeInsets.all(12),
                                                ),
                                                maxLines: 5,
                                              ),
                                            ],
                                          ),
                                        ),
                                        actions: [
                                          TextButton(
                                            onPressed: () {
                                              Navigator.pop(context);
                                              _resetForm();
                                            },
                                            child: const Text('Cancel'),
                                          ),
                                          TextButton(
                                            onPressed: () {
                                              _saveNote(provider);
                                              Navigator.pop(context);
                                              _resetForm();
                                            },
                                            child: const Text('Save'),
                                          ),
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            );
                          });
                        },
                      ),
                      PopupMenuItem(
                        child: const Text('Delete'),
                        onTap: () {
                          showDialog(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: const Text('Delete Note'),
                              content: const Text('Are you sure you want to delete this note?'),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Cancel'),
                                ),
                                TextButton(
                                  onPressed: () {
                                    dailyNotesProvider.deleteDailyNote(note.id);
                                    Navigator.pop(context);
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      const SnackBar(content: Text('Note deleted')),
                                    );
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
                  ),
                  onTap: () {
                    // Show detailed view
                    showDialog(
                      context: context,
                      builder: (context) => AlertDialog(
                        title: Text(dateFormat.format(note.date)),
                        content: SingleChildScrollView(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                note.mood ?? '😊',
                                style: const TextStyle(fontSize: 40),
                              ),
                              const SizedBox(height: 16),
                              Text(note.content),
                            ],
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(context),
                            child: const Text('Close'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }
}
