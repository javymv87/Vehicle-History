import 'package:flutter/material.dart';

/// One row of an archetype list (`Docs/07_design_and_theming.md`,
/// "Arquetipos"): [leading] in a 40 dp circle, the [title], an optional
/// [secondLine] (usually a `StateLine`), an optional muted [thirdLine] and
/// further muted [moreLines], and at the end the [trailing] widgets
/// (chips) stacked and end-aligned. At least 72 dp tall, 16 dp at the
/// sides, no divider; tapping calls [onTap].
///
/// A [value] (the cost of a history entry) ends the title line; with very
/// large text it wraps under the title instead of squeezing it.
class ListRow extends StatelessWidget {
  /// Creates the row.
  const ListRow({
    super.key,
    required this.leading,
    required this.title,
    this.value,
    this.secondLine,
    this.thirdLine,
    this.thirdLineMaxLines,
    this.moreLines = const [],
    this.trailing = const [],
    this.onTap,
  });

  /// What goes in the leading circle, usually an icon.
  final Widget leading;

  /// The first line, in `bodyLarge`.
  final String title;

  /// A figure at the end of the title line, such as an amount; none when
  /// `null`.
  final String? value;

  /// The second line, such as the state in its colour.
  final Widget? secondLine;

  /// The third line, muted.
  final String? thirdLine;

  /// How many lines [thirdLine] may take before it is cut with an
  /// ellipsis; as many as it needs when `null`.
  final int? thirdLineMaxLines;

  /// Further muted lines under [thirdLine], one per element.
  final List<String> moreLines;

  /// Chips stacked at the end of the row, 4 dp apart.
  final List<Widget> trailing;

  /// Called when the row is tapped.
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final value = this.value;
    final secondLine = this.secondLine;
    final thirdLine = this.thirdLine;
    final muted = theme.textTheme.bodyMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
    );
    final titleText = Text(title, style: theme.textTheme.bodyLarge);
    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 72),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            children: [
              CircleAvatar(radius: 20, child: leading),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (value == null)
                      titleText
                    else
                      // The value at the end of the line; when the two do
                      // not fit side by side it wraps under the title.
                      SizedBox(
                        width: double.infinity,
                        child: Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: [
                            titleText,
                            Text(value, style: theme.textTheme.bodyLarge),
                          ],
                        ),
                      ),
                    if (secondLine != null) ...[
                      const SizedBox(height: 2),
                      secondLine,
                    ],
                    if (thirdLine != null)
                      Text(
                        thirdLine,
                        maxLines: thirdLineMaxLines,
                        overflow: thirdLineMaxLines == null
                            ? null
                            : TextOverflow.ellipsis,
                        style: muted,
                      ),
                    for (final line in moreLines) Text(line, style: muted),
                  ],
                ),
              ),
              if (trailing.isNotEmpty) ...[
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (index, chip) in trailing.indexed) ...[
                      if (index > 0) const SizedBox(height: 4),
                      chip,
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
