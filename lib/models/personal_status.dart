import 'episode_progress.dart';
import 'series_info.dart';

enum PersonalStatus {
  watching('Watching', 'Nothing in progress.'),
  watchlist('Watchlist', 'Nothing on your watchlist.'),
  caughtUp('Caught Up', 'Not caught up on anything yet.'),
  completed('Completed', 'No completed series yet.'),
  dropped('Dropped', 'No dropped series.');

  final String label;
  final String emptyMessage;

  const PersonalStatus(this.label, this.emptyMessage);
}

PersonalStatus personalStatus(
  EpisodeProgress progress,
  SeriesState state, {
  bool dropped = false,
}) {
  if (dropped) return PersonalStatus.dropped;
  if (!progress.regular.any(progress.isWatched)) {
    return PersonalStatus.watchlist;
  }
  if (!progress.caughtUp) return PersonalStatus.watching;
  return state == SeriesState.ended
      ? PersonalStatus.completed
      : PersonalStatus.caughtUp;
}
