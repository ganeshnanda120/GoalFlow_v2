/// Text formatting toolbar for rich text editing.
/// Provides buttons for bold, italic, bullet points, and other formatting.

import 'package:flutter/material.dart';

class TextFormattingToolbar extends StatelessWidget {
  final TextEditingController controller;
  final VoidCallback onBold;
  final VoidCallback onItalic;
  final VoidCallback onUnderline;
  final VoidCallback onBulletPoint;
  final VoidCallback onStrikethrough;
  final VoidCallback onNumberedList;
  final VoidCallback? onAlignLeft;
  final VoidCallback? onAlignCenter;
  final VoidCallback? onAlignRight;
  final VoidCallback? onAlignJustify;

  const TextFormattingToolbar({
    Key? key,
    required this.controller,
    required this.onBold,
    required this.onItalic,
    required this.onUnderline,
    required this.onBulletPoint,
    required this.onStrikethrough,
    required this.onNumberedList,
    this.onAlignLeft,
    this.onAlignCenter,
    this.onAlignRight,
    this.onAlignJustify,
  }) : super(key: key);

  void _applyFormatting(String prefix, String suffix) {
    final text = controller.text;
    final selection = controller.selection;

    if (selection.start < 0) return;

    final selectedText =
        text.substring(selection.start, selection.end);
    final newText = text.replaceRange(
      selection.start,
      selection.end,
      '$prefix$selectedText$suffix',
    );

    controller.value = controller.value.copyWith(
      text: newText,
      selection: TextSelection(
        baseOffset: selection.start + prefix.length,
        extentOffset: selection.start + prefix.length + selectedText.length,
      ),
    );
  }

  void _insertAtCursor(String text) {
    final currentText = controller.text;
    final cursorPos = controller.selection.baseOffset;

    if (cursorPos < 0) {
      controller.text = currentText + text;
      return;
    }

    final newText = currentText.substring(0, cursorPos) +
        text +
        currentText.substring(cursorPos);

    controller.value = controller.value.copyWith(
      text: newText,
      selection: TextSelection.fromPosition(
        TextPosition(offset: cursorPos + text.length),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          // Bold
          _buildFormatButton(
            icon: Icons.format_bold,
            tooltip: 'Bold',
            onPressed: () {
              _applyFormatting('**', '**');
              onBold();
            },
          ),

          // Italic
          _buildFormatButton(
            icon: Icons.format_italic,
            tooltip: 'Italic',
            onPressed: () {
              _applyFormatting('_', '_');
              onItalic();
            },
          ),

          // Underline
          _buildFormatButton(
            icon: Icons.format_underlined,
            tooltip: 'Underline',
            onPressed: () {
              _applyFormatting('<u>', '</u>');
              onUnderline();
            },
          ),

          // Strikethrough
          _buildFormatButton(
            icon: Icons.strikethrough_s,
            tooltip: 'Strikethrough',
            onPressed: () {
              _applyFormatting('~~', '~~');
              onStrikethrough();
            },
          ),

          const SizedBox(width: 4),
          _buildDivider(),
          const SizedBox(width: 4),

          // Align Left
          _buildFormatButton(
            icon: Icons.format_align_left,
            tooltip: 'Align Left',
            onPressed: () {
              _applyFormatting('<left>', '</left>');
              onAlignLeft?.call();
            },
          ),

          // Align Center
          _buildFormatButton(
            icon: Icons.format_align_center,
            tooltip: 'Align Center',
            onPressed: () {
              _applyFormatting('<center>', '</center>');
              onAlignCenter?.call();
            },
          ),

          // Align Right
          _buildFormatButton(
            icon: Icons.format_align_right,
            tooltip: 'Align Right',
            onPressed: () {
              _applyFormatting('<right>', '</right>');
              onAlignRight?.call();
            },
          ),

          // Align Justify
          _buildFormatButton(
            icon: Icons.format_align_justify,
            tooltip: 'Align Justify',
            onPressed: () {
              _applyFormatting('<justify>', '</justify>');
              onAlignJustify?.call();
            },
          ),

          const SizedBox(width: 4),
          _buildDivider(),
          const SizedBox(width: 4),

          // Bullet Point
          _buildFormatButton(
            icon: Icons.format_list_bulleted,
            tooltip: 'Bullet Point',
            onPressed: () {
              final text = controller.text;
              final cursorPos = controller.selection.baseOffset;

              String newText;
              if (cursorPos == 0 || text[cursorPos - 1] == '\n') {
                newText = text.substring(0, cursorPos) +
                    '• ' +
                    text.substring(cursorPos);
              } else {
                newText = text.substring(0, cursorPos) +
                    '\n• ' +
                    text.substring(cursorPos);
              }

              controller.value = controller.value.copyWith(
                text: newText,
                selection: TextSelection.fromPosition(
                  TextPosition(offset: cursorPos + 2),
                ),
              );
              onBulletPoint();
            },
          ),

          // Numbered List
          _buildFormatButton(
            icon: Icons.format_list_numbered,
            tooltip: 'Numbered List',
            onPressed: () {
              final text = controller.text;
              final cursorPos = controller.selection.baseOffset;

              String newText;
              if (cursorPos == 0 || text[cursorPos - 1] == '\n') {
                newText = text.substring(0, cursorPos) +
                    '1. ' +
                    text.substring(cursorPos);
              } else {
                newText = text.substring(0, cursorPos) +
                    '\n1. ' +
                    text.substring(cursorPos);
              }

              controller.value = controller.value.copyWith(
                text: newText,
                selection: TextSelection.fromPosition(
                  TextPosition(offset: cursorPos + 3),
                ),
              );
              onNumberedList();
            },
          ),

          const SizedBox(width: 4),
          _buildDivider(),
          const SizedBox(width: 4),

          // Heading
          _buildFormatButton(
            icon: Icons.text_fields,
            tooltip: 'Heading',
            onPressed: () {
              _applyFormatting('# ', '');
            },
          ),

          // Code
          _buildFormatButton(
            icon: Icons.code,
            tooltip: 'Code',
            onPressed: () {
              _applyFormatting('`', '`');
            },
          ),

          // Quote
          _buildFormatButton(
            icon: Icons.format_quote,
            tooltip: 'Quote',
            onPressed: () {
              _insertAtCursor('> ');
            },
          ),
        ],
      ),
    );
  }

  Widget _buildFormatButton({
    required IconData icon,
    required String tooltip,
    required VoidCallback onPressed,
  }) {
    return SizedBox(
      width: 40,
      height: 40,
      child: Tooltip(
        message: tooltip,
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: onPressed,
            borderRadius: BorderRadius.circular(8),
            focusNode: FocusNode(canRequestFocus: false),
            child: Icon(
              icon,
              size: 18,
              color: Colors.grey[700],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDivider() {
    return Container(
      width: 1,
      height: 24,
      color: Colors.grey[300],
    );
  }
}
