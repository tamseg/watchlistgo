import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/models/episode.dart';
import 'package:watchlistgo/models/episode_progress.dart';

final now = DateTime.utc(2026, 11, 27, 12);
final aired = DateTime.utc(2026, 1, 1);
final future = DateTime.utc(2027, 1, 1);

Episode ep(
  int id, {
  int show = 1,
  int season = 1,
  int? number,
  EpisodeType type = EpisodeType.regular,
  DateTime? airstamp,
  String? name,
}) => Episode(
  id: id,
  show: show,
  season: season,
  number: number ?? id % 100,
  type: type,
  airstamp: airstamp ?? aired,
  name: name,
);

final season1 = [for (var i = 101; i <= 104; i++) ep(i)];
final season2 = [
  ep(201, season: 2),
  ep(202, season: 2),
  ep(203, season: 2, airstamp: future),
];
final special = ep(900, number: null, type: EpisodeType.significantSpecial);
final minor = ep(901, number: null, type: EpisodeType.insignificantSpecial);
final recap = ep(
  902,
  number: null,
  type: EpisodeType.insignificantSpecial,
  name: 'Episode 0 Recap',
);
final episodes = [...season1, ...season2, special, minor, recap];

EpisodeProgress progress(List<int> watched) =>
    EpisodeProgress(episodes, {for (final id in watched) id: null}, now);

void main() {
  group('released', () {
    test('an exact air time counts once it has passed', () {
      expect(ep(1, airstamp: now).releasedBy(now), isTrue);
      expect(
        ep(1, airstamp: now.add(const Duration(minutes: 1))).releasedBy(now),
        isFalse,
      );
    });

    test('a date without a time counts from that UTC day', () {
      Episode dated(String date) =>
          Episode(id: 1, show: 1, season: 1, airdate: date);
      expect(dated('2026-11-27').releasedBy(now), isTrue);
      expect(dated('2026-11-28').releasedBy(now), isFalse);
    });

    test('an episode without any date is not released', () {
      expect(const Episode(id: 1, show: 1, season: 1).releasedBy(now), isFalse);
    });
  });

  group('progress', () {
    test('counts only released regular episodes', () {
      expect(progress([]).total, (watched: 0, released: 6));
    });

    test('specials never count, even when watched', () {
      expect(progress([900, 101]).total, (watched: 1, released: 6));
    });

    test('is given per season', () {
      final p = progress([101, 102, 201]);
      expect(p.progressOf(p.seasons[0].episodes), (watched: 2, released: 4));
      expect(p.progressOf(p.seasons[1].episodes), (watched: 1, released: 2));
    });
  });

  group('seasons', () {
    test('group regular episodes by show and season, in order', () {
      final linked = [
        ep(1, show: 10),
        ep(2, show: 10),
        ep(3, show: 20),
        ep(4, show: 20, season: 2),
      ];
      final groups = EpisodeProgress(linked, {}, now).seasons;
      expect(
        [for (final g in groups) (g.show, g.season, g.episodes.length)],
        [(10, 1, 2), (20, 1, 1), (20, 2, 1)],
      );
    });

    test('keep every special except recaps, apart from the seasons', () {
      final p = progress([]);
      expect(p.specials, [special, minor]);
      expect(p.seasons.expand((s) => s.episodes), isNot(contains(special)));
    });
  });

  group('next to watch', () {
    test('is the first episode when nothing is watched', () {
      expect(progress([]).nextToWatch?.id, 101);
    });

    test('follows the furthest watched episode, skipping gaps', () {
      expect(progress([101, 103]).nextToWatch?.id, 104);
    });

    test('crosses into the next season', () {
      expect(progress([101, 102, 103, 104]).nextToWatch?.id, 201);
    });

    test('ignores unreleased episodes', () {
      final p = progress([101, 102, 103, 104, 201, 202]);
      expect(p.nextToWatch, isNull);
      expect(p.caughtUp, isTrue);
    });

    test('a skipped episode does not block being caught up', () {
      expect(progress([101, 103, 104, 201, 202]).caughtUp, isTrue);
    });

    test('a watched episode beyond the gap still leaves later ones', () {
      expect(progress([201]).caughtUp, isFalse);
      expect(progress([201]).nextToWatch?.id, 202);
    });
  });

  group('bulk sets', () {
    test('up to here includes earlier seasons and fills gaps', () {
      expect(progress([102]).upTo(season2[1]), [101, 102, 103, 104, 201, 202]);
    });

    test('up to an unreleased episode or a special is empty', () {
      expect(progress([]).upTo(season2[2]), isEmpty);
      expect(progress([]).upTo(special), isEmpty);
    });

    test('a season includes only its released episodes', () {
      final p = progress([]);
      expect(p.releasedIn(p.seasons[1]), [201, 202]);
    });

    test('the whole series is every released regular episode', () {
      expect(progress([]).allReleased, [101, 102, 103, 104, 201, 202]);
    });
  });

  test('an episode list document is parsed', () {
    final list = SeriesEpisodes.fromJson({
      'tmdbId': 30984,
      'shows': [
        {'tvmazeId': 1905, 'name': 'Bleach'},
      ],
      'episodes': [
        {
          'id': 1,
          'show': 1905,
          'season': 2004,
          'number': 1,
          'type': 'regular',
          'name': 'The Day I Became a Shinigami',
          'airstamp': '2004-10-05T10:30:00+00:00',
          'airdate': '2004-10-05',
          'runtime': 25,
        },
        {
          'id': 2,
          'show': 1905,
          'season': 2006,
          'number': null,
          'type': 'significant_special',
          'name': null,
          'airstamp': null,
          'airdate': null,
          'runtime': null,
        },
      ],
    });

    expect(list.shows.single.name, 'Bleach');
    final first = list.episodes.first;
    expect(first.season, 2004);
    expect(first.airstamp, DateTime.utc(2004, 10, 5, 10, 30));
    expect(first.isRegular, isTrue);
    expect(list.episodes.last.type, EpisodeType.significantSpecial);
    expect(list.episodes.last.number, isNull);
  });
}
