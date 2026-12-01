import 'package:flutter/material.dart';

import 'section_header.dart';

/// One group of items of a [ListSections], titled or not.
class ListSection<T> {
  /// Creates the section holding [items], under the heading [title] if it
  /// has one.
  const ListSection({this.title, required this.items});

  /// The heading of the section (for a folded one, with its count); a
  /// plain list is one section with no heading.
  final String? title;

  /// The items, in the order they are listed.
  final List<T> items;
}

/// A list grouped in [sections] (`Docs/07_design_and_theming.md`,
/// "Arquetipos"): a `SectionHeader` (8 dp above it) and the rows of each
/// non-empty section, built by [row] and 4 dp apart with no divider, then the
/// optional [folded] section, closed until tapped ("Completed (3)"), with
/// an optional [foldedIcon] before its title, and at the very end an
/// optional [footer] (the row that opens the archived vehicles).
///
/// On its own it is the scrolling list of a list screen: it builds its
/// rows lazily, so a long history scrolls smoothly, and leaves room under
/// the last row for a FAB. [embedded] makes it a plain column inside the
/// scrolling list of a detail screen (the owner's vehicles).
class ListSections<T> extends StatelessWidget {
  /// Creates the list.
  const ListSections({
    super.key,
    required this.sections,
    this.folded,
    this.foldedIcon,
    this.footer,
    this.embedded = false,
    required this.row,
  });

  /// The sections, in order; an empty one is not shown.
  final List<ListSection<T>> sections;

  /// A section folded at the bottom; none when `null` or empty.
  final ListSection<T>? folded;

  /// Shown before the title of [folded], such as the archive icon; none
  /// when `null`.
  final Widget? foldedIcon;

  /// Shown after the last section; none when `null`.
  final Widget? footer;

  /// Whether the list is a column inside another scrolling list rather
  /// than a scrolling list itself.
  final bool embedded;

  /// Builds the row of one item.
  final Widget Function(T item) row;

  @override
  Widget build(BuildContext context) {
    final folded = this.folded;
    final footer = this.footer;
    // No dividers: 4 dp between rows.
    Widget tile(T item) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 2),
          child: row(item),
        );
    // One builder per child, so the scrolling list builds only what shows.
    final children = <Widget Function()>[
      for (final section in sections)
        if (section.items.isNotEmpty) ...[
          if (section.title case final title?)
            // 8 dp above each header: clear of the tab bar or of the
            // section before it.
            () => Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: SectionHeader(title: title),
                ),
          for (final item in section.items) () => tile(item),
        ],
      if (folded != null && folded.items.isNotEmpty)
        () => ExpansionTile(
              leading: foldedIcon,
              title: Text(folded.title ?? ''),
              shape: const Border(),
              collapsedShape: const Border(),
              children: [for (final item in folded.items) tile(item)],
            ),
      if (footer != null) () => footer,
    ];
    if (embedded) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [for (final child in children) child()],
      );
    }
    return ListView.builder(
      // Room at the bottom so the FAB never covers the last row.
      padding: const EdgeInsets.only(bottom: 88),
      itemCount: children.length,
      itemBuilder: (context, index) => children[index](),
    );
  }
}
