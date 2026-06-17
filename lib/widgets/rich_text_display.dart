/// Rich text display widget for rendering formatted notes.
/// Parses markdown-style formatting (**, _, ~~, <u>, bullet points, etc.)

import 'package:flutter/material.dart';

class RichTextDisplay extends StatelessWidget {
  final String text;
  final TextStyle? baseStyle;
  final double? fontSize;
  final bool selectable;

  const RichTextDisplay({
    Key? key,
    required this.text,
    this.baseStyle,
    this.fontSize,
    this.selectable = true,
  }) : super(key: key);

  List<InlineSpan> _parseText(String input) {
    final spans = <InlineSpan>[];
    int i = 0;

    while (i < input.length) {
      // Check for bold (**text**)
      if (i + 1 < input.length && input[i] == '*' && input[i + 1] == '*') {
        final endIndex = input.indexOf('**', i + 2);
        if (endIndex != -1) {
          final boldText = input.substring(i + 2, endIndex);
          spans.add(
            TextSpan(
              text: boldText,
              style: (baseStyle ?? const TextStyle()).copyWith(
                fontWeight: FontWeight.bold,
                fontSize: fontSize,
              ),
            ),
          );
          i = endIndex + 2;
          continue;
        }
      }

      // Check for italic (_text_)
      if (input[i] == '_') {
        final endIndex = input.indexOf('_', i + 1);
        if (endIndex != -1 && endIndex > i + 1) {
          final italicText = input.substring(i + 1, endIndex);
          spans.add(
            TextSpan(
              text: italicText,
              style: (baseStyle ?? const TextStyle()).copyWith(
                fontStyle: FontStyle.italic,
                fontSize: fontSize,
              ),
            ),
          );
          i = endIndex + 1;
          continue;
        }
      }

      // Check for underline (<u>text</u>)
      if (i + 2 < input.length &&
          input.substring(i, i + 3) == '<u>' &&
          input.contains('</u>')) {
        final endIndex = input.indexOf('</u>', i + 3);
        final underlineText = input.substring(i + 3, endIndex);
        spans.add(
          TextSpan(
            text: underlineText,
            style: (baseStyle ?? const TextStyle()).copyWith(
              decoration: TextDecoration.underline,
              fontSize: fontSize,
            ),
          ),
        );
        i = endIndex + 4;
        continue;
      }

      // Check for strikethrough (~~text~~)
      if (i + 1 < input.length && input[i] == '~' && input[i + 1] == '~') {
        final endIndex = input.indexOf('~~', i + 2);
        if (endIndex != -1) {
          final strikeText = input.substring(i + 2, endIndex);
          spans.add(
            TextSpan(
              text: strikeText,
              style: (baseStyle ?? const TextStyle()).copyWith(
                decoration: TextDecoration.lineThrough,
                fontSize: fontSize,
              ),
            ),
          );
          i = endIndex + 2;
          continue;
        }
      }

      // Regular text
      final nextSpecialIndex = _findNextSpecial(input, i);
      final regularText = input.substring(i, nextSpecialIndex);
      spans.add(
        TextSpan(
          text: regularText,
          style: (baseStyle ?? const TextStyle()).copyWith(
            fontSize: fontSize,
          ),
        ),
      );
      i = nextSpecialIndex;
    }

    return spans;
  }

  int _findNextSpecial(String text, int startIndex) {
    int nextIndex = text.length;

    final patterns = ['**', '_', '<u>', '~~'];
    for (final pattern in patterns) {
      final index = text.indexOf(pattern, startIndex + 1);
      if (index != -1 && index < nextIndex) {
        nextIndex = index;
      }
    }

    return nextIndex;
  }

  @override
  Widget build(BuildContext context) {
    final spans = _parseText(text);

    if (selectable) {
      return SelectableText.rich(
        TextSpan(children: spans),
      );
    } else {
      return Text.rich(
        TextSpan(children: spans),
      );
    }
  }
}
