import 'package:flutter/material.dart';
import 'package:polymarq_flutter_assessment/core/theme/theme.dart';

class TaskDescriptionPreview extends StatelessWidget {
  const TaskDescriptionPreview({
    super.key,
    required this.text,
    this.maxLines,
  });

  final String text;
  final int? maxLines;

  @override
  Widget build(BuildContext context) {
    final baseStyle = context.textTheme.bodyMedium?.copyWith(
      color: AppColors.inkSoft,
    );

    if (text.trim().isEmpty || baseStyle == null) {
      return Text('No description yet.', style: context.textTheme.bodyMedium);
    }

    return RichText(
      maxLines: maxLines,
      overflow: maxLines == null ? TextOverflow.visible : TextOverflow.ellipsis,
      text: TextSpan(
        style: baseStyle,
        children: _buildSpans(text.trim(), baseStyle),
      ),
    );
  }

  List<InlineSpan> _buildSpans(String source, TextStyle baseStyle) {
    final spans = <InlineSpan>[];
    final lines = source.split('\n');
    final tokenPattern = RegExp(r'(\*\*[^*]+\*\*|_[^_]+_)');

    for (var index = 0; index < lines.length; index++) {
      var line = lines[index];
      if (line.startsWith('- ')) {
        spans.add(
          TextSpan(
            text: '• ',
            style: baseStyle.copyWith(
              color: AppColors.ink,
              fontWeight: FontWeight.w700,
            ),
          ),
        );
        line = line.substring(2);
      }

      var cursor = 0;
      for (final match in tokenPattern.allMatches(line)) {
        if (match.start > cursor) {
          spans.add(TextSpan(text: line.substring(cursor, match.start)));
        }

        final token = match.group(0)!;
        if (token.startsWith('**')) {
          spans.add(
            TextSpan(
              text: token.substring(2, token.length - 2),
              style: baseStyle.copyWith(
                color: AppColors.ink,
                fontWeight: FontWeight.w700,
              ),
            ),
          );
        } else {
          spans.add(
            TextSpan(
              text: token.substring(1, token.length - 1),
              style: baseStyle.copyWith(fontStyle: FontStyle.italic),
            ),
          );
        }
        cursor = match.end;
      }

      if (cursor < line.length) {
        spans.add(TextSpan(text: line.substring(cursor)));
      }

      if (index != lines.length - 1) {
        spans.add(const TextSpan(text: '\n'));
      }
    }

    return spans;
  }
}
