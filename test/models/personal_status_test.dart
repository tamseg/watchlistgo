import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/models/episode_progress.dart';
import 'package:watchlistgo/models/personal_status.dart';
import 'package:watchlistgo/models/series_info.dart';
import '../widgets/episode_fixtures.dart';

PersonalStatus statusOf(
  List<int> watched, {
  SeriesState state = SeriesState.returning,
  bool dropped = false,
}) => personalStatus(
  EpisodeProgress(data.episodes, {for (final id in watched) id: null}, now),
  state,
  dropped: dropped,
);

void main() {
  test('nothing watched is on the watchlist', () {
    expect(statusOf([]), PersonalStatus.watchlist);
  });

  test('a show with nothing released is on the watchlist', () {
    final progress = EpisodeProgress([], const {}, now);
    expect(
      personalStatus(progress, SeriesState.announced),
      PersonalStatus.watchlist,
    );
  });

  test('released episodes left after the furthest watched is watching', () {
    expect(statusOf([101]), PersonalStatus.watching);
  });

  test('a skipped episode does not keep a show in watching', () {
    expect(statusOf([101, 103, 201]), PersonalStatus.caughtUp);
  });

  test('everything released watched is caught up', () {
    expect(statusOf([101, 102, 103, 201]), PersonalStatus.caughtUp);
  });

  test('caught up on an ended show is completed', () {
    expect(
      statusOf([101, 102, 103, 201], state: SeriesState.ended),
      PersonalStatus.completed,
    );
  });

  test('an announced revival moves completed back to caught up', () {
    for (final state in [
      SeriesState.announced,
      SeriesState.dated,
      SeriesState.returning,
    ]) {
      expect(
        statusOf([101, 102, 103, 201], state: state),
        PersonalStatus.caughtUp,
      );
    }
  });

  test('new episodes of a completed show move it back to watching', () {
    expect(
      statusOf([101, 102], state: SeriesState.ended),
      PersonalStatus.watching,
    );
  });

  test('dropped wins over everything', () {
    expect(statusOf([], dropped: true), PersonalStatus.dropped);
    expect(
      statusOf([101, 102, 103, 201], state: SeriesState.ended, dropped: true),
      PersonalStatus.dropped,
    );
  });
}
