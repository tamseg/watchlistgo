import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/models/series_info.dart';
import 'package:watchlistgo/services/watchlist_repository.dart';
import 'package:watchlistgo/widgets/series_card_menu.dart';
import 'package:watchlistgo/widgets/series_status_scope.dart';
import '../services/fakes.dart';
import 'episode_fixtures.dart';

Future<WatchlistRepository> pumpMenu(
  WidgetTester tester, {
  List<int> watched = const [],
  SeriesState state = SeriesState.returning,
  bool dropped = false,
}) async {
  final (tracker, feeds, repository) = (await tester.runAsync(() async {
    final started = await startTracker(watched: watched);
    if (dropped) await started.$3.setDropped(1, dropped: true);
    started.$2.ready(1, state);
    await settle();
    return started;
  }))!;
  addTearDown(tracker.dispose);
  await tester.pumpWidget(
    SeriesStatusScope(
      tracker: tracker,
      child: MaterialApp(
        home: Scaffold(
          body: Center(
            child: SeriesCardMenu(
              seriesId: 1,
              repository: repository,
              onRemove: () {},
              watch: () => readyEpisodes(data),
              now: () => now,
            ),
          ),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.more_vert));
  await tester.pumpAndSettle();
  return repository;
}

Future<void> tapAndSettle(WidgetTester tester, String text) async {
  await tester.tap(find.text(text));
  await tester.runAsync(() => Future<void>.delayed(Duration.zero));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('offers the next episode, then Drop and Remove', (tester) async {
    await pumpMenu(tester, watched: [101]);

    expect(find.text('Mark S1E2 watched'), findsOneWidget);
    expect(find.text('Drop series'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('marks the next episode and can undo it', (tester) async {
    final repository = await pumpMenu(tester, watched: [101]);

    await tapAndSettle(tester, 'Mark S1E2 watched');

    expect(repository.watchedEpisodes(1).keys, unorderedEquals([101, 102]));
    expect(find.text('S1E2 marked watched'), findsOneWidget);

    await tapAndSettle(tester, 'Undo');

    expect(repository.watchedEpisodes(1).keys, [101]);
  });

  testWidgets('drops the series and can undo it', (tester) async {
    final repository = await pumpMenu(tester, watched: [101]);

    await tapAndSettle(tester, 'Drop series');

    expect(repository.isDropped(1), isTrue);
    expect(find.text('Dropped series'), findsOneWidget);

    await tapAndSettle(tester, 'Undo');

    expect(repository.isDropped(1), isFalse);
  });

  testWidgets('a dropped series offers Resume and no shortcut', (tester) async {
    await pumpMenu(tester, watched: [101], dropped: true);

    expect(find.textContaining('Mark'), findsNothing);
    expect(find.text('Resume watching'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('a caught-up series has no shortcut', (tester) async {
    await pumpMenu(tester, watched: [101, 102, 103, 201]);

    expect(find.textContaining('Mark'), findsNothing);
    expect(find.text('Drop series'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('a completed series cannot be dropped', (tester) async {
    await pumpMenu(
      tester,
      watched: [101, 102, 103, 201],
      state: SeriesState.ended,
    );

    expect(find.text('Drop series'), findsNothing);
    expect(find.text('Remove'), findsOneWidget);
  });
}
