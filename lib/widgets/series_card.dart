import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../models/series_status.dart';
import '../models/series_info.dart';
import '../services/public_documents.dart';
import 'loaded_builder.dart';
import '../screens/series_detail_page.dart';
import 'media_card.dart';
import 'series_status_scope.dart';
import 'tmdb_card_loader.dart';
import 'tmdb_preload.dart';
import 'skeleton.dart';
import 'action_menu.dart';
import 'repository_scope.dart';
import 'series_card_menu.dart';

class SeriesCard extends StatelessWidget {
  final int seriesId;
  final VoidCallback onRemove;

  const SeriesCard({required this.seriesId, required this.onRemove, super.key});

  @override
  Widget build(BuildContext context) {
    return LoadedBuilder(
      watch: () => PublicDocuments().seriesInfo(seriesId),
      initial: SeriesStatusScope.trackerOf(context)?.infoOf(seriesId),
      builder: (context, infoState) => TmdbCardLoader(
        type: 'tv',
        id: seriesId,
        errorTitle: 'Error loading series',
        errorTrailing: ActionMenu(items: [ActionMenuItem.remove(onRemove)]),
        builder: (context, data) => _buildCard(context, data, infoState),
      ),
    );
  }

  Widget _buildSubtitle(
    BuildContext context,
    Map<String, dynamic> data,
    String title,
    Loaded<SeriesInfo> infoState,
  ) {
    final info = infoState.value;
    if (info != null) {
      final line = seriesStatusLine(info, title);
      return StatusLines(label: line.label, value: line.value);
    }
    if (infoState.status == LoadStatus.loading) {
      return Skeletonizer(
        child: StatusLines(
          label: placeholderText(2),
          value: placeholderText(3),
        ),
      );
    }
    final next = data['next_episode_to_air'];
    final episode = next ?? data['last_episode_to_air'];
    if (episode == null) {
      return Text(
        'No upcoming episodes',
        style: Theme.of(context).textTheme.bodyMedium,
      );
    }
    final s = episode['season_number'];
    final e = episode['episode_number'];
    return StatusLines(
      label: next != null ? 'Next Episode:' : 'Last Episode:',
      value: 'S${s}E$e · ${episode['air_date']}',
    );
  }

  Widget _buildCard(
    BuildContext context,
    Map<String, dynamic> data,
    Loaded<SeriesInfo> infoState,
  ) {
    final title = data['name'] ?? 'Unknown Title';
    return MediaCard(
      title: title,
      subtitleWidget: _buildSubtitle(context, data, title, infoState),
      posterUrl: posterUrlOf(data),
      trailing: SeriesCardMenu(
        seriesId: seriesId,
        repository: RepositoryScope.of(context),
        onRemove: onRemove,
        watch: () => PublicDocuments().seriesEpisodes(seriesId),
      ),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => SeriesDetailPage(seriesId: seriesId),
          ),
        );
      },
    );
  }
}
