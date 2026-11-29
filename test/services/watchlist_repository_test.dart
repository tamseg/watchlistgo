import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/models/tracked_title.dart';
import 'package:watchlistgo/services/library_store.dart';
import 'package:watchlistgo/services/watchlist_repository.dart';
import 'fakes.dart';

const uid = 'user-1';
final _start = DateTime.utc(2026, 11, 25);

MovieRecord movie(
  int id, {
  bool removed = false,
  MovieStatus status = MovieStatus.watchlist,
  int addedMinute = 0,
}) => MovieRecord(
  tmdbId: id,
  title: 'Movie $id',
  status: status,
  removed: removed,
  addedAt: _start.add(Duration(minutes: addedMinute)),
);

SeriesRecord series(int id, {bool removed = false, int addedMinute = 0}) =>
    SeriesRecord(
      tmdbId: id,
      title: 'Series $id',
      removed: removed,
      addedAt: _start.add(Duration(minutes: addedMinute)),
    );

Map<int, T> byId<T>(List<T> records, int Function(T) id) => {
  for (final r in records) id(r): r,
};

class TestClock {
  var _minutes = 1000;
  DateTime now() => _start.add(Duration(minutes: _minutes++));
}

class Harness {
  final FakeDatabase db;
  final FakeConnectivity connectivity;
  final WatchlistRepository repository;
  String? signedInUid;
  final List<List<int>> requested;
  final List<List<int>> requestedDaily;

  Harness._(
    this.db,
    this.connectivity,
    this.repository,
    this.signedInUid,
    this.requested,
    this.requestedDaily,
  );
}

Future<Harness> start({
  FakeDatabase? db,
  FakeConnectivity? connectivity,
  String? signedInUid = uid,
  List<MovieRecord> localMovies = const [],
  List<SeriesRecord> localSeries = const [],
  String? lastLinkedUid,
  bool keepStorage = false,
  Duration uploadDelay = Duration.zero,
}) async {
  if (!keepStorage) {
    resetPreferences({'lastLinkedUid': ?lastLinkedUid});
    final store = LibraryStore();
    await store.saveMovies(byId(localMovies, (m) => m.tmdbId));
    await store.saveSeries(byId(localSeries, (s) => s.tmdbId));
  }

  final database = db ?? FakeDatabase();
  final network = connectivity ?? FakeConnectivity();
  late final Harness harness;
  final clock = TestClock();
  final requested = <List<int>>[];
  final requestedDaily = <List<int>>[];
  final repository = WatchlistRepository(
    db: database,
    connectivity: network,
    currentUid: () => harness.signedInUid,
    restoredUid: () async => signedInUid,
    now: clock.now,
    requestSeries: (ids) async => requested.add(ids),
    requestSeriesDaily: (ids) async => requestedDaily.add(ids),
    uploadDelay: uploadDelay,
  );
  harness = Harness._(
    database,
    network,
    repository,
    signedInUid,
    requested,
    requestedDaily,
  );
  await repository.init();
  await repository.startupSync;
  return harness;
}

void main() {
  group('series data for signed-out users', () {
    test('a followed series is requested right away', () async {
      final h = await start(signedInUid: null);
      await h.repository.addSeries(7);
      expect(h.requested, [
        [7],
      ]);
    });

    test('the whole list is requested at startup', () async {
      final h = await start(
        signedInUid: null,
        localSeries: [series(1), series(2, addedMinute: 1)],
      );
      expect(h.requestedDaily, [
        [1, 2],
      ]);
    });

    test('signed-in users are resolved by the backend instead', () async {
      final h = await start(localSeries: [series(1)]);
      await h.repository.addSeries(7);
      expect(h.requested, isEmpty);
      expect(h.requestedDaily, isEmpty);
    });
  });

  group('local changes', () {
    test('are written as records', () async {
      final h = await start();

      await h.repository.addMovie(10, title: 'Dune');
      await h.repository.addSeries(20, title: 'Fallout');

      expect(h.db.movieRecords[10]!.title, 'Dune');
      expect(h.db.movieRecords[10]!.removed, isFalse);
      expect(h.db.seriesRecords[20]!.title, 'Fallout');
    });

    test('removals become markers', () async {
      final h = await start();
      await h.repository.addMovie(10);

      await h.repository.removeMovie(10);

      expect(h.repository.currentMoviesIds, isEmpty);
      expect(h.db.movieRecords[10]!.removed, isTrue);
    });

    test('restoring a removed series keeps its place', () async {
      final h = await start();
      await h.repository.addSeries(1);
      await h.repository.addSeries(2);
      await h.repository.removeSeries(1);

      await h.repository.restoreSeries(1);

      expect(h.repository.currentSeriesIds, [1, 2]);
      expect(h.db.seriesRecords[1]!.removed, isFalse);
    });

    test('restoring a removed movie keeps its watched status', () async {
      final h = await start();
      await h.repository.addMovie(10, title: 'Dune');
      await h.repository.setMovieStatus(10, MovieStatus.watched);
      final watchedAt = h.repository.currentMovies.single.watchedAt;
      await h.repository.removeMovie(10);

      await h.repository.restoreMovie(10);

      final movie = h.repository.currentMovies.single;
      expect(movie.status, MovieStatus.watched);
      expect(movie.watchedAt, watchedAt);
      expect(h.repository.movieTitle(10), 'Dune');
      expect(h.db.movieRecords[10]!.removed, isFalse);
    });

    test('dropping a series is saved and synced', () async {
      final h = await start();
      await h.repository.addSeries(1);

      await h.repository.setDropped(1, dropped: true);

      expect(h.repository.isDropped(1), isTrue);
      expect(h.db.seriesRecords[1]!.status, SeriesStatus.dropped);

      await h.repository.setDropped(1, dropped: false);

      expect(h.repository.isDropped(1), isFalse);
      expect(h.db.seriesRecords[1]!.status, SeriesStatus.following);
    });

    test('keep the order titles were added in', () async {
      final h = await start();

      await h.repository.addSeries(3);
      await h.repository.addSeries(1);
      await h.repository.addSeries(2);

      expect(h.repository.currentSeriesIds, [3, 1, 2]);
    });

    test('re-adding a removed title puts it at the end', () async {
      final h = await start();
      await h.repository.addSeries(1);
      await h.repository.addSeries(2);
      await h.repository.removeSeries(1);

      await h.repository.addSeries(1);

      expect(h.repository.currentSeriesIds, [2, 1]);
      expect(h.db.seriesRecords[1]!.removed, isFalse);
    });

    test('are survived by a restart', () async {
      final h = await start();
      await h.repository.addMovie(10, title: 'Dune');

      final again = await start(
        db: h.db,
        signedInUid: null,
        localMovies: [movie(10)],
      );

      expect(again.repository.currentMoviesIds, [10]);
    });

    test('are queued while offline and sent on reconnect', () async {
      final network = FakeConnectivity(connected: false);
      final h = await start(connectivity: network);

      await h.repository.addSeries(1);
      expect(h.db.seriesRecords, isEmpty);

      network.setConnected(true);
      await settle();
      expect(h.db.seriesRecords.keys, [1]);
    });

    test('are queued when a cloud write fails', () async {
      final network = FakeConnectivity();
      final h = await start(connectivity: network);
      h.db.failWrites = true;

      await h.repository.addMovie(3);
      expect(h.db.movieRecords, isEmpty);

      h.db.failWrites = false;
      network.setConnected(true);
      await settle();
      expect(h.db.movieRecords.keys, [3]);
    });
  });

  group('movie status', () {
    test('marking watched is saved and synced with a watched date', () async {
      final h = await start();
      await h.repository.addMovie(10);

      await h.repository.setMovieStatus(10, MovieStatus.watched);

      final local = h.repository.currentMovies.single;
      expect(local.status, MovieStatus.watched);
      expect(local.watchedAt, isNotNull);
      expect(h.db.movieRecords[10]!.status, MovieStatus.watched);
      expect(h.db.movieRecords[10]!.watchedAt, isNotNull);
    });

    test('marking unwatched clears the watched date', () async {
      final h = await start();
      await h.repository.addMovie(10);
      await h.repository.setMovieStatus(10, MovieStatus.watched);

      await h.repository.setMovieStatus(10, MovieStatus.watchlist);

      expect(h.db.movieRecords[10]!.status, MovieStatus.watchlist);
      expect(h.db.movieRecords[10]!.watchedAt, isNull);
    });

    test('ignores removed titles', () async {
      final h = await start();
      await h.repository.addMovie(10);
      await h.repository.removeMovie(10);

      await h.repository.setMovieStatus(10, MovieStatus.watched);

      expect(h.db.movieRecords[10]!.status, MovieStatus.watchlist);
    });
  });

  group('startup sync', () {
    test('takes cloud records over stale local ones', () async {
      final db = FakeDatabase();
      db.movieRecords.addAll({
        1: movie(1, status: MovieStatus.watched),
        2: movie(2, addedMinute: 1),
      });
      final h = await start(db: db, localMovies: [movie(1)]);

      expect(h.repository.currentMoviesIds, [1, 2]);
    });

    test('a cloud removal beats a restored stale copy', () async {
      final db = FakeDatabase();
      db.seriesRecords[5] = series(5, removed: true);
      final h = await start(db: db, localSeries: [series(5)]);

      expect(h.repository.currentSeriesIds, isEmpty);
    });

    test('uploads titles the cloud does not have', () async {
      final h = await start(localMovies: [movie(1)]);

      expect(h.db.movieRecords.keys, [1]);
    });

    test('keeps a local edit that is still waiting to be sent', () async {
      final db = FakeDatabase();
      db.movieRecords[1] = movie(1);
      final first = await start(db: db, localMovies: [movie(1)]);
      db.failWrites = true;
      await first.repository.removeMovie(1);

      final again = await start(db: db, keepStorage: true);

      expect(db.movieRecords[1]!.removed, isFalse);
      expect(again.repository.currentMoviesIds, isEmpty);
    });

    test('keeps titles stored on the phone across a restart', () async {
      final first = await start(localMovies: [movie(1)]);
      await first.repository.addMovie(2);

      final again = await start(db: first.db, keepStorage: true);

      expect(again.repository.currentMoviesIds, [1, 2]);
    });

    test('is skipped when signed out', () async {
      final db = FakeDatabase();
      db.movieRecords[1] = movie(1);
      final h = await start(db: db, signedInUid: null);

      expect(h.repository.currentMoviesIds, isEmpty);
    });

    test('keeps local records when the cloud read fails', () async {
      final db = FakeDatabase()..failReads = true;
      final h = await start(db: db, localSeries: [series(5)]);

      expect(h.repository.currentSeriesIds, [5]);
    });

    test('never writes over cloud records', () async {
      final db = FakeDatabase();
      db.movieRecords[1] = movie(1, status: MovieStatus.watched);
      await start(db: db, localMovies: [movie(1)]);

      expect(db.movieRecords[1]!.status, MovieStatus.watched);
    });
  });

  group('account linking', () {
    test('restored stale lists never remove or revive cloud titles', () async {
      final db = FakeDatabase();
      db.seriesRecords.addAll({
        1: series(1),
        2: series(2, removed: true),
        3: series(3, addedMinute: 1),
      });
      final h = await start(
        db: db,
        signedInUid: null,
        localSeries: [series(1), series(2)],
        lastLinkedUid: uid,
      );
      h.signedInUid = uid;

      await h.repository.onAccountLinked(uid);

      expect(h.repository.currentSeriesIds, [1, 3]);
      expect(db.seriesRecords[2]!.removed, isTrue);
      expect(db.seriesRecords[3]!.removed, isFalse);
    });

    test('sends edits made while signed out', () async {
      final db = FakeDatabase();
      db.movieRecords[1] = movie(1);
      final h = await start(db: db, signedInUid: null, localMovies: [movie(1)]);
      await h.repository.removeMovie(1);
      await h.repository.addMovie(2);
      expect(db.movieRecords[1]!.removed, isFalse);
      h.signedInUid = uid;

      await h.repository.onAccountLinked(uid);

      expect(db.movieRecords[1]!.removed, isTrue);
      expect(db.movieRecords[2]!.removed, isFalse);
      expect(h.repository.currentMoviesIds, [2]);
    });

    test('uploads local titles to an empty cloud', () async {
      final db = FakeDatabase();
      final h = await start(db: db, signedInUid: null, localMovies: [movie(1)]);
      h.signedInUid = uid;

      final result = await h.repository.onAccountLinked(uid);

      expect(result, LinkResult.synced);
      expect(db.movieRecords.keys, [1]);
    });

    test('downloads cloud titles to an empty phone', () async {
      final db = FakeDatabase();
      db.seriesRecords[7] = series(7);
      final h = await start(db: db, signedInUid: null);
      h.signedInUid = uid;

      final result = await h.repository.onAccountLinked(uid);

      expect(result, LinkResult.synced);
      expect(h.repository.currentSeriesIds, [7]);
    });

    test('asks before mixing data from a different account', () async {
      final db = FakeDatabase();
      db.movieRecords[1] = movie(1);
      final h = await start(
        db: db,
        signedInUid: null,
        localMovies: [movie(9)],
        lastLinkedUid: 'someone-else',
      );
      h.signedInUid = uid;

      final result = await h.repository.onAccountLinked(uid);

      expect(result, LinkResult.conflictNeedsConfirmation);
      expect(db.movieRecords.keys, [1]);
      expect(h.repository.currentMoviesIds, [9]);
    });

    test('fails without touching the cloud when it cannot be read', () async {
      final db = FakeDatabase()..failReads = true;
      db.movieRecords[1] = movie(1);
      final h = await start(db: db, signedInUid: null, localMovies: [movie(9)]);
      h.signedInUid = uid;

      await expectLater(h.repository.onAccountLinked(uid), throwsException);
      expect(db.movieRecords.keys, [1]);
    });
  });

  group('episode progress', () {
    Future<Harness> following({
      FakeConnectivity? connectivity,
      String? signedInUid = uid,
      Duration uploadDelay = Duration.zero,
    }) async {
      final h = await start(
        connectivity: connectivity,
        signedInUid: signedInUid,
        uploadDelay: uploadDelay,
      );
      await h.repository.addSeries(1);
      return h;
    }

    Future<void> mark(
      Harness h,
      List<int> ids, {
      bool watched = true,
      bool timeKnown = true,
    }) async {
      await h.repository.setEpisodesWatched(
        1,
        ids,
        watched: watched,
        timeKnown: timeKnown,
      );
      await settle();
    }

    WatchedEpisodes local(Harness h) => h.repository.watchedEpisodes(1);
    WatchedEpisodes cloud(Harness h) => h.db.seriesRecords[1]!.watched;

    test('marking an episode stores when and uploads it', () async {
      final h = await following();

      await mark(h, [101]);

      expect(local(h).keys, [101]);
      expect(local(h)[101], isNotNull);
      expect(cloud(h), local(h));
    });

    test('marking one episode leaves earlier ones unwatched', () async {
      final h = await following();

      await mark(h, [103]);

      expect(local(h).keys, [103]);
    });

    test('marks without a known time are stored as unknown', () async {
      final h = await following();

      await mark(h, [101, 102], timeKnown: false);

      expect(local(h), {101: null, 102: null});
    });

    test('marking again keeps the original time', () async {
      final h = await following();
      await mark(h, [101]);
      final first = local(h)[101];

      await mark(h, [101, 102]);

      expect(local(h)[101], first);
      expect(local(h)[102], isNot(first));
    });

    test('unmarking removes only the given episodes', () async {
      final h = await following();
      await mark(h, [101, 102, 103]);

      await mark(h, [102], watched: false);

      expect(local(h).keys, unorderedEquals([101, 103]));
      expect(cloud(h).keys, unorderedEquals([101, 103]));
    });

    test('undo restores the exact previous marks', () async {
      final h = await following();
      await mark(h, [101]);
      final before = Map.of(local(h));

      final undo = await h.repository.setEpisodesWatched(1, [
        101,
        102,
        103,
      ], watched: true);
      await h.repository.undoEpisodes(undo!);
      await settle();

      expect(local(h), before);
      expect(cloud(h), before);
    });

    test('quick changes are uploaded together', () async {
      final h = await following(uploadDelay: const Duration(milliseconds: 50));
      final writesBefore = h.db.seriesWrites;

      for (final id in [101, 102, 103]) {
        await h.repository.setEpisodesWatched(1, [id], watched: true);
      }
      expect(h.db.seriesWrites, writesBefore);
      await Future<void>.delayed(const Duration(milliseconds: 100));

      expect(h.db.seriesWrites, writesBefore + 1);
      expect(cloud(h).keys, unorderedEquals([101, 102, 103]));
    });

    test('a change is not lost if the app closes before uploading', () async {
      final h = await following(uploadDelay: const Duration(hours: 1));
      await h.repository.setEpisodesWatched(1, [101], watched: true);
      h.repository.dispose();

      final again = await start(db: h.db, keepStorage: true);

      expect(again.repository.watchedEpisodes(1).keys, [101]);
      expect(h.db.seriesRecords[1]!.watched.keys, [101]);
    });

    test('marks made offline are uploaded on reconnect', () async {
      final network = FakeConnectivity(connected: false);
      final h = await following(connectivity: network);
      await mark(h, [101]);
      expect(h.db.seriesRecords, isEmpty);

      network.setConnected(true);
      await settle();

      expect(cloud(h).keys, [101]);
    });

    test('marks made while signed out are sent on linking', () async {
      final h = await following(signedInUid: null);
      await mark(h, [101]);
      h.signedInUid = uid;

      await h.repository.onAccountLinked(uid);

      expect(cloud(h).keys, [101]);
    });

    test('a series that is not followed cannot be marked', () async {
      final h = await start();

      final undo = await h.repository.setEpisodesWatched(1, [
        101,
      ], watched: true);

      expect(undo, isNull);
      expect(h.db.seriesRecords, isEmpty);
    });

    test('removing and re-adding a series keeps its progress', () async {
      final h = await following();
      await mark(h, [101]);

      await h.repository.removeSeries(1);
      expect(local(h), isEmpty);
      await h.repository.addSeries(1);

      expect(local(h).keys, [101]);
      expect(cloud(h).keys, [101]);
    });

    test('clearing everything wipes progress too', () async {
      final h = await following();
      await mark(h, [101]);

      await h.repository.clearAll();
      await h.repository.addSeries(1);

      expect(local(h), isEmpty);
      expect(cloud(h), isEmpty);
    });

    test('progress changes are streamed', () async {
      final h = await following();
      final seen = <WatchedEpisodes>[];
      final sub = h.repository.watchedStream(1).listen(seen.add);

      await mark(h, [101]);
      await sub.cancel();

      expect(seen.last.keys, [101]);
    });
  });

  test(
    'replacing local data takes the cloud records and drops unsent edits',
    () async {
      final db = FakeDatabase();
      db.movieRecords[1] = movie(1);
      final h = await start(db: db, signedInUid: null, localMovies: [movie(9)]);
      await h.repository.addMovie(8);
      h.signedInUid = uid;

      await h.repository.confirmReplace(uid);
      await h.repository.onAccountLinked(uid);

      expect(h.repository.currentMoviesIds, [1]);
      expect(db.movieRecords.keys, [1]);
    },
  );

  test('clearing marks every title removed locally and in the cloud', () async {
    final h = await start();
    await h.repository.addMovie(1);
    await h.repository.addSeries(2);

    await h.repository.clearAll();

    expect(h.repository.currentMoviesIds, isEmpty);
    expect(h.repository.currentSeriesIds, isEmpty);
    expect(h.db.movieRecords[1]!.removed, isTrue);
    expect(h.db.seriesRecords[2]!.removed, isTrue);
  });
}
