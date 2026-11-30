import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/screens/watchlist_page.dart';
import 'package:watchlistgo/theme/app_theme.dart';
import 'package:watchlistgo/widgets/media_card.dart';

const _views = [
  WatchlistView<String>(
    label: 'Short',
    includes: _isShort,
    emptyMessage: 'No short words.',
  ),
  WatchlistView<String>(
    label: 'Long',
    includes: _isLong,
    emptyMessage: 'No long words.',
  ),
];

bool _isShort(String word) => word.length <= 3;
bool _isLong(String word) => word.length > 3;

Future<void> pumpPage(
  WidgetTester tester,
  List<String> items, {
  List<WatchlistView<String>> views = _views,
  Future<void> Function(int view)? prepare,
}) => tester.pumpWidget(
  MaterialApp(
    theme: AppTheme.lightTheme,
    home: WatchlistPage<String>(
      title: 'Words',
      items: items,
      emptyIcon: Icons.abc,
      emptyLabel: 'words',
      views: views,
      prepare: prepare,
      itemBuilder: (word) => ListTile(key: ValueKey(word), title: Text(word)),
    ),
  ),
);

void main() {
  testWidgets('shows skeletons until preparing is done, then all items', (
    tester,
  ) async {
    final ready = Completer<void>();
    await pumpPage(tester, ['cat', 'dog'], prepare: (_) => ready.future);
    await tester.pump();

    expect(find.byType(MediaCard), findsWidgets);
    expect(find.byKey(const ValueKey('cat')), findsNothing);

    ready.complete();
    await tester.pumpAndSettle();

    expect(find.byType(MediaCard), findsNothing);
    expect(find.byKey(const ValueKey('cat')), findsOneWidget);
    expect(find.byKey(const ValueKey('dog')), findsOneWidget);
  });

  testWidgets('each view is prepared once, the first time it opens', (
    tester,
  ) async {
    final pending = <int, Completer<void>>{};
    await pumpPage(tester, [
      'cat',
      'horse',
      'zebra',
    ], prepare: (view) => (pending[view] = Completer<void>()).future);
    await tester.pump();
    pending[0]!.complete();
    await tester.pumpAndSettle();

    await tester.tap(find.bySemanticsLabel('Long, 2'));
    await tester.pump();
    await tester.pump();
    expect(find.byType(MediaCard), findsWidgets);
    expect(find.byKey(const ValueKey('horse')), findsNothing);

    pending[1]!.complete();
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('horse')), findsOneWidget);

    await tester.tap(find.bySemanticsLabel('Short, 1'));
    await tester.pump();
    expect(find.byKey(const ValueKey('cat')), findsOneWidget);
    expect(pending.keys, [0, 1]);
  });

  testWidgets('shows the first view and a count for each view', (tester) async {
    await pumpPage(tester, ['cat', 'horse', 'dog']);

    expect(find.byKey(const ValueKey('cat')), findsOneWidget);
    expect(find.byKey(const ValueKey('dog')), findsOneWidget);
    expect(find.byKey(const ValueKey('horse')), findsNothing);
    expect(find.bySemanticsLabel('Short, 2'), findsOneWidget);
    expect(find.bySemanticsLabel('Long, 1'), findsOneWidget);
  });

  testWidgets('tapping a view switches the list', (tester) async {
    await pumpPage(tester, ['cat', 'horse']);

    await tester.tap(find.bySemanticsLabel('Long, 1'));
    await tester.pump();

    expect(find.byKey(const ValueKey('horse')), findsOneWidget);
    expect(find.byKey(const ValueKey('cat')), findsNothing);
  });

  testWidgets('a few short views start at the content inset', (tester) async {
    await pumpPage(tester, ['cat']);

    expect(tester.getTopLeft(find.bySemanticsLabel('Short, 1')).dx, 26);
  });

  testWidgets('too many views scroll sideways instead of overflowing', (
    tester,
  ) async {
    await pumpPage(
      tester,
      ['cat'],
      views: [
        for (var i = 0; i < 6; i++)
          WatchlistView<String>(
            label: 'Category $i',
            includes: _isShort,
            emptyMessage: 'Empty.',
          ),
      ],
    );

    final scroll = tester.widget<SingleChildScrollView>(
      find.byType(SingleChildScrollView),
    );
    expect(tester.takeException(), isNull);
    expect(scroll.controller!.position.maxScrollExtent, greaterThan(0));
  });

  testWidgets('an empty view shows its own message', (tester) async {
    await pumpPage(tester, ['cat']);

    await tester.tap(find.bySemanticsLabel('Long, 0'));
    await tester.pump();

    expect(find.text('No long words.'), findsOneWidget);
  });

  testWidgets('an empty list shows the general empty state', (tester) async {
    await pumpPage(tester, []);

    expect(find.text('Your words watchlist is empty.'), findsOneWidget);
  });

  testWidgets('without views there is no selector and everything shows', (
    tester,
  ) async {
    await pumpPage(tester, ['cat', 'horse'], views: const []);

    expect(find.byKey(const ValueKey('cat')), findsOneWidget);
    expect(find.byKey(const ValueKey('horse')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp(r', \d+$')), findsNothing);
  });
}
