import 'package:flutter/material.dart';

/// Highlight color for `(tuỳ chọn)` / `optional` markers across forms and modals.
const Color kOptionalLabelColor = Color(0xFFD97706);

final RegExp _optionalMarkerPattern = RegExp(
  r'\(\s*(?:tuỳ chọn|tùy chọn|không bắt buộc|optional)\s*\)|\b(?:tuỳ chọn|tùy chọn|không bắt buộc|optional)\b',
  caseSensitive: false,
);

/// Builds a [TextSpan] tree where `(tuỳ chọn)` / `tuỳ chọn` / `optional`
/// markers are highlighted with [kOptionalLabelColor].
TextSpan buildOptionalTextSpan(
  String text, {
  TextStyle? style,
  Color highlightColor = kOptionalLabelColor,
}) {
  final matches = _optionalMarkerPattern.allMatches(text).toList();
  if (matches.isEmpty) {
    return TextSpan(text: text, style: style);
  }
  final spans = <TextSpan>[];
  var start = 0;
  for (final m in matches) {
    if (m.start > start) {
      spans.add(TextSpan(text: text.substring(start, m.start)));
    }
    spans.add(
      TextSpan(
        text: m.group(0),
        style: TextStyle(
          color: highlightColor,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
    start = m.end;
  }
  if (start < text.length) {
    spans.add(TextSpan(text: text.substring(start)));
  }
  return TextSpan(style: style, children: spans);
}

/// Renders [text] while coloring any `(tuỳ chọn)` / `tuỳ chọn` / `optional`
/// segment so optional fields stand out consistently across the app.
class OptionalText extends StatelessWidget {
  const OptionalText(
    this.text, {
    super.key,
    this.style,
    this.maxLines,
    this.overflow,
    this.textAlign,
    this.highlightColor = kOptionalLabelColor,
  });

  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow? overflow;
  final TextAlign? textAlign;
  final Color highlightColor;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      buildOptionalTextSpan(
        text,
        style: style,
        highlightColor: highlightColor,
      ),
      maxLines: maxLines,
      overflow: overflow,
      textAlign: textAlign,
    );
  }
}
