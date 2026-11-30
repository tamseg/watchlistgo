import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../theme/app_theme.dart';

const skeletonPatience = Duration(seconds: 8);
const firstScreenCards = 8;

SkeletonizerConfigData skeletonConfigOf(BuildContext context) {
  final colors = context.colors;
  return SkeletonizerConfigData(
    effectResolver: (_) => ShimmerEffect(
      baseColor: colors.skeletonBase,
      highlightColor: colors.skeletonHighlight,
    ),
  );
}

String placeholderText(int words) => List.filled(words, 'xxxxxxx').join(' ');

final placeholderDetails = <String, dynamic>{
  'name': placeholderText(2),
  'title': placeholderText(2),
  'overview': placeholderText(28),
  'vote_average': 0.0,
  'first_air_date': '2000-01-01',
  'release_date': '2000-01-01',
  'genres': [
    {'name': placeholderText(3)},
  ],
};

ImageProvider networkImage(String url, {bool cache = true}) =>
    cache ? CachedNetworkImageProvider(url) : NetworkImage(url);

Future<void> precacheNetworkImage(
  BuildContext context,
  String? url, {
  bool cache = true,
}) async {
  if (url == null) return;
  await precacheImage(
    networkImage(url, cache: cache),
    context,
    onError: (error, stackTrace) {},
  );
}
