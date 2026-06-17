/// Text formatting utilities for rendering markdown-style formatted text.
/// Converts **bold**, _italic_, ~strikethrough~, and <u>underline</u> to RichText.

import 'package:flutter/material.dart';

class TextFormatter {
  static TextSpan parseFormattedText(String text, {TextStyle? baseStyle}) {
    baseStyle ??= const TextStyle();
    final spans = <TextSpan>[];
    int index = 0;

    while (index < text.length) {
      // Check for bold (**text**)
      if (text.startsWith('**', index) && index + 2 < text.length) {
        final closeIndex = text.indexOf('**', index + 2);
        if (closeIndex != -1) {
          final boldText = text.substring(index + 2, closeIndex);
          spans.add(TextSpan(
            text: boldText,
            style: baseStyle.copyWith(fontWeight: FontWeight.bold),
          ));
          index = closeIndex + 2;
          continue;
        }
      }

      // Check for italic (_text_)
      if (text.startsWith('_', index) && index + 1 < text.length) {
        final closeIndex = text.indexOf('_', index + 1);
        if (closeIndex != -1) {
          final italicText = text.substring(index + 1, closeIndex);
          spans.add(TextSpan(
            text: italicText,
            style: baseStyle.copyWith(fontStyle: FontStyle.italic),
          ));
          index = closeIndex + 1;
          continue;
        }
      }

      // Check for strikethrough (~text~)
      if (text.startsWith('~', index) && index + 1 < text.length) {
        final closeIndex = text.indexOf('~', index + 1);
        if (closeIndex != -1) {
          final strikeText = text.substring(index + 1, closeIndex);
          spans.add(TextSpan(
            text: strikeText,
            style: baseStyle.copyWith(
              decoration: TextDecoration.lineThrough,
            ),
          ));
          index = closeIndex + 1;
          continue;
        }
      }

      // Check for underline (<u>text</u>)
      if (text.startsWith('<u>', index) && index + 3 < text.length) {
        final closeIndex = text.indexOf('</u>', index + 3);
        if (closeIndex != -1) {
          final underlineText = text.substring(index + 3, closeIndex);
          spans.add(TextSpan(
            text: underlineText,
            style: baseStyle.copyWith(
              decoration: TextDecoration.underline,
            ),
          ));
          index = closeIndex + 4;
          continue;
        }
      }

      // Regular text
      int nextFormat = text.length;
      final patterns = [
        text.indexOf('**', index + 1),
        text.indexOf('_', index + 1),
        text.indexOf('~', index + 1),
        text.indexOf('<u>', index + 1),
      ];

      for (final pos in patterns) {
        if (pos != -1 && pos < nextFormat) {
          nextFormat = pos;
        }
      }

      final plainText = text.substring(index, nextFormat);
      if (plainText.isNotEmpty) {
        spans.add(TextSpan(text: plainText, style: baseStyle));
      }
      index = nextFormat;
    }

    return TextSpan(children: spans.isEmpty ? [TextSpan(text: text, style: baseStyle)] : spans);
  }

  static Widget renderFormattedText(
    String text, {
    TextStyle? style,
    TextAlign textAlign = TextAlign.start,
    int? maxLines,
    TextOverflow overflow = TextOverflow.clip,
  }) {
    final lines = text.split('\n');
    final children = <Widget>[];

    for (var i = 0; i < lines.length; i++) {
      final line = lines[i];
      var lineTextAlign = textAlign;
      var parsedLine = line;

      if (line.startsWith('<center>') && line.endsWith('</center>')) {
        lineTextAlign = TextAlign.center;
        parsedLine = line.substring(8, line.length - 9);
      } else if (line.startsWith('<right>') && line.endsWith('</right>')) {
        lineTextAlign = TextAlign.right;
        parsedLine = line.substring(7, line.length - 8);
      } else if (line.startsWith('<left>') && line.endsWith('</left>')) {
        lineTextAlign = TextAlign.left;
        parsedLine = line.substring(6, line.length - 7);
      } else if (line.startsWith('<justify>') && line.endsWith('</justify>')) {
        lineTextAlign = TextAlign.justify;
        parsedLine = line.substring(9, line.length - 10);
      } else if (line.contains('<center>') && line.contains('</center>')) {
        lineTextAlign = TextAlign.center;
        parsedLine = line.replaceAll('<center>', '').replaceAll('</center>', '');
      } else if (line.contains('<right>') && line.contains('</right>')) {
        lineTextAlign = TextAlign.right;
        parsedLine = line.replaceAll('<right>', '').replaceAll('</right>', '');
      } else if (line.contains('<left>') && line.contains('</left>')) {
        lineTextAlign = TextAlign.left;
        parsedLine = line.replaceAll('<left>', '').replaceAll('</left>', '');
      } else if (line.contains('<justify>') && line.contains('</justify>')) {
        lineTextAlign = TextAlign.justify;
        parsedLine = line.replaceAll('<justify>', '').replaceAll('</justify>', '');
      }

      children.add(
        Padding(
          padding: const EdgeInsets.only(bottom: 2.0),
          child: RichText(
            text: parseFormattedText(parsedLine, baseStyle: style),
            textAlign: lineTextAlign,
            maxLines: maxLines,
            overflow: overflow,
          ),
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: children,
    );
  }

  /// Strip markdown formatting for preview text
  static String stripFormatting(String text) {
    return text
        .replaceAll(RegExp(r'\*\*(.*?)\*\*'), r'$1') // Bold
        .replaceAll(RegExp(r'_(.*?)_'), r'$1') // Italic
        .replaceAll(RegExp(r'~(.*?)~'), r'$1') // Strikethrough
        .replaceAll(RegExp(r'<u>(.*?)</u>'), r'$1') // Underline
        .replaceAll(RegExp(r'</?(center|left|right|justify)>'), '') // Alignment
        .replaceAll('#', '')
        .replaceAll('`', '')
        .replaceAll('• ', '');
  }
}
