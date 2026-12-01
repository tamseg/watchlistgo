import 'package:material_ui/material_ui.dart';
import '../models/movie_status.dart';
import '../screens/movie_detail_page.dart';
import '../theme/app_theme.dart';
import 'action_menu.dart';
import 'media_card.dart';
import 'tmdb_card_loader.dart';
import 'tmdb_preload.dart';

class MovieCard extends StatelessWidget {
  final int movieId;
  final bool watched;
  final VoidCallback onToggleWatched;
  final VoidCallback onRemove;

  const MovieCard({
    required this.movieId,
    required this.watched,
    required this.onToggleWatched,
    required this.onRemove,
    super.key,
  });

  Widget _buildTrailing(BuildContext context) {
    final menu = ActionMenu(
      items: [
        ActionMenuItem(
          icon: watched ? Icons.remove_done : Icons.check_circle_outline,
          label: watched ? 'Mark as unwatched' : 'Mark as watched',
          onTap: onToggleWatched,
        ),
        ActionMenuItem.remove(onRemove, separated: true),
      ],
    );
    if (!watched) return menu;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.check_circle,
          size: 18,
          color: context.colors.accent,
          semanticLabel: 'Watched',
        ),
        menu,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return TmdbCardLoader(
      type: 'movie',
      id: movieId,
      errorTitle: 'Error loading movie',
      errorTrailing: _buildTrailing(context),
      builder: (context, data) {
        final release = premiereLine(
          data['release_date'] as String?,
          DateTime.now(),
        );
        return MediaCard(
          title: data['title'] ?? 'Unknown Title',
          subtitleWidget: StatusLines(
            label: release.label,
            value: release.value,
          ),
          posterUrl: posterUrlOf(data),
          trailing: _buildTrailing(context),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => MovieDetailPage(movieId: movieId),
              ),
            );
          },
        );
      },
    );
  }
}
