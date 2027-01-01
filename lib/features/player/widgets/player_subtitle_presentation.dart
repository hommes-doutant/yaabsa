import 'package:material_ui/material_ui.dart';
import 'package:yaabsa/util/subtitles/subtitle_parser.dart';
import 'package:yaabsa/util/subtitles/subtitle_segment_spans.dart';

class PlayerSubtitleCuePresentation extends StatelessWidget {
  const PlayerSubtitleCuePresentation({
    super.key,
    required this.document,
    required this.cueIndex,
    required this.currentPosition,
    required this.readAlongEnabled,
    this.compact = false,
    this.accentColor,
    this.fontScale = 1.0,
    this.maxVisibleLines = 4,
  });

  final ParsedSubtitleDocument document;
  final int cueIndex;
  final Duration currentPosition;
  final bool readAlongEnabled;
  final bool compact;
  final Color? accentColor;
  final double fontScale;
  final int maxVisibleLines;

  @override
  Widget build(BuildContext context) {
    final cue = document.cues[cueIndex];
    final colorScheme = Theme.of(context).colorScheme;
    final highlightColor = accentColor ?? colorScheme.primary;
    final rawStyle = compact
        ? Theme.of(context).textTheme.bodyMedium
        : Theme.of(context).textTheme.bodyLarge;
    final scale = fontScale.clamp(0.75, 2.0);
    final baseFontSize = rawStyle?.fontSize ?? (compact ? 14.0 : 16.0);
    const lineHeightFactor = 1.35;
    final baseStyle = (rawStyle ?? const TextStyle()).copyWith(
      fontSize: baseFontSize * scale,
      height: lineHeightFactor,
    );
    final activeStyle = baseStyle.copyWith(
      color: highlightColor,
      backgroundColor: highlightColor.withValues(alpha: 0.18),
    );

    Widget content;
    if (readAlongEnabled && cue.segments.isNotEmpty) {
      final spans = <TextSpan>[];
      for (final segment in cue.segments) {
        final isActive = currentPosition >= segment.start && currentPosition < segment.end;
        spans.addAll(
          buildSubtitleSegmentSpans(
            text: segment.text,
            isActive: isActive,
            inactiveStyle: baseStyle,
            activeStyle: activeStyle,
          ).whereType<TextSpan>(),
        );
      }

      content = RichText(
        textAlign: TextAlign.center,
        text: TextSpan(style: baseStyle, children: spans),
      );
    } else {
      content = Text(cue.text, textAlign: TextAlign.center, style: baseStyle);
    }

    final textScale = MediaQuery.textScalerOf(context).scale(1.0);
    final maxContentHeight = (baseStyle.fontSize! * lineHeightFactor * textScale * maxVisibleLines) + 8;

    return _PlayerSubtitleFrame(
      compact: compact,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxHeight: maxContentHeight),
        child: SingleChildScrollView(
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [content]),
        ),
      ),
    );
  }
}

class PlayerSubtitleEmptyPresentation extends StatelessWidget {
  const PlayerSubtitleEmptyPresentation({super.key, this.compact = false});

  final bool compact;

  @override
  Widget build(BuildContext context) {
    return _PlayerSubtitleFrame(
      compact: compact,
      child: Center(
        heightFactor: 1,
        child: SizedBox(height: compact ? 18 : 22, width: double.infinity),
      ),
    );
  }
}

class _PlayerSubtitleFrame extends StatelessWidget {
  const _PlayerSubtitleFrame({required this.child, required this.compact});

  final Widget child;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: compact ? 8 : 10, vertical: compact ? 6 : 8),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHigh.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: colorScheme.outlineVariant.withValues(alpha: 0.65)),
      ),
      child: child,
    );
  }
}
