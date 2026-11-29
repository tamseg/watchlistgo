import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/services/watchlist_repository.dart';
import 'package:watchlistgo/widgets/series_card_menu.dart';
import '../services/fakes.dart';
import 'episode_fixtures.dart';

Future<WatchlistRepository> pumpMenu(
  WidgetTester tester, {
  List<int> watched = const [],
}) async {
  final repository = (await tester.runAsync(
    () => followingRepository(1, watched: watched),
  ))!;
  await tester.pumpWidget(
    MaterialApp(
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
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byIcon(Icons.more_vert));
  await tester.pumpAndSettle();
  return repository;
}

void main() {
  testWidgets('offers the next episode first', (tester) async {
    await pumpMenu(tester, watched: [101]);

    expect(find.text('Mark S1E2 watched'), findsOneWidget);
    expect(find.text('Remove'), findsOneWidget);
    expect(find.byType(Divider), findsOneWidget);
  });

  testWidgets('marks the next episode and can undo it', (tester) async {
    final repository = await pumpMenu(tester, watched: [101]);

    await tester.tap(find.text('Mark S1E2 watched'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(repository.watchedEpisodes(1).keys, unorderedEquals([101, 102]));
    expect(find.text('S1E2 marked watched'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await tester.runAsync(() => Future<void>.delayed(Duration.zero));
    await tester.pumpAndSettle();

    expect(repository.watchedEpisodes(1).keys, [101]);
  });

  testWidgets('hides the shortcut when caught up', (tester) async {
    await pumpMenu(tester, watched: [101, 102, 103, 201]);

    expect(find.textContaining('Mark'), findsNothing);
    expect(find.text('Remove'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });
}
