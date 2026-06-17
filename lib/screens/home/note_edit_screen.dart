/// Note edit screen for editing an existing note.
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/notes_provider.dart';
import '../../widgets/note_editor.dart';

class NoteEditScreen extends StatefulWidget {
  final String noteId;
  const NoteEditScreen({Key? key, required this.noteId}) : super(key: key);

  @override
  State<NoteEditScreen> createState() => _NoteEditScreenState();
}

class _NoteEditScreenState extends State<NoteEditScreen> {
  late String _updatedTitle;
  late String _updatedContent;
  late List<String> _updatedTags;
  late String _updatedColor;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Edit Note'),
        elevation: 0,
      ),
      body: Consumer<NotesProvider>(
        builder: (context, provider, _) {
          final note = provider.getNoteById(widget.noteId);
          if (note == null) {
            return const Center(child: Text('Note not found'));
          }

          return SingleChildScrollView(
            child: NoteEditor(
              initialTitle: note.title,
              initialContent: note.content,
              initialTags: note.tags,
              initialColor: note.backgroundColor,
              createdAt: note.createdAt,
              updatedAt: note.updatedAt,
              saveButtonLabel: 'Update Note',
              onSave: (title, content, tags, color) async {
                try {
                  // Use the updated values from the editor
                  await provider.updateNote(
                    id: widget.noteId,
                    title: title,
                    content: content,
                    tags: tags,
                    backgroundColor: color,
                  );

                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(
                        content: Text('Note updated successfully!'),
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                    Navigator.pop(context);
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
            ),
          );
        },
      ),
    );
  }
}
