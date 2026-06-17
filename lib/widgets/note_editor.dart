/// Rich note editor widget.
/// Provides comprehensive note editing with formatting, tags, colors, and timestamps.

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'text_formatting_toolbar.dart';
import 'tag_input.dart';

class NoteEditor extends StatefulWidget {
  final String? initialTitle;
  final String? initialContent;
  final List<String>? initialTags;
  final String? initialColor;
  final DateTime? createdAt;
  final DateTime? updatedAt;
  final Function(String title, String content, List<String> tags, String color) onSave;
  final String saveButtonLabel;

  const NoteEditor({
    Key? key,
    this.initialTitle,
    this.initialContent,
    this.initialTags,
    this.initialColor,
    this.createdAt,
    this.updatedAt,
    required this.onSave,
    this.saveButtonLabel = 'Save Note',
  }) : super(key: key);

  @override
  State<NoteEditor> createState() => _NoteEditorState();
}

class _NoteEditorState extends State<NoteEditor> {
  late TextEditingController _titleController;
  late TextEditingController _contentController;
  late List<String> _selectedTags;
  late String _selectedColor;

  final List<Color> _colorOptions = [
    Colors.white,
    Colors.amber[50]!,
    Colors.pink[50]!,
    Colors.blue[50]!,
    Colors.green[50]!,
    Colors.purple[50]!,
  ];

  final FocusNode _contentFocusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.initialTitle ?? '');
    _contentController = TextEditingController(text: widget.initialContent ?? '');
    _selectedTags = List.from(widget.initialTags ?? []);
    _selectedColor = widget.initialColor ?? '#FFFFFF';
  }

  @override
  void dispose() {
    _titleController.dispose();
    _contentController.dispose();
    _contentFocusNode.dispose();
    super.dispose();
  }

  String _getColorHex(Color color) {
    return '#${color.value.toRadixString(16).padLeft(8, '0').substring(2)}';
  }

  String _formatDateTime(DateTime? dateTime) {
    if (dateTime == null) return '';
    return DateFormat('MMM d, yyyy HH:mm').format(dateTime);
  }

  String _getTimestampLabel() {
    if (widget.createdAt == null) {
      return 'New note';
    }

    if (widget.updatedAt != null &&
        widget.updatedAt != widget.createdAt) {
      return 'Edited ${_formatDateTime(widget.updatedAt)}';
    }

    return 'Created ${_formatDateTime(widget.createdAt)}';
  }

  void _submitNote() {
    if (_titleController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Title is required'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Call onSave with updated data
    widget.onSave(
      _titleController.text,
      _contentController.text,
      _selectedTags,
      _selectedColor,
    );
    
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with timestamp
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.primary.withOpacity(0.05),
              border: Border(
                bottom: BorderSide(
                  color: Colors.grey[200]!,
                ),
              ),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Create Note',
                      style: Theme.of(context).textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _getTimestampLabel(),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
              ],
            ),
          ),

          // Title input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Title',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _titleController,
                  decoration: InputDecoration(
                    hintText: 'Enter note title...',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    prefixIcon: const Icon(Icons.note_outlined),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ],
            ),
          ),

          // Color picker
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Note Color',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: _colorOptions.map((color) {
                    final hexColor = _getColorHex(color);
                    final isSelected = _selectedColor == hexColor;
                    return GestureDetector(
                      onTap: () {
                        setState(() => _selectedColor = hexColor);
                      },
                      child: Container(
                        margin: const EdgeInsets.only(right: 8),
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: color,
                          border: Border.all(
                            color: isSelected
                                ? Theme.of(context).colorScheme.primary
                                : Colors.grey[300]!,
                            width: isSelected ? 3 : 1,
                          ),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: isSelected
                            ? Icon(
                                Icons.check,
                                color:
                                    Theme.of(context).colorScheme.primary,
                                size: 20,
                              )
                            : null,
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Text formatting toolbar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.grey[100],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey[300]!),
              ),
              child: TextFormattingToolbar(
                controller: _contentController,
                onBold: () => setState(() {}),
                onItalic: () => setState(() {}),
                onUnderline: () => setState(() {}),
                onBulletPoint: () => setState(() {}),
                onStrikethrough: () => setState(() {}),
                onNumberedList: () => setState(() {}),
                onAlignLeft: () => setState(() {}),
                onAlignCenter: () => setState(() {}),
                onAlignRight: () => setState(() {}),
                onAlignJustify: () => setState(() {}),
              ),
            ),
          ),

          const SizedBox(height: 12),

          // Content input
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Content',
                      style: Theme.of(context).textTheme.titleSmall
                          ?.copyWith(fontWeight: FontWeight.w600),
                    ),
                    Text(
                      '${_contentController.text.length} characters',
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: Colors.grey[600]),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _contentController,
                  focusNode: _contentFocusNode,
                  decoration: InputDecoration(
                    hintText:
                        'Write your note here...\nUse the toolbar above for formatting',
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  maxLines: 10,
                  minLines: 6,
                  onChanged: (value) => setState(() {}),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),

          // Tags
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Tags',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 8),
                TagInput(
                  initialTags: _selectedTags,
                  onTagsChanged: (tags) {
                    setState(() => _selectedTags = tags);
                  },
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          // Action buttons
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text('Discard'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _submitNote,
                    child: Text(widget.saveButtonLabel),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 16),
        ],
      ),
    );
  }
}
