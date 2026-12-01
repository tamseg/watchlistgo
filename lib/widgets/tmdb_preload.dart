import 'dart:async';
import 'package:material_ui/material_ui.dart';
import '../services/tmdb_service.dart';
import 'logo_widget.dart';
import 'skeleton.dart';

const _imageBase = 'https://image.tmdb.org/t/p';
const unknownTitle = 'Unknown title';

String? tmdbImageUrl(Object? path, String size) =>
    path == null ? null : '$_imageBase/$size$path';

String? backdropUrlOf(Map<String, dynamic> details) =>
    tmdbImageUrl(details['backdrop_path'], 'w1280');

String? posterUrlOf(Map<String, dynamic> details) =>
    tmdbImageUrl(details['poster_path'], 'w200');

String? titleOf(Map<String, dynamic> details) =>
    (details['title'] ?? details['name']) as String?;

String ratingOf(Map<String, dynamic> details) =>
    (details['vote_average'] as num?)?.toStringAsFixed(1) ?? 'N/A';

const _normalizedGenres = {
  878: ['Sci-Fi'],
  10759: ['Action', 'Adventure'],
  10765: ['Sci-Fi', 'Fantasy'],
  10768: ['War', 'Politics'],
};

List<String> _genreNames(Map genre) =>
    _normalizedGenres[genre['id']] ??
    [if (genre['name'] case final String name when name.isNotEmpty) name];

List<String> genresOf(Map<String, dynamic> details) => {
  for (final genre in details['genres'] as List? ?? const [])
    ..._genreNames(genre),
}.toList();

Future<void> _preloadBatch(
  BuildContext context,
  String type,
  Iterable<int> ids,
) {
  final tmdb = TMDBService();
  return Future.wait([
    for (final id in ids)
      tmdb.getDetails(type, id).then((details) {
        if (details == null || !context.mounted) return null;
        return precacheNetworkImage(context, posterUrlOf(details));
      }),
  ]);
}

Future<void> _preloadInBackground(
  BuildContext context,
  String type,
  List<int> ids,
) async {
  for (var i = 0; i < ids.length; i += firstScreenCards) {
    if (!context.mounted) return;
    await _preloadBatch(context, type, ids.skip(i).take(firstScreenCards));
  }
}

Future<void> preloadCards(
  BuildContext context,
  String type,
  Iterable<int> ids,
) async {
  final all = ids.toList();
  await _preloadBatch(context, type, all.take(firstScreenCards));
  if (!context.mounted) return;
  unawaited(
    _preloadInBackground(context, type, all.skip(firstScreenCards).toList()),
  );
}

Future<List<Map<String, dynamic>?>> loadDetailPage(
  BuildContext context,
  String type,
  int id, {
  bool cache = true,
}) async {
  final tmdb = TMDBService();
  final results = await Future.wait([
    tmdb.getDetails(type, id, cache: cache),
    tmdb.getImages(type, id, cache: cache),
  ]);
  final details = results[0];
  if (details == null || !context.mounted) return results;
  final logo = LogoWidget.pickLogo(results[1]);
  await Future.wait([
    precacheNetworkImage(context, backdropUrlOf(details), cache: cache),
    if (logo != null && !logo.$2)
      precacheNetworkImage(context, logo.$1, cache: cache),
  ]).timeout(skeletonPatience, onTimeout: () => const []);
  return results;
}
