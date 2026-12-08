import 'package:material_ui/material_ui.dart';

import '../../../theme/app_theme.dart';

class SpoilerText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final int? maxLines;
  final TextOverflow overflow;

  const SpoilerText({
    super.key,
    required this.text,
    this.style,
    this.maxLines,
    this.overflow = TextOverflow.clip,
  });

  @override
  State<SpoilerText> createState() => _SpoilerTextState();
}

class _SpoilerTextState extends State<SpoilerText> {
  final Map<int, bool> _revealedSpoilers = {};

  static final RegExp _urlRegExp = RegExp(r'\[url=[^\]]+\]');
  static final _spoilerRegExp = RegExp(
    r'\[spoiler\](.*?)\[/spoiler\]',
    dotAll: true,
  );

  @override
  void didUpdateWidget(covariant SpoilerText oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.text != oldWidget.text) {
      _revealedSpoilers.clear();
    }
  }

  String _cleanBBCode(String text) {
    return text
        .replaceAll(_urlRegExp, '')
        .replaceAll('[/url]', '')
        .replaceAll('[b]', '')
        .replaceAll('[/b]', '')
        .replaceAll('[i]', '')
        .replaceAll('[/i]', '')
        .replaceAll('[u]', '')
        .replaceAll('[/u]', '');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textStyle = widget.style ?? theme.textTheme.bodyMedium;
    final matches = _spoilerRegExp
        .allMatches(widget.text)
        .toList(growable: false);

    if (matches.isEmpty) {
      return Text(
        _cleanBBCode(widget.text),
        style: textStyle,
        maxLines: widget.maxLines,
        overflow: widget.overflow,
      );
    }

    final List<InlineSpan> spans = [];
    int lastIndex = 0;

    for (int i = 0; i < matches.length; i++) {
      final match = matches[i];

      // Add text before the spoiler
      if (match.start > lastIndex) {
        spans.add(
          TextSpan(
            text: _cleanBBCode(widget.text.substring(lastIndex, match.start)),
          ),
        );
      }

      final spoilerContent = _cleanBBCode(match.group(1) ?? '');
      final isRevealed = _revealedSpoilers[i] ?? false;

      spans.add(
        WidgetSpan(
          alignment: PlaceholderAlignment.middle,
          child: GestureDetector(
            onTap: () {
              setState(() {
                _revealedSpoilers[i] = !isRevealed;
              });
            },
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: isRevealed
                    ? context.appAccentTeal.withValues(alpha: 0.15)
                    : context.appTextMuted.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                isRevealed ? spoilerContent : 'Spoiler (Tap to reveal)',
                style: textStyle?.copyWith(
                  color: isRevealed
                      ? context.appAccentTeal
                      : context.appTextMuted,
                  fontWeight: isRevealed ? FontWeight.normal : FontWeight.bold,
                  fontSize: isRevealed ? null : 12,
                ),
              ),
            ),
          ),
        ),
      );

      lastIndex = match.end;
    }

    if (lastIndex < widget.text.length) {
      spans.add(
        TextSpan(
          text: _cleanBBCode(widget.text.substring(lastIndex)),
        ),
      );
    }

    return RichText(
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: widget.maxLines,
      overflow: widget.overflow,
      text: TextSpan(
        children: spans,
        style: textStyle,
      ),
    );
  }
}
