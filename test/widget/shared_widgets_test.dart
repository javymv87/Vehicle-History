import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:vehicle_history/app/theme/app_theme.dart';
import 'package:vehicle_history/app/theme/status_colors.dart';
import 'package:vehicle_history/l10n/app_localizations.dart';
import 'package:vehicle_history/shared/widgets/action_dialog.dart';
import 'package:vehicle_history/shared/widgets/action_label.dart';
import 'package:vehicle_history/shared/widgets/app_card.dart';
import 'package:vehicle_history/shared/widgets/app_chip.dart';
import 'package:vehicle_history/shared/widgets/detail_field.dart';
import 'package:vehicle_history/shared/widgets/empty_state.dart';
import 'package:vehicle_history/shared/widgets/feedback.dart';
import 'package:vehicle_history/shared/widgets/form_section.dart';
import 'package:vehicle_history/shared/widgets/history_line.dart';
import 'package:vehicle_history/shared/widgets/list_row.dart';
import 'package:vehicle_history/shared/widgets/list_sections.dart';
import 'package:vehicle_history/shared/widgets/section_header.dart';
import 'package:vehicle_history/shared/widgets/section_label.dart';
import 'package:vehicle_history/shared/widgets/state_line.dart';
import 'package:vehicle_history/shared/widgets/status_card.dart';

/// Smoke tests of the shared archetype widgets (`Docs/07`, "Arquetipos"):
/// each one builds in the light and the dark theme and shows its text.
void main() {
  /// Pumps [child] on a page of the app's [theme], localised in English.
  Future<void> pump(WidgetTester tester, ThemeData theme, Widget child) =>
      tester.pumpWidget(
        MaterialApp(
          theme: theme,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          locale: const Locale('en'),
          home: Scaffold(body: child),
        ),
      );

  /// Runs [body] once per theme.
  void inBothThemes(
    String description,
    Future<void> Function(WidgetTester tester, ThemeData theme) body,
  ) {
    for (final (name, theme) in [
      ('light', AppTheme.light),
      ('dark', AppTheme.dark),
    ]) {
      testWidgets('$description ($name)', (tester) => body(tester, theme));
    }
  }

  inBothThemes('AppCard shows its label upper case, its trailing and child',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const AppCard(
        label: 'Last time',
        trailing: Text('chip'),
        child: Text('3 Nov 2026'),
      ),
    );
    expect(find.text('LAST TIME'), findsOneWidget);
    expect(find.text('chip'), findsOneWidget);
    expect(find.text('3 Nov 2026'), findsOneWidget);
  });

  inBothThemes('AppCard tinted takes the state colour from the theme',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const AppCard(tint: AppCardTint.overdue, child: Text('late')),
    );
    final container = tester.widget<Container>(
      find.ancestor(of: find.text('late'), matching: find.byType(Container)),
    );
    final decoration = container.decoration! as BoxDecoration;
    final color = appCardTintColor(AppCardTint.overdue, theme);
    expect(decoration.color, color.withValues(alpha: 0.10));
    expect(decoration.border, isNotNull);
  });

  inBothThemes('SectionLabel is upper case with an optional trailing',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const SectionLabel('By km', trailing: Icon(Icons.info_outline)),
    );
    expect(find.text('BY KM'), findsOneWidget);
    expect(find.byIcon(Icons.info_outline), findsOneWidget);
  });

  inBothThemes('StateLine shows the icon and the text in the colour',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      Column(
        children: [
          StateLine(
            icon: Icons.schedule,
            text: 'Due soon · in 12 days',
            color: theme.colorScheme.error,
          ),
          StateLine.heading(
            icon: Icons.error_outline,
            text: 'Overdue',
            color: theme.colorScheme.error,
          ),
        ],
      ),
    );
    expect(find.text('Due soon · in 12 days'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.byIcon(Icons.schedule), findsOneWidget);
    expect(
      tester.widget<Icon>(find.byIcon(Icons.error_outline)).size,
      20,
    );
  });

  inBothThemes('AppChip shows its label and icon in every variant',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const Row(
        children: [
          AppChip(label: 'Custom'),
          AppChip(
            label: 'Less strict',
            icon: Icons.warning_amber_outlined,
            iconLabel: 'warning',
            variant: AppChipVariant.warning,
          ),
          AppChip(label: 'Info', variant: AppChipVariant.info),
        ],
      ),
    );
    expect(find.text('Custom'), findsOneWidget);
    expect(find.text('Less strict'), findsOneWidget);
    expect(find.text('Info'), findsOneWidget);
    expect(find.byIcon(Icons.warning_amber_outlined), findsOneWidget);
  });

  inBothThemes('ListRow shows its lines and chips and reacts to a tap',
      (tester, theme) async {
    var tapped = false;
    await pump(
      tester,
      theme,
      ListRow(
        leading: const Icon(Icons.build),
        title: 'Engine oil',
        secondLine: const Text('Overdue'),
        thirdLine: 'Fiat Punto',
        trailing: const [AppChip(label: 'Custom'), AppChip(label: 'Snoozed')],
        onTap: () => tapped = true,
      ),
    );
    expect(find.text('Engine oil'), findsOneWidget);
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Fiat Punto'), findsOneWidget);
    expect(find.text('Snoozed'), findsOneWidget);
    await tester.tap(find.text('Engine oil'));
    expect(tapped, isTrue);
  });

  inBothThemes('ListSections skips empty sections and folds the last one',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      ListSections<String>(
        sections: const [
          ListSection(title: 'Overdue', items: ['Oil']),
          ListSection(title: 'Due soon', items: []),
          ListSection(title: 'Up to date', items: ['Coolant', 'Brakes']),
        ],
        folded: const ListSection(title: 'Completed (1)', items: ['Tax']),
        row: (item) => ListTile(title: Text(item)),
      ),
    );
    expect(find.text('Overdue'), findsOneWidget);
    expect(find.text('Due soon'), findsNothing);
    expect(find.text('Up to date'), findsOneWidget);
    expect(find.text('Brakes'), findsOneWidget);
    expect(find.text('Completed (1)'), findsOneWidget);
    // Folded until tapped.
    expect(find.text('Tax'), findsNothing);
    await tester.tap(find.text('Completed (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Tax'), findsOneWidget);
  });

  inBothThemes('ListSections embedded is a column with its folded icon',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      ListView(
        children: [
          ListSections<String>(
            embedded: true,
            sections: const [
              ListSection(title: 'Vehicles', items: ['Fiat 500']),
            ],
            folded: const ListSection(
              title: 'Archived (1)',
              items: ['Fiat Punto'],
            ),
            foldedIcon: const Icon(Icons.archive_outlined),
            row: (item) => ListTile(title: Text(item)),
          ),
        ],
      ),
    );
    // One scrolling list only: the page's.
    expect(find.byType(Scrollable), findsOneWidget);
    expect(find.text('Vehicles'), findsOneWidget);
    expect(find.text('Fiat 500'), findsOneWidget);
    expect(find.byIcon(Icons.archive_outlined), findsOneWidget);
    expect(find.text('Fiat Punto'), findsNothing);
    await tester.tap(find.text('Archived (1)'));
    await tester.pumpAndSettle();
    expect(find.text('Fiat Punto'), findsOneWidget);
  });

  inBothThemes('ListRow shows a value at the end of the title line',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const ListRow(
        leading: Icon(Icons.build),
        title: 'Maintenance',
        value: '€45.00',
        thirdLine: 'Oil and filter\nsecond line of the description',
        thirdLineMaxLines: 1,
        moreLines: ['Will be removed in 30 days', '2 entries'],
      ),
    );
    final title = tester.getTopLeft(find.text('Maintenance'));
    final value = tester.getTopRight(find.text('€45.00'));
    // Same line, the value at the far end of the row.
    expect(value.dy, title.dy);
    expect(value.dx, tester.getSize(find.byType(ListRow)).width - 16);
    expect(find.text('Will be removed in 30 days'), findsOneWidget);
    expect(find.text('2 entries'), findsOneWidget);
    final third = tester.widget<Text>(
      find.textContaining('Oil and filter'),
    );
    expect(third.maxLines, 1);
    expect(third.overflow, TextOverflow.ellipsis);
  });

  inBothThemes('ListRow wraps the value under a title that leaves no room',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const Center(
        child: SizedBox(
          width: 220,
          child: ListRow(
            leading: Icon(Icons.build),
            title: 'Scheduled maintenance',
            value: '€12,345.00',
          ),
        ),
      ),
    );
    expect(tester.takeException(), isNull);
    expect(
      tester.getTopLeft(find.text('€12,345.00')).dy,
      greaterThan(tester.getTopLeft(find.text('Scheduled maintenance')).dy),
    );
  });

  inBothThemes('ListSections: a plain section has no header, then the footer',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      ListSections<String>(
        sections: const [
          ListSection(items: ['Fiat 500', 'Fiat Punto']),
        ],
        footer: const Text('Archived (2)'),
        row: (item) => ListTile(title: Text(item)),
      ),
    );
    expect(find.byType(SectionHeader), findsNothing);
    expect(find.text('Fiat 500'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Archived (2)')).dy,
      greaterThan(tester.getTopLeft(find.text('Fiat Punto')).dy),
    );
  });

  inBothThemes('ListSections builds its rows lazily, with heading semantics',
      (tester, theme) async {
    var built = 0;
    await pump(
      tester,
      theme,
      ListSections<int>(
        sections: [
          ListSection(
            title: 'October 2026',
            items: [for (var i = 0; i < 500; i++) i],
          ),
        ],
        row: (item) {
          built++;
          return ListTile(title: Text('Entry $item'));
        },
      ),
    );
    // Only the rows near the viewport, never the 500.
    expect(built, lessThan(60));
    expect(find.text('Entry 0'), findsOneWidget);
    expect(find.text('Entry 499'), findsNothing);
    expect(
      tester.getSemantics(find.text('October 2026')),
      matchesSemantics(label: 'October 2026', isHeader: true),
    );
  });

  inBothThemes('DetailField.row shows the label and the value on one line',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const DetailField.row(label: 'Plate', value: 'FS548KS'),
    );
    final label = tester.getTopLeft(find.text('Plate'));
    final value = tester.getTopLeft(find.text('FS548KS'));
    expect(label.dy, value.dy);
    expect(value.dx, greaterThan(label.dx));
  });

  inBothThemes('AppCard with a tappable row and no padding',
      (tester, theme) async {
    var tapped = false;
    await pump(
      tester,
      theme,
      AppCard(
        padding: EdgeInsets.zero,
        child: ListRow(
          leading: const Icon(Icons.person),
          title: 'Mario Rossi',
          onTap: () => tapped = true,
        ),
      ),
    );
    await tester.tap(find.text('Mario Rossi'));
    expect(tapped, isTrue);
  });

  inBothThemes('AppCard action: an icon button that keeps the label row low',
      (tester, theme) async {
    var tapped = false;
    await pump(
      tester,
      theme,
      Column(
        children: [
          const AppCard(
            key: ValueKey('plain'),
            label: 'Consumption',
            child: Text('plain child'),
          ),
          AppCard(
            key: const ValueKey('action'),
            label: 'Attachments (0)',
            action: AppCardAction(
              icon: Icons.add,
              tooltip: 'Add attachment',
              onPressed: () => tapped = true,
            ),
            child: const Text('action child'),
          ),
        ],
      ),
    );
    double top(String card, String text) =>
        tester.getTopLeft(find.text(text)).dy -
        tester.getTopLeft(find.byKey(ValueKey(card))).dy;
    // The label and the content sit where they sit without an action.
    expect(top('action', 'ATTACHMENTS (0)'), top('plain', 'CONSUMPTION'));
    expect(top('action', 'action child'), top('plain', 'plain child'));
    expect(
      tester.getSize(find.byType(IconButton)),
      const Size(AppCardAction.size, AppCardAction.size),
    );
    await tester.tap(find.byTooltip('Add attachment'));
    expect(tapped, isTrue);
  });

  inBothThemes('StatusCard without a state: a text hero, facts and a line',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const StatusCard(
        value: 'Oil and filters',
        textValue: true,
        facts: [
          ['36 L', '€1.750/L', '€63.00'],
          ['1 Oct 2026', '10,600 km'],
          [],
        ],
        line: 'Does not change the odometer',
      ),
    );
    expect(find.byType(StateLine), findsNothing);
    for (final text in [
      'Oil and filters',
      '36 L',
      '€1.750/L',
      '€63.00',
      '1 Oct 2026',
      '10,600 km',
      'Does not change the odometer',
    ]) {
      expect(find.text(text), findsOneWidget);
    }
    // The text hero is a title, not a headline figure.
    expect(
      tester.widget<Text>(find.text('Oil and filters')).style?.fontSize,
      Theme.of(tester.element(find.text('Oil and filters')))
          .textTheme
          .titleLarge
          ?.fontSize,
    );
    // The short row keeps the columns of the long one.
    expect(
      tester.getTopLeft(find.text('10,600 km')).dx,
      tester.getTopLeft(find.text('€1.750/L')).dx,
    );
  });

  inBothThemes('EmptyState shows the icon, the message and the detail',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const EmptyState(
        icon: Icons.notifications_none,
        message: 'Nothing due',
        detail: '2 reminders up to date',
      ),
    );
    expect(find.byIcon(Icons.notifications_none), findsOneWidget);
    expect(find.text('Nothing due'), findsOneWidget);
    expect(find.text('2 reminders up to date'), findsOneWidget);
  });

  inBothThemes('StatusCard shows the word, the hero value and the line',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const StatusCard(
        tint: AppCardTint.ok,
        icon: Icons.check_circle_outline,
        word: 'Up to date',
        value: '90,000 km',
        line: '77,655 km left',
      ),
    );
    expect(find.text('Up to date'), findsOneWidget);
    expect(find.text('90,000 km'), findsOneWidget);
    expect(find.text('77,655 km left'), findsOneWidget);
    expect(
      tester.widget<Text>(find.text('90,000 km')).style?.fontWeight,
      FontWeight.w600,
    );
  });

  inBothThemes('StatusCard.twoAxes shows both axes with their labels',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const StatusCard.twoAxes(
        tint: AppCardTint.dueSoon,
        icon: Icons.schedule,
        word: 'Due soon',
        axes: [
          StatusAxis(label: 'By km', value: '25,000 km', remaining: '850 left'),
          StatusAxis(label: 'By date', value: '3 Nov 2026'),
        ],
      ),
    );
    expect(find.text('Due soon'), findsOneWidget);
    expect(find.text('BY KM'), findsOneWidget);
    expect(find.text('BY DATE'), findsOneWidget);
    expect(find.text('25,000 km'), findsOneWidget);
    expect(find.text('850 left'), findsOneWidget);
    expect(find.text('3 Nov 2026'), findsOneWidget);
  });

  inBothThemes('HistoryLine joins the word, the rest and the parenthetical',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      const HistoryLine(
        meaning: ActionMeaning.fulfilled,
        icon: Icons.check,
        word: 'Done',
        rest: '3 Nov 2026',
        parenthetical: 'registered 5 Nov',
      ),
    );
    expect(find.byIcon(Icons.check), findsOneWidget);
    expect(
      find.textContaining('Done · 3 Nov 2026 (registered 5 Nov)'),
      findsOneWidget,
    );
  });

  inBothThemes('ActionDialog shows its parts and the two buttons',
      (tester, theme) async {
    var confirmed = false;
    await pump(
      tester,
      theme,
      Builder(
        builder: (context) => TextButton(
          onPressed: () => showDialog<void>(
            context: context,
            builder: (context) => ActionDialog(
              title: 'Postpone',
              contextLine: 'Currently due on 3 Nov 2026',
              fields: const [
                SizedBox(height: 16),
                TextField(decoration: InputDecoration(labelText: 'Until')),
              ],
              reason: const TextField(
                decoration: InputDecoration(labelText: 'Reason'),
              ),
              note: 'From A to B',
              error: 'Refused',
              confirmLabel: 'Postpone',
              onConfirm: () => confirmed = true,
            ),
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Postpone'), findsNWidgets(2));
    expect(find.text('Currently due on 3 Nov 2026'), findsOneWidget);
    expect(find.text('Until'), findsOneWidget);
    expect(find.text('Reason'), findsOneWidget);
    expect(find.text('From A to B'), findsOneWidget);
    expect(find.text('Refused'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Cancel'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Postpone'));
    expect(confirmed, isTrue);
  });

  inBothThemes('ActionDialog warning: an amber state line with its icon',
      (tester, theme) async {
    const text = 'Postponed until 1 Jun 2027. Removing time cancels it.';
    await pump(
      tester,
      theme,
      ActionDialog(
        title: 'Customise',
        fields: const [SizedBox(height: 16)],
        warning: text,
        confirmLabel: 'Customise',
        onConfirm: () {},
      ),
    );
    final line = tester.widget<StateLine>(find.byType(StateLine));
    expect(line.text, text);
    expect(line.icon, Icons.warning_amber_outlined);
    expect(line.color, theme.extension<StatusColors>()!.dueSoon);
    // Without a warning there is no line.
    await pump(
      tester,
      theme,
      ActionDialog(
        title: 'Customise',
        fields: const [SizedBox(height: 16)],
        confirmLabel: 'Customise',
        onConfirm: () {},
      ),
    );
    expect(find.byType(StateLine), findsNothing);
  });

  inBothThemes('ActionDialog destructive: the primary button in error colour',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      ActionDialog(
        title: 'Delete',
        contextLine: 'Fiat Punto (AB123CD)',
        fields: const [Text('It will be deleted.')],
        confirmLabel: 'Delete',
        destructive: true,
        onConfirm: () {},
      ),
    );
    final button = tester.widget<FilledButton>(
      find.widgetWithText(FilledButton, 'Delete'),
    );
    expect(
      button.style?.backgroundColor?.resolve({}),
      theme.colorScheme.error,
    );
    expect(
      button.style?.foregroundColor?.resolve({}),
      theme.colorScheme.onError,
    );
  });

  inBothThemes('confirmAction: verb, context and message; true on confirm',
      (tester, theme) async {
    bool? answer;
    await pump(
      tester,
      theme,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await confirmAction(
            context,
            title: 'Move to Trash',
            contextLine: 'Fiat Punto (AB123CD)',
            message: 'You can recover it for 30 days.',
            destructive: true,
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.byType(ActionDialog), findsOneWidget);
    // The action is the title and the primary button.
    expect(find.text('Move to Trash'), findsNWidgets(2));
    expect(find.text('Fiat Punto (AB123CD)'), findsOneWidget);
    expect(find.text('You can recover it for 30 days.'), findsOneWidget);
    // Cancel is the safe default.
    await tester.tap(find.widgetWithText(TextButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(answer, isFalse);
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Move to Trash'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
  });

  inBothThemes('confirmAction warning: its own title, a plain text button',
      (tester, theme) async {
    bool? answer;
    await pump(
      tester,
      theme,
      Builder(
        builder: (context) => TextButton(
          onPressed: () async => answer = await confirmAction(
            context,
            title: 'Unusual refuel',
            confirmLabel: 'Save anyway',
            message: 'The price looks wrong.',
            warning: true,
          ),
          child: const Text('open'),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
    expect(find.text('Unusual refuel'), findsOneWidget);
    // Not filled: a warning must not invite to accept.
    expect(find.byType(FilledButton), findsNothing);
    await tester.tap(find.widgetWithText(TextButton, 'Save anyway'));
    await tester.pumpAndSettle();
    expect(answer, isTrue);
  });

  inBothThemes('ActionDialog outlines its fields, like a form',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      ActionDialog(
        title: 'Archive',
        fields: const [
          TextField(decoration: InputDecoration(labelText: 'Note')),
        ],
        confirmLabel: 'Archive',
        onConfirm: () {},
      ),
    );
    final field = tester.element(find.byType(TextField));
    expect(
      Theme.of(field).inputDecorationTheme.border,
      isA<OutlineInputBorder>(),
    );
  });

  inBothThemes('ActionDialog disables both buttons while busy',
      (tester, theme) async {
    await pump(
      tester,
      theme,
      ActionDialog(
        title: 'Mark done',
        fields: const [],
        confirmLabel: 'Mark done',
        onConfirm: () {},
        busy: true,
      ),
    );
    expect(
      tester.widget<FilledButton>(find.byType(FilledButton)).enabled,
      isFalse,
    );
    expect(tester.widget<TextButton>(find.byType(TextButton)).enabled, isFalse);
  });

  inBothThemes('FormSection shows its label and fields', (tester, theme) async {
    await pump(
      tester,
      theme,
      const FormSection(
        label: 'Warning',
        children: [
          TextField(decoration: InputDecoration(labelText: 'Days')),
          TextField(decoration: InputDecoration(labelText: 'Distance')),
        ],
      ),
    );
    expect(find.text('WARNING'), findsOneWidget);
    expect(find.text('Days'), findsOneWidget);
    expect(find.text('Distance'), findsOneWidget);
    // 16 dp between the section label and the first field, so the
    // floating label of an outlined field never touches it.
    expect(
      tester.getTopLeft(find.byType(TextField).first).dy -
          tester.getBottomLeft(find.text('WARNING')).dy,
      16,
    );
  });
}
