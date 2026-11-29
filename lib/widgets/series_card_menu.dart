import 'package:material_ui/material_ui.dart';
import '../models/episode.dart';
import '../models/episode_labels.dart';
import '../models/episode_progress.dart';
import '../models/tracked_title.dart';
import '../services/public_documents.dart';
import '../services/watchlist_repository.dart';
import 'action_menu.dart';
import 'custom_snackbar.dart';
import 'loaded_builder.dart';

class SeriesCardMenu extends StatelessWidget {
  final int seriesId;
  final WatchlistRepository repository;
  final VoidCallback onRemove;
  final Stream<Loaded<SeriesEpisodes>> Function() watch;
  final DateTime Function() now;

  const SeriesCardMenu({
    required this.seriesId,
    required this.repository,
    required this.onRemove,
    required this.watch,
    this.now = DateTime.now,
    super.key,
  });

  Future<void> _markWatched(BuildContext context, Episode episode) async {
    final undo = await repository.setEpisodesWatched(seriesId, [
      episode.id,
    ], watched: true);
    if (undo == null || !context.mounted) return;
    showCustomSnackBar(
      context,
      '${episodeCode(episode)} marked watched',
      actionLabel: 'Undo',
      onAction: () => repository.undoEpisodes(undo),
    );
  }

  @override
  Widget build(BuildContext context) {
    return LoadedBuilder<SeriesEpisodes>(
      watch: watch,
      builder: (context, state) => StreamBuilder<WatchedEpisodes>(
        stream: repository.watchedStream(seriesId),
        initialData: repository.watchedEpisodes(seriesId),
        builder: (context, snapshot) {
          final episodes = state.value?.episodes ?? const <Episode>[];
          final watched = snapshot.data ?? const {};
          final next = EpisodeProgress(episodes, watched, now()).nextToWatch;
          return ActionMenu(
            items: [
              if (next != null)
                ActionMenuItem(
                  icon: Icons.check_circle_outline,
                  label: 'Mark ${episodeCode(next)} watched',
                  onTap: () => _markWatched(context, next),
                ),
              ActionMenuItem.remove(onRemove, separated: next != null),
            ],
          );
        },
      ),
    );
  }
}
