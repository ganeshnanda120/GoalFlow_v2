/// Tag input widget for adding and managing note tags.
/// Allows users to add tags by typing and provides visual representation.

import 'package:flutter/material.dart';

class TagInput extends StatefulWidget {
  final List<String> initialTags;
  final Function(List<String>) onTagsChanged;
  final int maxTags;

  const TagInput({
    Key? key,
    required this.initialTags,
    required this.onTagsChanged,
    this.maxTags = 10,
  }) : super(key: key);

  @override
  State<TagInput> createState() => _TagInputState();
}

class _TagInputState extends State<TagInput> {
  late List<String> _tags;
  late TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _tags = List.from(widget.initialTags);
    _controller = TextEditingController();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _addTag(String tag) {
    final trimmedTag = tag.trim().toLowerCase();
    if (trimmedTag.isEmpty) return;
    if (_tags.contains(trimmedTag)) return;
    if (_tags.length >= widget.maxTags) return;

    setState(() {
      _tags.add(trimmedTag);
      _controller.clear();
    });
    widget.onTagsChanged(_tags);
  }

  void _removeTag(String tag) {
    setState(() {
      _tags.remove(tag);
    });
    widget.onTagsChanged(_tags);
  }

  void _onTextSubmitted(String text) {
    if (text.contains(',')) {
      final parts = text.split(',');
      for (var part in parts) {
        _addTag(part.trim());
      }
    } else {
      _addTag(text);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Tag input field
        TextField(
          controller: _controller,
          decoration: InputDecoration(
            hintText: 'Add a tag and press Enter...',
            prefixIcon: const Icon(Icons.local_offer_outlined),
            suffixText: _tags.length < widget.maxTags
                ? '${_tags.length}/${widget.maxTags}'
                : 'Max reached',
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(8),
            ),
            filled: true,
            fillColor: Colors.grey[50],
          ),
          onSubmitted: _onTextSubmitted,
        ),

        const SizedBox(height: 12),

        // Tag display
        if (_tags.isNotEmpty)
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _tags.map((tag) {
              return Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary
                      .withOpacity(0.1),
                  border: Border.all(
                    color: Theme.of(context).colorScheme.primary,
                    width: 1,
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      tag,
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: () => _removeTag(tag),
                      child: Icon(
                        Icons.close,
                        size: 14,
                        color:
                            Theme.of(context).colorScheme.primary,
                      ),
                    ),
                  ],
                ),
              );
            }).toList(),
          )
        else
          Text(
            'No tags yet',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Colors.grey[500],
                ),
          ),
      ],
    );
  }
}
