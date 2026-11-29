import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/models/episode.dart';
import 'package:watchlistgo/models/personal_status.dart';
import 'package:watchlistgo/models/series_info.dart';
import 'package:watchlistgo/services/public_documents.dart';
import 'package:watchlistgo/services/series_status_tracker.dart';
import 'package:watchlistgo/services/watchlist_repository.dart';
import '../widgets/episode_fixtures.dart';
import 'fakes.dart';

class Feeds {
  final info = <int, StreamController<Loaded<SeriesInfo>>>{};
  final episodes = <int, StreamController<Loaded<SeriesEpisodes>>>{};

  Stream<Loaded<SeriesInfo>> watchInfo(int id) =>
      (info[id] = StreamController()).stream;

  Stream<Loaded<SeriesEpisodes>> watchEpisodes(int id) =>
      (episodes[id] = StreamController()).stream;

  void ready(int id, SeriesState state) {
    info[id]!.add((status: LoadStatus.ready, value: SeriesInfo(state: state)));
    episodes[id]!.add((status: LoadStatus.ready, value: data));
  }
}

Future<(SeriesStatusTracker, Feeds, WatchlistRepository)> startTracker({
  List<int> watched = const [],
}) async {
  final repository = await followingRepository(1, watched: watched);
  final feeds = Feeds();
  final tracker = SeriesStatusTracker(
    repository: repository,
    watchInfo: feeds.watchInfo,
    watchEpisodes: feeds.watchEpisodes,
    now: () => now,
  );
  tracker.track([1]);
  return (tracker, feeds, repository);
}

void main() {
  test('a show has no status until its data arrives', () async {
    final (tracker, feeds, _) = await startTracker();
    feeds.info[1]!.add((
      status: LoadStatus.ready,
      value: const SeriesInfo(state: SeriesState.ended),
    ));
    await settle();

    expect(tracker.statuses, isEmpty);
  });

  test('a show gets its status once its data arrives', () async {
    final (tracker, feeds, _) = await startTracker(watched: [101]);
    feeds.ready(1, SeriesState.returning);
    await settle();

    expect(tracker.statuses, {1: PersonalStatus.watching});
  });

  test('marking episodes updates the status', () async {
    final (tracker, feeds, repository) = await startTracker(watched: [101]);
    feeds.ready(1, SeriesState.ended);
    await settle();
    var notified = 0;
    tracker.addListener(() => notified++);

    await repository.setEpisodesWatched(1, [102, 103, 201], watched: true);
    await settle();

    expect(tracker.statuses[1], PersonalStatus.completed);
    expect(notified, greaterThan(0));
  });

  test('untracked shows are forgotten', () async {
    final (tracker, feeds, _) = await startTracker();
    feeds.ready(1, SeriesState.returning);
    await settle();

    tracker.track([]);

    expect(tracker.statuses, isEmpty);
    expect(feeds.info[1]!.hasListener, isFalse);
  });
}
