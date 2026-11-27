import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/models/episode.dart';
import 'package:watchlistgo/models/episode_labels.dart';
import 'package:watchlistgo/models/episode_progress.dart';

const bleach = [
  LinkedShow(tvmazeId: 1905, name: 'Bleach'),
  LinkedShow(tvmazeId: 80375, name: 'Bleach: Thousand-Year Blood War'),
];

SeasonGroup seasonOf(int show, int season) =>
    SeasonGroup(show: show, season: season, episodes: const []);

void main() {
  group('season labels', () {
    test('a normal season is numbered', () {
      expect(seasonGroupLabel(seasonOf(1905, 2), bleach), 'Season 2');
    });

    test('a season numbered by year shows just the year', () {
      expect(seasonGroupLabel(seasonOf(1905, 2004), bleach), '2004');
    });

    test('a linked show is named without the main show name', () {
      expect(
        seasonGroupLabel(seasonOf(80375, 1), bleach),
        'Thousand-Year Blood War · Season 1',
      );
    });
  });

  group('episode labels', () {
    test('a code uses the season and number', () {
      const e = Episode(id: 1, show: 1, season: 2, number: 7);
      expect(episodeCode(e), 'S2E7');
    });

    test('a year season keeps the year readable', () {
      const e = Episode(id: 1, show: 1, season: 2005, number: 14);
      expect(episodeCode(e), '2005 E14');
    });

    test('a special is named instead of numbered', () {
      const e = Episode(id: 1, show: 1, season: 1, name: 'OVA');
      expect(episodeCode(e), 'OVA');
      expect(episodeTitle(e), 'OVA');
    });

    test('a missing title is TBA', () {
      const e = Episode(id: 1, show: 1, season: 1, number: 3);
      expect(episodeTitle(e), 'E3 · TBA');
    });

    test('a date is formatted, or TBD when unknown', () {
      const dated = Episode(id: 1, show: 1, season: 1, airdate: '2019-04-10');
      expect(episodeDate(dated), 'Apr 10, 2019');
      expect(episodeDate(const Episode(id: 1, show: 1, season: 1)), 'TBD');
    });

    test('counts read naturally', () {
      expect(episodeCount(1), '1 episode');
      expect(episodeCount(3), '3 episodes');
    });
  });
}
