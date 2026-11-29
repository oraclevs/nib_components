import 'package:material_ui/material_ui.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nib_components/nib_components.dart';
import 'package:nib_motion/nib_motion.dart';

class _Person {
  const _Person(this.name, this.email);
  final String name;
  final String email;
}

List<NibDataColumn<_Person>> _columns() => [
  NibDataColumn<_Person>(
    label: 'Name',
    cellBuilder: (context, row) => Text(row.name),
    sortValue: (row) => row.name,
  ),
  NibDataColumn<_Person>(
    label: 'Email',
    cellBuilder: (context, row) => Text(row.email),
  ),
];

Widget _wrap(Widget child) {
  return MaterialApp(
    theme: ThemeData(extensions: const [NibTheme.light]),
    home: Scaffold(body: SizedBox(height: 400, child: child)),
  );
}

void main() {
  testWidgets('renders column headers and every row cell', (tester) async {
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: const [
            _Person('Ada Lovelace', 'ada@example.com'),
            _Person('Alan Turing', 'alan@example.com'),
          ],
        ),
      ),
    );

    expect(find.text('Name'), findsOneWidget);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Ada Lovelace'), findsOneWidget);
    expect(find.text('ada@example.com'), findsOneWidget);
    expect(find.text('Alan Turing'), findsOneWidget);
    expect(find.text('alan@example.com'), findsOneWidget);
  });

  testWidgets('shows the default empty state when rows is empty', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(NibDataTable<_Person>(columns: _columns(), rows: const [])),
    );
    expect(find.text('No data'), findsOneWidget);
  });

  testWidgets('shows a custom empty state when provided', (tester) async {
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: const [],
          emptyState: const Text('Nothing here yet'),
        ),
      ),
    );
    expect(find.text('Nothing here yet'), findsOneWidget);
    expect(find.text('No data'), findsNothing);
  });

  testWidgets('onRowTap fires with the tapped row', (tester) async {
    _Person? tapped;
    const people = [
      _Person('Ada Lovelace', 'ada@example.com'),
      _Person('Alan Turing', 'alan@example.com'),
    ];
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: people,
          onRowTap: (row) => tapped = row,
        ),
      ),
    );

    await tester.tap(find.text('Alan Turing'));
    await tester.pumpAndSettle();
    expect(tapped, people[1]);
  });

  testWidgets(
    'tapping a sortable header sorts rows ascending, then descending, then unsorted',
    (tester) async {
      const people = [
        _Person('Charlie', 'c@example.com'),
        _Person('Ada', 'a@example.com'),
        _Person('Bob', 'b@example.com'),
      ];
      await tester.pumpWidget(
        _wrap(NibDataTable<_Person>(columns: _columns(), rows: people)),
      );

      Text firstRowName() {
        final texts = tester
            .widgetList<Text>(find.byType(Text))
            .map((t) => t.data)
            .toList();
        return Text(texts.firstWhere((t) => people.any((p) => p.name == t))!);
      }

      // Unsorted: input order.
      expect(firstRowName().data, 'Charlie');

      await tester.tap(find.text('Name')); // -> ascending
      await tester.pumpAndSettle();
      expect(firstRowName().data, 'Ada');

      await tester.tap(find.text('Name')); // -> descending
      await tester.pumpAndSettle();
      expect(firstRowName().data, 'Charlie');

      await tester.tap(find.text('Name')); // -> none
      await tester.pumpAndSettle();
      expect(firstRowName().data, 'Charlie');
    },
  );

  testWidgets('a non-sortable column header does nothing when tapped', (
    tester,
  ) async {
    const people = [
      _Person('Charlie', 'c@example.com'),
      _Person('Ada', 'a@example.com'),
    ];
    await tester.pumpWidget(
      _wrap(NibDataTable<_Person>(columns: _columns(), rows: people)),
    );
    await tester.tap(find.text('Email'));
    await tester.pumpAndSettle();
    // Order unchanged (Email column has no sortValue).
    expect(find.text('Charlie'), findsOneWidget);
  });

  testWidgets(
    'onSort is called with the new column/direction instead of self-sorting',
    (tester) async {
      const people = [
        _Person('Charlie', 'c@example.com'),
        _Person('Ada', 'a@example.com'),
      ];
      int? sortedColumn;
      NibSortDirection? sortedDirection;
      await tester.pumpWidget(
        _wrap(
          NibDataTable<_Person>(
            columns: _columns(),
            rows: people,
            onSort: (columnIndex, direction) {
              sortedColumn = columnIndex;
              sortedDirection = direction;
            },
          ),
        ),
      );
      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();
      expect(sortedColumn, 0);
      expect(sortedDirection, NibSortDirection.ascending);
      // NibDataTable does not reorder rows itself in onSort mode.
      final texts = tester
          .widgetList<Text>(find.byType(Text))
          .map((t) => t.data)
          .whereType<String>()
          .toList();
      expect(texts.indexOf('Charlie') < texts.indexOf('Ada'), isTrue);
    },
  );

  testWidgets(
    'multi selection: per-row checkbox toggles selection and calls onSelectionChanged',
    (tester) async {
      const people = [
        _Person('Ada Lovelace', 'ada@example.com'),
        _Person('Alan Turing', 'alan@example.com'),
      ];
      Set<_Person>? lastSelection;
      await tester.pumpWidget(
        _wrap(
          NibDataTable<_Person>(
            columns: _columns(),
            rows: people,
            selectionMode: NibDataTableSelectionMode.multi,
            onSelectionChanged: (selection) => lastSelection = selection,
          ),
        ),
      );

      final rowCheckboxes = find.byType(Checkbox);
      // First checkbox is the header select-all; row checkboxes follow.
      await tester.tap(rowCheckboxes.at(1));
      await tester.pumpAndSettle();
      expect(lastSelection, {people[0]});

      await tester.tap(rowCheckboxes.at(1));
      await tester.pumpAndSettle();
      expect(lastSelection, isEmpty);
    },
  );

  testWidgets('multi selection: header checkbox selects/deselects all', (
    tester,
  ) async {
    const people = [
      _Person('Ada Lovelace', 'ada@example.com'),
      _Person('Alan Turing', 'alan@example.com'),
    ];
    Set<_Person>? lastSelection;
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: people,
          selectionMode: NibDataTableSelectionMode.multi,
          onSelectionChanged: (selection) => lastSelection = selection,
        ),
      ),
    );

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(lastSelection, people.toSet());

    await tester.tap(find.byType(Checkbox).first);
    await tester.pumpAndSettle();
    expect(lastSelection, isEmpty);
  });

  testWidgets(
    'single selection: tapping a row selects it and replaces prior selection',
    (tester) async {
      const people = [
        _Person('Ada Lovelace', 'ada@example.com'),
        _Person('Alan Turing', 'alan@example.com'),
      ];
      Set<_Person>? lastSelection;
      await tester.pumpWidget(
        _wrap(
          NibDataTable<_Person>(
            columns: _columns(),
            rows: people,
            selectionMode: NibDataTableSelectionMode.single,
            onSelectionChanged: (selection) => lastSelection = selection,
          ),
        ),
      );

      expect(find.byType(Checkbox), findsNothing);

      await tester.tap(find.text('Ada Lovelace'));
      await tester.pumpAndSettle();
      expect(lastSelection, {people[0]});

      await tester.tap(find.text('Alan Turing'));
      await tester.pumpAndSettle();
      expect(lastSelection, {people[1]});
    },
  );

  testWidgets(
    'loading shows skeleton rows instead of data, hides empty state',
    (tester) async {
      await tester.pumpWidget(
        _wrap(
          NibDataTable<_Person>(
            columns: _columns(),
            rows: const [_Person('Ada Lovelace', 'ada@example.com')],
            loading: true,
          ),
        ),
      );
      expect(find.text('Ada Lovelace'), findsNothing);
      expect(find.text('No data'), findsNothing);
      expect(
        find.byKey(const ValueKey('nib-data-table-skeleton-row')),
        findsWidgets,
      );
    },
  );

  testWidgets('virtualizes: a row far outside the viewport is never built', (
    tester,
  ) async {
    final people = List.generate(
      500,
      (i) => _Person('Person $i', 'p$i@example.com'),
    );
    await tester.pumpWidget(
      _wrap(NibDataTable<_Person>(columns: _columns(), rows: people)),
    );
    // The viewport is 400px tall / 48px rows -> ~8 rows visible. Row 400 is
    // nowhere near the viewport and must not have been built.
    expect(find.text('Person 400'), findsNothing);
    expect(find.text('Person 0'), findsOneWidget);
  });

  testWidgets('animated: false builds zero NibMotion widgets', (tester) async {
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: const [
            _Person('Ada Lovelace', 'ada@example.com'),
            _Person('Alan Turing', 'alan@example.com'),
          ],
        ),
      ),
    );
    expect(find.byType(NibMotion), findsNothing);
  });

  testWidgets('animated: true wraps each visible row in NibMotion', (
    tester,
  ) async {
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: const [
            _Person('Ada Lovelace', 'ada@example.com'),
            _Person('Alan Turing', 'alan@example.com'),
          ],
          animated: true,
        ),
      ),
    );
    expect(find.byType(NibMotion), findsNWidgets(2));
  });

  testWidgets('wide viewport: renders without horizontal scroll, no overflow', (
    tester,
  ) async {
    final columns = [
      for (final label in ['A', 'B', 'C', 'D'])
        NibDataColumn<_Person>(
          label: label,
          cellBuilder: (context, row) => Text(row.name),
          minWidth: 100,
        ),
    ];
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [NibTheme.light]),
        home: Scaffold(
          body: SizedBox(
            width: 800,
            height: 400,
            child: NibDataTable<_Person>(
              columns: columns,
              rows: const [_Person('Ada Lovelace', 'ada@example.com')],
            ),
          ),
        ),
      ),
    );
    expect(find.byType(SingleChildScrollView), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'narrow viewport: wraps in horizontal scroll, all columns still present, no overflow',
    (tester) async {
      final columns = [
        for (final label in ['A', 'B', 'C', 'D'])
          NibDataColumn<_Person>(
            label: label,
            cellBuilder: (context, row) => Text(row.name),
            minWidth: 100,
          ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [NibTheme.light]),
          home: Scaffold(
            body: SizedBox(
              width: 150,
              height: 400,
              child: NibDataTable<_Person>(
                columns: columns,
                rows: const [_Person('Ada Lovelace', 'ada@example.com')],
              ),
            ),
          ),
        ),
      );
      expect(find.byType(SingleChildScrollView), findsOneWidget);
      expect(find.text('A'), findsOneWidget);
      expect(find.text('D'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'flexible columns with different minWidth render proportionally: wider minWidth gets more space',
    (tester) async {
      final columns = [
        NibDataColumn<_Person>(
          label: 'Narrow',
          cellBuilder: (context, row) =>
              const SizedBox(width: 0, child: Text('N')),
          minWidth: 96,
        ),
        NibDataColumn<_Person>(
          label: 'Wide',
          cellBuilder: (context, row) =>
              const SizedBox(width: 0, child: Text('W')),
          minWidth: 300,
        ),
      ];
      await tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [NibTheme.light]),
          home: Scaffold(
            body: SizedBox(
              width: 800,
              height: 400,
              child: NibDataTable<_Person>(
                columns: columns,
                rows: const [_Person('Ada Lovelace', 'ada@example.com')],
              ),
            ),
          ),
        ),
      );

      // Find all Expanded widgets (one per flexible column).
      final expandedFinders = find.byType(Expanded);
      expect(expandedFinders, findsWidgets);

      // Collect flex values from all Expanded widgets in headers and rows.
      final expandedWidgets = tester
          .widgetList<Expanded>(expandedFinders)
          .toList();

      // Filter to just the ones we care about (skip if there are any with width set).
      // The Expanded widgets in flexible columns should have flex: 96 and flex: 300
      final flexValues = expandedWidgets.map((e) => e.flex).toList();

      // Verify that we have flex values that reflect the minWidth ratio.
      // With minWidth 96 and 300, we expect flex 96 and flex 300.
      expect(
        flexValues.contains(96),
        isTrue,
        reason: 'Expected an Expanded with flex=96 (minWidth of narrow column)',
      );
      expect(
        flexValues.contains(300),
        isTrue,
        reason: 'Expected an Expanded with flex=300 (minWidth of wide column)',
      );
    },
  );

  testWidgets(
    'sortable header announces its label and current sort state to screen readers',
    (tester) async {
      final handle = tester.ensureSemantics();
      const people = [
        _Person('Charlie', 'c@example.com'),
        _Person('Ada', 'a@example.com'),
      ];
      await tester.pumpWidget(
        _wrap(NibDataTable<_Person>(columns: _columns(), rows: people)),
      );

      expect(find.bySemanticsLabel('Sort by Name, not sorted'), findsOneWidget);

      await tester.tap(find.text('Name'));
      await tester.pumpAndSettle();

      expect(
        find.bySemanticsLabel('Sort by Name, sorted ascending'),
        findsOneWidget,
      );
      handle.dispose();
    },
  );

  testWidgets('selected row is announced as selected to screen readers', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    const people = [
      _Person('Ada Lovelace', 'ada@example.com'),
      _Person('Alan Turing', 'alan@example.com'),
    ];
    await tester.pumpWidget(
      _wrap(
        NibDataTable<_Person>(
          columns: _columns(),
          rows: people,
          selectionMode: NibDataTableSelectionMode.single,
        ),
      ),
    );

    var adaNode = tester.getSemantics(find.text('Ada Lovelace'));
    // ignore: deprecated_member_use
    expect(adaNode.hasFlag(SemanticsFlag.isSelected), isFalse);

    await tester.tap(find.text('Ada Lovelace'));
    await tester.pumpAndSettle();

    adaNode = tester.getSemantics(find.text('Ada Lovelace'));
    // ignore: deprecated_member_use
    expect(adaNode.hasFlag(SemanticsFlag.isSelected), isTrue);
    handle.dispose();
  });

  testWidgets('arrow-down key moves focus from one row to the next', (
    tester,
  ) async {
    const people = [
      _Person('Ada', 'a@example.com'),
      _Person('Bob', 'b@example.com'),
      _Person('Cara', 'c@example.com'),
    ];
    await tester.pumpWidget(
      _wrap(NibDataTable<_Person>(columns: _columns(), rows: people)),
    );

    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final firstFocus = FocusManager.instance.primaryFocus;
    expect(firstFocus, isNotNull);

    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pumpAndSettle();
    final secondFocus = FocusManager.instance.primaryFocus;

    expect(secondFocus, isNotNull);
    expect(identical(firstFocus, secondFocus), isFalse);
  });
}
