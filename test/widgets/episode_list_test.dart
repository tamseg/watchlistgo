import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/models/episode.dart';
import 'package:watchlistgo/services/public_documents.dart';
import 'package:watchlistgo/services/watchlist_repository.dart';
import 'package:watchlistgo/widgets/episode_list.dart';
import '../services/fakes.dart';

final now = DateTime.utc(2026, 11, 27, 12);
final aired = DateTime.utc(2026, 1, 1);

Episode ep(int id, int season, int number, {DateTime? airstamp}) => Episode(
  id: id,
  show: 1,
  season: season,
  number: number,
  name: 'Episode $id',
  airstamp: airstamp ?? aired,
);

final data = SeriesEpisodes(
  shows: const [LinkedShow(tvmazeId: 1, name: 'Show')],
  episodes: [
    ep(101, 1, 1),
    ep(102, 1, 2),
    ep(103, 1, 3),
    ep(201, 2, 1),
    ep(202, 2, 2, airstamp: DateTime.utc(2027)),
  ],
);

Future<WatchlistRepository> pumpList(
  WidgetTester tester, {
  SeriesEpisodes? episodes,
  List<int> watched = const [],
}) async {
  late WatchlistRepository repository;
  await tester.runAsync(() async {
    resetPreferences();
    repository = WatchlistRepository(
      db: FakeDatabase(),
      connectivity: FakeConnectivity(),
      currentUid: () => null,
      restoredUid: () async => null,
      uploadDelay: Duration.zero,
    );
    await repository.init();
    await repository.addSeries(1);
    if (watched.isNotEmpty) {
      await repository.setEpisodesWatched(1, watched, watched: true);
    }
  });
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: CustomScrollView(
          slivers: [
            EpisodeList(
              seriesId: 1,
              repository: repository,
              watch: () => Stream.value((
                status: LoadStatus.ready,
                value: episodes ?? data,
              )),
              now: () => now,
            ),
          ],
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repository;
}

Future<void> act(WidgetTester tester, Future<void> Function() action) async {
  await tester.runAsync(action);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('opens on the season with the next episode', (tester) async {
    await pumpList(tester, watched: [101, 102, 103]);

    expect(find.text('Next to watch · S2E1'), findsOneWidget);
    expect(find.text('3 of 4 released episodes watched'), findsOneWidget);
    expect(find.text('E1 · Episode 201'), findsOneWidget);
    expect(find.text('E1 · Episode 101'), findsNothing);
  });

  testWidgets('ticking an episode marks only that one', (tester) async {
    final repository = await pumpList(tester);

    await act(tester, () async {
      await tester.tap(find.text('E3 · Episode 103'));
      await tester.pump();
    });

    expect(repository.watchedEpisodes(1).keys, [103]);
    expect(find.text('Next to watch · S2E1'), findsOneWidget);
  });

  testWidgets('an unreleased episode cannot be ticked', (tester) async {
    final repository = await pumpList(tester, watched: [101, 102, 103]);

    await act(tester, () async {
      await tester.tap(find.text('E2 · Episode 202'));
      await tester.pump();
    });

    expect(repository.watchedEpisodes(1).keys, isNot(contains(202)));
  });

  testWidgets('up to here fills earlier gaps and can be undone', (
    tester,
  ) async {
    final repository = await pumpList(tester, watched: [102]);
    await tester.tap(find.text('Season 2'));
    await tester.pumpAndSettle();

    final row = find.ancestor(
      of: find.text('E1 · Episode 201'),
      matching: find.byType(Row),
    );
    await tester.tap(
      find.descendant(of: row.first, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    await act(tester, () async {
      await tester.tap(find.text('Mark watched up to S2E1'));
      await tester.pumpAndSettle();
    });

    expect(
      repository.watchedEpisodes(1).keys,
      unorderedEquals([101, 102, 103, 201]),
    );
    expect(find.text('Marked 3 episodes watched'), findsOneWidget);

    await tester.tap(find.text('Undo'));
    await act(tester, () => Future<void>.delayed(Duration.zero));

    expect(repository.watchedEpisodes(1).keys, [102]);
    expect(find.text('Undo'), findsNothing);
  });

  testWidgets('a season is marked from its menu', (tester) async {
    final repository = await pumpList(tester);

    final header = find.ancestor(
      of: find.text('Season 1'),
      matching: find.byType(Row),
    );
    await tester.tap(
      find.descendant(of: header.first, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();
    await act(tester, () async {
      await tester.tap(find.text('Mark season watched'));
      await tester.pumpAndSettle();
    });

    expect(
      repository.watchedEpisodes(1).keys,
      unorderedEquals([101, 102, 103]),
    );
    expect(find.text('3/3'), findsOneWidget);
  });

  testWidgets('a show without a TVmaze match has no list', (tester) async {
    await pumpList(tester, episodes: const SeriesEpisodes());

    expect(find.text('Episode list unavailable'), findsOneWidget);
  });

  testWidgets('a show with nothing announced says so', (tester) async {
    await pumpList(
      tester,
      episodes: const SeriesEpisodes(
        shows: [LinkedShow(tvmazeId: 1, name: 'Show')],
      ),
    );

    expect(find.text('No episodes announced yet'), findsOneWidget);
  });

  testWidgets('only later seasons mention earlier ones', (tester) async {
    await pumpList(tester);

    final row = find.ancestor(
      of: find.text('E2 · Episode 102'),
      matching: find.byType(Row),
    );
    await tester.tap(
      find.descendant(of: row.first, matching: find.byIcon(Icons.more_vert)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Mark watched up to S1E2'), findsOneWidget);
    expect(find.text('Includes earlier seasons'), findsNothing);
  });
}
