enum EpisodeType { regular, significantSpecial, insignificantSpecial }

const _types = {
  'regular': EpisodeType.regular,
  'significant_special': EpisodeType.significantSpecial,
  'insignificant_special': EpisodeType.insignificantSpecial,
};

class Episode {
  final int id;
  final int show;
  final int season;
  final int? number;
  final EpisodeType type;
  final String? name;
  final DateTime? airstamp;
  final String? airdate;
  final int? runtime;

  const Episode({
    required this.id,
    required this.show,
    required this.season,
    this.number,
    this.type = EpisodeType.regular,
    this.name,
    this.airstamp,
    this.airdate,
    this.runtime,
  });

  bool get isRegular => type == EpisodeType.regular;

  bool releasedBy(DateTime now) {
    final stamp = airstamp;
    if (stamp != null) return !stamp.isAfter(now);
    final date = airdate;
    if (date == null) return false;
    final today = now.toUtc().toIso8601String().substring(0, 10);
    return date.compareTo(today) <= 0;
  }

  factory Episode.fromJson(Map<String, dynamic> json) => Episode(
    id: (json['id'] as num).toInt(),
    show: (json['show'] as num).toInt(),
    season: (json['season'] as num).toInt(),
    number: (json['number'] as num?)?.toInt(),
    type: _types[json['type']] ?? EpisodeType.insignificantSpecial,
    name: json['name'] as String?,
    airstamp: DateTime.tryParse(json['airstamp'] as String? ?? '')?.toUtc(),
    airdate: json['airdate'] as String?,
    runtime: (json['runtime'] as num?)?.toInt(),
  );
}

class LinkedShow {
  final int tvmazeId;
  final String name;

  const LinkedShow({required this.tvmazeId, required this.name});

  factory LinkedShow.fromJson(Map<String, dynamic> json) => LinkedShow(
    tvmazeId: (json['tvmazeId'] as num).toInt(),
    name: json['name'] as String? ?? '',
  );
}

class SeriesEpisodes {
  final List<LinkedShow> shows;
  final List<Episode> episodes;

  const SeriesEpisodes({this.shows = const [], this.episodes = const []});

  static List<Map<String, dynamic>> _maps(Object? value) => [
    for (final item in value as List? ?? const [])
      (item as Map).cast<String, dynamic>(),
  ];

  factory SeriesEpisodes.fromJson(Map<String, dynamic> json) => SeriesEpisodes(
    shows: _maps(json['shows']).map(LinkedShow.fromJson).toList(),
    episodes: _maps(json['episodes']).map(Episode.fromJson).toList(),
  );
}
