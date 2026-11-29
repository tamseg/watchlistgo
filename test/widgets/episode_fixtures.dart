import 'dart:async';
import 'package:watchlistgo/models/episode.dart';
import 'package:watchlistgo/models/series_info.dart';
import 'package:watchlistgo/services/public_documents.dart';
import 'package:watchlistgo/services/series_status_tracker.dart';
import 'package:watchlistgo/services/watchlist_repository.dart';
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

Stream<Loaded<SeriesEpisodes>> readyEpisodes(SeriesEpisodes episodes) =>
    Stream.value((status: LoadStatus.ready, value: episodes));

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
  return (tracker, feeds, repository);
}
