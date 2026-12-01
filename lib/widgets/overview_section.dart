import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';

class GenreChips extends StatelessWidget {
  final List<String> genres;

  const GenreChips({required this.genres, super.key});

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Wrap(
      spacing: 6,
      runSpacing: 6,
      children: [
        for (final genre in genres)
          DecoratedBox(
            decoration: ShapeDecoration(
              color: colors.chipFill,
              shape: const StadiumBorder(),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
              child: Text(
                genre,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: colors.bodyText,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class OverviewSection extends StatelessWidget {
  final String overview;
  final List<String> genres;
  final bool heading;

  const OverviewSection({
    required this.overview,
    required this.genres,
    this.heading = true,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (heading) ...[
          const Text(
            'Overview',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
        ],
        if (genres.isNotEmpty) ...[
          GenreChips(genres: genres),
          const SizedBox(height: 12),
        ],
        Text(overview, style: const TextStyle(fontSize: 16, height: 1.5)),
      ],
    );
  }
}
