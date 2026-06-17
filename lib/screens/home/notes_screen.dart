import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/notes_provider.dart';
import '../../widgets/note_card.dart';
import '../../widgets/note_editor.dart';
import '../../config/routes.dart';

class NotesScreen extends StatefulWidget {
  const NotesScreen({Key? key}) : super(key: key);

  @override
  State<NotesScreen> createState() => _NotesScreenState();
}

class _NotesScreenState extends State<NotesScreen> {
  bool _isSelectionMode = false;
  Set<String> _selectedNoteIds = {};

  @override
  void dispose() {
    super.dispose();
  }

  void _toggleSelectionMode() {
    setState(() {
      _isSelectionMode = !_isSelectionMode;
      if (!_isSelectionMode) {
        _selectedNoteIds.clear();
      }
    });
  }

  void _toggleNoteSelection(String noteId) {
    setState(() {
      if (_selectedNoteIds.contains(noteId)) {
        _selectedNoteIds.remove(noteId);
      } else {
        _selectedNoteIds.add(noteId);
      }
    });
  }

  void _selectAllNotes(List<String> noteIds) {
    setState(() {
      if (_selectedNoteIds.length == noteIds.length) {
        _selectedNoteIds.clear();
      } else {
        _selectedNoteIds = Set.from(noteIds);
      }
    });
  }

  Future<void> _deleteSelectedNotes(
    BuildContext context,
    NotesProvider provider,
  ) async {
    if (_selectedNoteIds.isEmpty) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Notes'),
        content: Text(
          'Are you sure you want to delete ${_selectedNoteIds.length} note(s)? This action cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            style: TextButton.styleFrom(
              foregroundColor: Colors.red,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        final deleteCount = _selectedNoteIds.length;
        for (final noteId in _selectedNoteIds) {
          await provider.deleteNote(noteId);
        }

        setState(() {
          _selectedNoteIds.clear();
          _isSelectionMode = false;
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Deleted $deleteCount note(s)'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error: $e'),
              behavior: SnackBarBehavior.floating,
            ),
          );
        }
      }
    }
  }

  void _showNoteEditor({required NotesProvider provider}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: NoteEditor(
          onSave: (title, content, tags, color) async {
            try {
              await provider.createNote(
                title: title,
                content: content,
                tags: tags,
                backgroundColor: color,
              );
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Note created successfully!'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            } catch (e) {
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error: $e'),
                    behavior: SnackBarBehavior.floating,
                  ),
                );
              }
            }
          },
          saveButtonLabel: 'Create Note',
        ),
      ),
    ).then((result) async {
      if (result != null) {
        try {
          await provider.createNote(
            title: result['title'],
            content: result['content'],
            tags: result['tags'],
            backgroundColor: result['color'],
          );

          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Note "${result['title']}" created'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        } catch (e) {
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('Error: $e'),
                behavior: SnackBarBehavior.floating,
              ),
            );
          }
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(context),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showNoteEditor(provider: context.read<NotesProvider>()),
        child: const Icon(Icons.add),
      ),
      body: Consumer<NotesProvider>(
        builder: (context, notesProvider, _) {
          if (notesProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          final notes = notesProvider.notes;

          if (notes.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.note_outlined,
                    size: 64,
                    color: Colors.grey[400],
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No notes yet',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Tap + button to create your first note',
                    style: Theme.of(context).textTheme.bodyMedium
                        ?.copyWith(color: Colors.grey[600]),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            itemCount: notes.length,
            padding: const EdgeInsets.only(
              top: 8,
              bottom: 80,
              left: 8,
              right: 8,
            ),
            itemBuilder: (context, index) {
              final note = notes[index];
              final isSelected = _selectedNoteIds.contains(note.id);

              return NoteCard(
                note: note,
                isSelected: isSelected,
                isSelectionMode: _isSelectionMode,
                onSelectionChanged: (selected) {
                  _toggleNoteSelection(note.id);
                },
                onTap: () {
                  // Show note detail view
                  Navigator.pushNamed(
                    context,
                    AppRoutes.noteDetail,
                    arguments: note.id,
                  );
                },
                onLongPress: () {
                  if (!_isSelectionMode) {
                    _toggleSelectionMode();
                    _toggleNoteSelection(note.id);
                  }
                },
                onEdit: () {
                  // Navigate to edit screen
                  Navigator.pushNamed(
                    context,
                    AppRoutes.noteEdit,
                    arguments: note.id,
                  ).then((_) {
                    // Refresh the list after editing
                    setState(() {});
                  });
                },
              );
            },
          );
        },
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(BuildContext context) {
    if (_isSelectionMode) {
      final notesProvider = context.read<NotesProvider>();
      final totalNotes =
          notesProvider.notes.map((n) => n.id).toList();
      final allSelected = _selectedNoteIds.length == totalNotes.length;

      return AppBar(
        title: Text('${_selectedNoteIds.length} selected'),
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: _toggleSelectionMode,
        ),
        actions: [
          Tooltip(
            message: allSelected ? 'Deselect All' : 'Select All',
            child: IconButton(
              icon: Icon(
                allSelected
                    ? Icons.deselect
                    : Icons.select_all,
              ),
              onPressed: () =>
                  _selectAllNotes(totalNotes),
            ),
          ),
          if (_selectedNoteIds.isNotEmpty)
            Tooltip(
              message: 'Delete Selected',
              child: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () =>
                    _deleteSelectedNotes(context, notesProvider),
              ),
            ),
        ],
      );
    }

    return AppBar(
      title: const Text('My Notes'),
      centerTitle: false,
      elevation: 0,
    );
  }
}
