import 'package:flutter_test/flutter_test.dart';
import 'package:watchlistgo/widgets/tmdb_preload.dart';

Map<String, dynamic> details(List<Map<String, Object>> genres) => {
  'genres': genres,
};

void main() {
  test('combined TV genres are split into single genres', () {
    final genres = genresOf(
      details([
        {'id': 10759, 'name': 'Action & Adventure'},
        {'id': 18, 'name': 'Drama'},
        {'id': 10765, 'name': 'Sci-Fi & Fantasy'},
        {'id': 10768, 'name': 'War & Politics'},
      ]),
    );

    expect(genres, [
      'Action',
      'Adventure',
      'Drama',
      'Sci-Fi',
      'Fantasy',
      'War',
      'Politics',
    ]);
  });

  test('Science Fiction is shown as Sci-Fi, and only once', () {
    final genres = genresOf(
      details([
        {'id': 878, 'name': 'Science Fiction'},
        {'id': 10765, 'name': 'Sci-Fi & Fantasy'},
      ]),
    );

    expect(genres, ['Sci-Fi', 'Fantasy']);
  });

  test('a genre listed twice after splitting is kept once', () {
    final genres = genresOf(
      details([
        {'id': 28, 'name': 'Action'},
        {'id': 10759, 'name': 'Action & Adventure'},
      ]),
    );

    expect(genres, ['Action', 'Adventure']);
  });

  test('missing or empty genres give no genres', () {
    expect(genresOf({}), isEmpty);
    expect(
      genresOf(
        details([
          {'id': 1, 'name': ''},
        ]),
      ),
      isEmpty,
    );
  });
}
