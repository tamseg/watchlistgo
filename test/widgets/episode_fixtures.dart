import 'package:watchlistgo/models/episode.dart';
import 'package:watchlistgo/services/public_documents.dart';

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
