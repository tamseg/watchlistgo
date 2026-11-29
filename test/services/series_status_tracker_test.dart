import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/models/personal_status.dart';
import 'package:watchlistgo/models/series_info.dart';
import 'package:watchlistgo/services/public_documents.dart';
import '../widgets/episode_fixtures.dart';
import 'fakes.dart';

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

  test('waiting for all statuses completes once every show has one', () async {
    final (tracker, feeds, _) = await startTracker();
    var known = false;
    unawaited(tracker.allKnown.then((_) => known = true));
    await settle();
    expect(known, isFalse);

    feeds.ready(1, SeriesState.returning);
    await settle();

    expect(known, isTrue);
    expect(tracker.infoOf(1)?.state, SeriesState.returning);
  });

  test('dropping and resuming update the status', () async {
    final (tracker, feeds, repository) = await startTracker(watched: [101]);
    feeds.ready(1, SeriesState.returning);
    await settle();

    await repository.setDropped(1, dropped: true);
    await settle();
    expect(tracker.statuses[1], PersonalStatus.dropped);

    await repository.setDropped(1, dropped: false);
    await settle();
    expect(tracker.statuses[1], PersonalStatus.watching);
  });

  test('a removed show is no longer tracked', () async {
    final (tracker, feeds, repository) = await startTracker();
    feeds.ready(1, SeriesState.returning);
    await settle();

    await repository.removeSeries(1);
    await settle();

    expect(tracker.statuses, isEmpty);
    expect(feeds.info[1]!.hasListener, isFalse);
  });
}
