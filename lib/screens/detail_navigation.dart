import 'package:material_ui/material_ui.dart';
import 'movie_detail_page.dart';
import 'series_detail_page.dart';

void openDetailPage(
  BuildContext context,
  String type,
  int id, {
  bool cache = true,
}) {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => type == 'tv'
          ? SeriesDetailPage(seriesId: id, cache: cache)
          : MovieDetailPage(movieId: id, cache: cache),
    ),
  );
}
