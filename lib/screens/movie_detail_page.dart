import 'package:material_ui/material_ui.dart';
import '../models/movie_status.dart';
import '../theme/app_theme.dart';
import '../widgets/back_arrow_button.dart';
import '../widgets/detail_backdrop.dart';
import '../widgets/detail_page_future.dart';
import '../widgets/tmdb_preload.dart';
import '../widgets/logo_widget.dart';
import '../widgets/overview_section.dart';

class MovieDetailPage extends StatefulWidget {
  final int movieId;
  final bool cache;

  const MovieDetailPage({required this.movieId, this.cache = true, super.key});

  @override
  State<MovieDetailPage> createState() => _MovieDetailPageState();
}

class _MovieDetailPageState extends State<MovieDetailPage> {
  Future<List<Map<String, dynamic>?>>? _movieData;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _movieData ??= loadDetailPage(
      context,
      'movie',
      widget.movieId,
      cache: widget.cache,
    );
  }

  @override
  Widget build(BuildContext context) {
    final statusBarHeight = MediaQuery.viewPaddingOf(context).top;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: const BackArrowButton(),
      ),
      extendBodyBehindAppBar: true,
      body: Padding(
        padding: EdgeInsets.only(top: statusBarHeight),
        child: DetailPageFuture(future: _movieData, builder: _buildBody),
      ),
    );
  }

  Widget _buildBody(Map<String, dynamic> data, Map<String, dynamic>? images) {
    final title = titleOf(data) ?? unknownTitle;
    final backdropUrl = backdropUrlOf(data);

    final logoPick = LogoWidget.pickLogo(images);

    final rating = ratingOf(data);
    final releaseDate = premiereLine(
      data['release_date'] as String?,
      DateTime.now(),
    ).value;
    final runtime = data['runtime']?.toString() ?? 'N/A';
    final metaIcon = context.colors.mutedIcon;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          DetailBackdrop(
            backdropUrl: backdropUrl,
            logo: logoPick,
            title: title,
            cache: widget.cache,
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 8),
                DefaultTextStyle.merge(
                  style: TextStyle(color: context.colors.text),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.star,
                        color: AppTheme.ratingStarColor,
                        size: 20,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        rating,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 16),
                      Icon(Icons.calendar_today, color: metaIcon, size: 18),
                      const SizedBox(width: 4),
                      Text(releaseDate),
                      const SizedBox(width: 16),
                      Icon(Icons.timer, color: metaIcon, size: 18),
                      const SizedBox(width: 4),
                      Text('$runtime min'),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                OverviewSection(
                  overview: data['overview'] ?? 'No description available.',
                  genres: genresOf(data),
                ),
                const SizedBox(height: 32),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
