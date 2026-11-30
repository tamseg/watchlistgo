import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../models/movie_status.dart';
import '../theme/app_theme.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../widgets/detail_backdrop.dart';
import '../widgets/tmdb_preload.dart';
import '../widgets/logo_widget.dart';
import '../widgets/skeleton.dart';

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
        leading: IconButton(
          onPressed: () => Navigator.maybePop(context),
          icon: SvgPicture.asset(
            'assets/arrow_left.svg',
            width: 24,
            height: 24,
          ),
        ),
      ),
      extendBodyBehindAppBar: true,
      body: Padding(
        padding: EdgeInsets.only(top: statusBarHeight),
        child: FutureBuilder<List<Map<String, dynamic>?>>(
          future: _movieData,
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Skeletonizer(child: _buildBody(placeholderDetails, null));
            }
            if (snapshot.hasError ||
                !snapshot.hasData ||
                snapshot.data![0] == null) {
              return const Center(child: Text('Error loading details'));
            }
            return _buildBody(snapshot.data![0]!, snapshot.data![1]);
          },
        ),
      ),
    );
  }

  Widget _buildBody(Map<String, dynamic> data, Map<String, dynamic>? images) {
    final title = data['title'] ?? 'Unknown';
    final overview = data['overview'] ?? 'No description available.';
    final backdropUrl = backdropUrlOf(data);

    final logoPick = LogoWidget.pickLogo(images);

    final rating = data['vote_average']?.toStringAsFixed(1) ?? 'N/A';
    final releaseDate = premiereLine(
      data['release_date'] as String?,
      DateTime.now(),
    ).value;
    final runtime = data['runtime']?.toString() ?? 'N/A';
    final genres = genresOf(data);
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
                const Text(
                  'Overview',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                if (genres.isNotEmpty) ...[
                  Wrap(
                    spacing: 8,
                    children: [
                      for (final genre in genres)
                        Chip(
                          label: Text(genre),
                          labelStyle: const TextStyle(fontSize: 12),
                          padding: EdgeInsets.zero,
                          materialTapTargetSize:
                              MaterialTapTargetSize.shrinkWrap,
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),
                ],
                Text(
                  overview,
                  style: const TextStyle(fontSize: 16, height: 1.5),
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
