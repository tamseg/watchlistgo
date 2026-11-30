import 'episode.dart';
import 'tracked_title.dart';

typedef Progress = ({int watched, int released});

class SeasonGroup {
  final int show;
  final int season;
  final List<Episode> episodes;

  const SeasonGroup({
    required this.show,
    required this.season,
    required this.episodes,
  });
}

class EpisodeProgress {
  final List<Episode> regular;
  final List<Episode> specials;
  final WatchedEpisodes watched;
  final DateTime now;

  EpisodeProgress(List<Episode> episodes, this.watched, this.now)
    : regular = [
        for (final e in episodes)
          if (e.isRegular) e,
      ],
      specials = [
        for (final e in episodes)
          if (!e.isRegular && !_recap.hasMatch(e.name ?? '')) e,
      ];

  static final _recap = RegExp(r'\brecap\b', caseSensitive: false);

  late final List<Episode> released = [
    for (final e in regular)
      if (e.releasedBy(now)) e,
  ];

  bool isWatched(Episode episode) => watched.containsKey(episode.id);

  late final List<SeasonGroup> seasons = () {
    final groups = <SeasonGroup>[];
    for (final e in regular) {
      final last = groups.lastOrNull;
      if (last != null && last.show == e.show && last.season == e.season) {
        last.episodes.add(e);
      } else {
        groups.add(SeasonGroup(show: e.show, season: e.season, episodes: [e]));
      }
    }
    return groups;
  }();

  Progress progressOf(Iterable<Episode> episodes) {
    final released = episodes.where((e) => e.isRegular && e.releasedBy(now));
    return (
      watched: released.where(isWatched).length,
      released: released.length,
    );
  }

  Progress get total => progressOf(regular);

  Episode? get nextToWatch {
    final furthest = released.lastIndexWhere(isWatched);
    for (final e in released.skip(furthest + 1)) {
      if (!isWatched(e)) return e;
    }
    return null;
  }

  bool get caughtUp => nextToWatch == null;

  List<int> upTo(Episode episode) {
    final index = released.indexWhere((e) => e.id == episode.id);
    return [for (final e in released.take(index + 1)) e.id];
  }

  List<int> releasedIn(SeasonGroup season) => [
    for (final e in season.episodes)
      if (e.releasedBy(now)) e.id,
  ];

  List<int> get allReleased => [for (final e in released) e.id];
}
