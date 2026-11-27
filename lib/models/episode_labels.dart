import 'episode.dart';
import 'episode_progress.dart';
import 'series_info.dart';
import 'series_status.dart';

const _firstYearSeason = 1900;

final _isoDate = RegExp(r'^\d{4}-\d{2}-\d{2}$');

bool _isYear(int season) => season >= _firstYearSeason;

String seasonGroupLabel(SeasonGroup group, List<LinkedShow> shows) {
  final season = _isYear(group.season)
      ? '${group.season}'
      : 'Season ${group.season}';
  if (shows.isEmpty || group.show == shows.first.tvmazeId) return season;
  final show = shows.where((s) => s.tvmazeId == group.show).firstOrNull;
  if (show == null) return season;
  final name = stripShowName(show.name, shows.first.name);
  return name.isEmpty ? season : '$name · $season';
}

String episodeCode(Episode episode) {
  final number = episode.number;
  if (number == null) return episode.name ?? 'Special';
  return _isYear(episode.season)
      ? '${episode.season} E$number'
      : 'S${episode.season}E$number';
}

String episodeTitle(Episode episode) {
  final number = episode.number;
  final name = episode.name ?? 'TBA';
  return number == null ? name : 'E$number · $name';
}

String episodeDate(Episode episode) {
  final date = episode.airdate ?? episode.airstamp?.toIso8601String();
  final day = date != null && date.length >= 10 ? date.substring(0, 10) : null;
  if (day == null || !_isoDate.hasMatch(day)) return 'TBD';
  return formatReleaseDate(ReleaseDate(day, DatePrecision.day));
}

String episodeCount(int count) => count == 1 ? '1 episode' : '$count episodes';
