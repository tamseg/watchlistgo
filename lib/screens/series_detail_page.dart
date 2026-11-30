import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../theme/app_theme.dart';
import '../models/series_info.dart';
import '../models/series_status.dart';
import '../services/public_documents.dart';
import '../widgets/episode_list.dart';
import '../widgets/loaded_builder.dart';
import '../widgets/logo_widget.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../widgets/tmdb_preload.dart';
import '../widgets/repository_scope.dart';
import '../widgets/skeleton.dart';
import '../widgets/view_selector.dart';

enum _SeriesView { episodes, overview }

class SeriesDetailPage extends StatefulWidget {
  final int seriesId;
  const SeriesDetailPage({required this.seriesId, super.key});

  @override
  State<SeriesDetailPage> createState() => _SeriesDetailPageState();
}

class _SeriesDetailPageState extends State<SeriesDetailPage> {
  Future<List<Map<String, dynamic>?>>? _seriesData;
  final _scroll = ScrollController();
  final _collapse = ValueNotifier(0.0);
  final _tabsStuck = ValueNotifier(false);
  final _barScrolledUnder = ValueNotifier(false);
  double _episodesOffset = 0;
  double _contentStart = 0;
  double _contentEnd = 0;
  bool? _following;
  _SeriesView _view = _SeriesView.overview;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(() {
      final range = AppTheme.backdropHeight - kToolbarHeight;
      _collapse.value = (_scroll.offset / range).clamp(0.0, 1.0);
      _tabsStuck.value = _following == true && _scroll.offset >= _tabsPinOffset;
      _barScrolledUnder.value = _scroll.offset > range && !_tabsStuck.value;
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _seriesData ??= loadDetailPage(context, 'tv', widget.seriesId);
    if (_following != null) return;
    final repository = RepositoryScope.of(context);
    final following = repository.currentSeriesIds.contains(widget.seriesId);
    _following = following;
    if (following) _view = _SeriesView.episodes;
  }

  @override
  void dispose() {
    _scroll.dispose();
    _collapse.dispose();
    _tabsStuck.dispose();
    _barScrolledUnder.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FutureBuilder<List<Map<String, dynamic>?>>(
        future: _seriesData,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Skeletonizer(child: _buildPage(placeholderDetails, null));
          }
          if (snapshot.hasError ||
              !snapshot.hasData ||
              snapshot.data![0] == null) {
            return const Center(child: Text('Error loading details'));
          }
          return _buildPage(snapshot.data![0]!, snapshot.data![1]);
        },
      ),
    );
  }

  Widget _buildPage(Map<String, dynamic> data, Map<String, dynamic>? images) {
    final title = data['name'] as String? ?? 'Unknown';
    final backdropUrl = backdropUrlOf(data);
    final pageColor = Theme.of(context).scaffoldBackgroundColor;
    final colors = context.colors;
    final statusBarHeight = MediaQuery.viewPaddingOf(context).top;

    return CustomScrollView(
      controller: _scroll,
      physics: const AlwaysScrollableScrollPhysics(),
      slivers: [
        ListenableBuilder(
          listenable: Listenable.merge([_tabsStuck, _barScrolledUnder]),
          builder: (context, _) => SliverAppBar(
            pinned: true,
            expandedHeight: AppTheme.backdropHeight,
            backgroundColor: pageColor,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            scrolledUnderElevation: _tabsStuck.value
                ? 0
                : AppTheme.scrolledUnderElevation,
            shadowColor: colors.scrolledUnderShadow,
            shape: colors.headerEdge(scrolledUnder: _barScrolledUnder.value),
            leading: IconButton(
              onPressed: () => Navigator.maybePop(context),
              icon: SvgPicture.asset(
                'assets/arrow_left.svg',
                width: 24,
                height: 24,
              ),
            ),
            title: _CollapseFade(
              progress: _collapse,
              interval: const Interval(0.5, 0.9),
              fadeIn: true,
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                  color: colors.text,
                ),
              ),
            ),
            flexibleSpace: Stack(
              fit: StackFit.expand,
              children: [
                _CollapseFade(
                  progress: _collapse,
                  interval: const Interval(0.2, 0.8),
                  child: FlexibleSpaceBar(
                    collapseMode: CollapseMode.pin,
                    background: Padding(
                      padding: EdgeInsets.only(top: statusBarHeight),
                      child: _buildBackdropHeader(
                        backdropUrl,
                        LogoWidget.pickLogo(images),
                        title,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: statusBarHeight,
                  child: ColoredBox(color: pageColor),
                ),
              ],
            ),
          ),
        ),
        SliverToBoxAdapter(child: _buildSummary(data)),
        if (_following == true)
          SliverPersistentHeader(
            pinned: true,
            delegate: _ViewSelectorHeader(
              color: pageColor,
              colors: colors,
              selector: ViewSelector(
                labels: const ['Episodes', 'Overview'],
                selected: _view.index,
                size: ViewSelectorSize.large,
                onSelected: (i) => _select(_SeriesView.values[i]),
              ),
            ),
          ),
        SliverLayoutBuilder(
          builder: (context, constraints) {
            _contentStart = constraints.precedingScrollExtent;
            return const SliverToBoxAdapter(child: SizedBox.shrink());
          },
        ),
        if (_following == true)
          SliverVisibility(
            visible: _view == _SeriesView.episodes,
            maintainState: true,
            sliver: EpisodeList(
              seriesId: widget.seriesId,
              repository: RepositoryScope.of(context),
              watch: () => PublicDocuments().seriesEpisodes(widget.seriesId),
              revealNext: true,
            ),
          ),
        if (_view == _SeriesView.overview)
          SliverToBoxAdapter(
            child: _buildOverview(data, heading: _following != true),
          ),
        SliverLayoutBuilder(
          builder: (context, constraints) {
            _contentEnd = constraints.precedingScrollExtent;
            return SliverToBoxAdapter(
              child: SizedBox(height: _bottomSpace(constraints)),
            );
          },
        ),
      ],
    );
  }

  double get _selectorHeight =>
      _following == true ? ViewSelectorSize.large.height : 0;

  double get _bottomPadding => MediaQuery.paddingOf(context).bottom + 24;

  double _bottomSpace(SliverConstraints constraints) =>
      math.max(_bottomPadding, constraints.remainingPaintExtent);

  void _scrollTo(double target) => _scroll.animateTo(
    target,
    duration: const Duration(milliseconds: 300),
    curve: Curves.easeInOut,
  );

  void _settle() {
    if (!_scroll.hasClients) return;
    final position = _scroll.position;
    final natural = _contentEnd + _bottomPadding - position.viewportDimension;
    final target = math.max(0.0, natural);
    if (position.pixels > target) _scrollTo(target);
  }

  void _restoreEpisodes() {
    if (!_scroll.hasClients) return;
    final target = math.min(_episodesOffset, _scroll.position.maxScrollExtent);
    if (target != _scroll.offset) _scrollTo(target);
  }

  double get _tabsPinOffset {
    final topBar = MediaQuery.viewPaddingOf(context).top + kToolbarHeight;
    return _contentStart - _selectorHeight - topBar;
  }

  void _select(_SeriesView view) {
    if (view == _view) return;
    if (_scroll.hasClients && _view == _SeriesView.episodes) {
      _episodesOffset = _scroll.offset;
    }
    final pinned = _tabsPinOffset;
    if (_scroll.hasClients && _scroll.offset > pinned) _scroll.jumpTo(pinned);
    setState(() => _view = view);
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => view == _SeriesView.episodes ? _restoreEpisodes() : _settle(),
    );
  }

  Widget _buildSummary(Map<String, dynamic> data) {
    final rating = data['vote_average']?.toStringAsFixed(1) ?? 'N/A';
    final firstAirDate = data['first_air_date'] ?? 'N/A';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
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
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 16),
                Text('First Aired: $firstAirDate'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          LoadedBuilder(
            watch: () => PublicDocuments().seriesInfo(widget.seriesId),
            builder: (context, info) => _buildStatus(data, info),
          ),
        ],
      ),
    );
  }

  Widget _buildOverview(Map<String, dynamic> data, {required bool heading}) {
    final overview = data['overview'] ?? 'No description available.';
    final genres =
        (data['genres'] as List?)?.map((g) => g['name']).join(', ') ?? 'N/A';
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Genres: $genres',
            style: TextStyle(color: context.colors.secondaryText),
          ),
          if (heading) ...[
            const Divider(height: 32),
            const Text(
              'Overview',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ],
          const SizedBox(height: 12),
          Text(overview, style: const TextStyle(fontSize: 16, height: 1.5)),
        ],
      ),
    );
  }

  Widget _buildBackdropHeader(
    String? backdropUrl,
    (String url, bool isSvg)? logoPick,
    String title,
  ) {
    final maxLogoWidth =
        MediaQuery.of(context).size.width * AppTheme.detailLogoMaxWidthFactor;

    return SizedBox(
      height: AppTheme.backdropHeight,
      width: double.infinity,
      child: Stack(
        children: [
          if (backdropUrl != null)
            Container(
              height: AppTheme.backdropHeight,
              width: double.infinity,
              decoration: BoxDecoration(
                image: DecorationImage(
                  image: CachedNetworkImageProvider(backdropUrl),
                  fit: BoxFit.cover,
                ),
              ),
            )
          else
            Skeleton.leaf(
              child: Container(
                height: AppTheme.backdropHeight,
                color: context.colors.placeholder,
                child: const Center(child: Icon(Icons.image, size: 50)),
              ),
            ),
          Positioned(
            left: 16,
            bottom: 16,
            child: SizedBox(
              width: maxLogoWidth,
              height: AppTheme.detailLogoHeight,
              child: logoPick != null
                  ? LogoWidget(
                      logoUrl: logoPick.$1,
                      isSvg: logoPick.$2,
                      backdropUrl: backdropUrl,
                      fallbackTitle: title,
                      maxWidth: maxLogoWidth,
                      maxHeight: AppTheme.detailLogoHeight,
                    )
                  : Align(
                      alignment: Alignment.bottomLeft,
                      child: _buildTitleText(title),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTitleText(String title) {
    return Text(
      title,
      style: TextStyle(
        fontSize: 28,
        fontWeight: FontWeight.bold,
        color: context.colors.text,
      ),
    );
  }

  Widget _buildStatus(Map<String, dynamic> data, Loaded<SeriesInfo> state) {
    if (state.status == LoadStatus.loading) {
      return Skeletonizer(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(placeholderText(6)),
            const SizedBox(height: 8),
            _buildBadge(placeholderText(4)),
          ],
        ),
      );
    }
    final info = state.value;
    final String summary;
    final List<String> badges;
    if (info != null) {
      final name = data['name'] as String? ?? '';
      final line = seriesStatusLine(info, name, detailed: true);
      final film = filmLine(info, name);
      summary =
          'Status: ${seriesStateName(info.state)} | '
          'Seasons: ${info.releasedSeasons} '
          '(${info.releasedEpisodes} episodes)';
      badges = [
        for (final l in {line, ?film}) '${l.label} · ${l.value}',
      ];
    } else {
      summary =
          'Status: ${data['status'] ?? 'N/A'} | '
          'Seasons: ${data['number_of_seasons'] ?? 'N/A'} '
          '(${data['number_of_episodes'] ?? 'N/A'} episodes)';
      final badge = _tmdbEpisodeText(data);
      badges = [?badge];
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(summary, style: TextStyle(color: context.colors.secondaryText)),
        for (final text in badges) ...[
          const SizedBox(height: 8),
          _buildBadge(text),
        ],
      ],
    );
  }

  String? _tmdbEpisodeText(Map<String, dynamic> data) {
    final next = data['next_episode_to_air'];
    final last = data['last_episode_to_air'];
    final episode = next ?? last;
    if (episode == null) return null;
    final code = 'S${episode['season_number']}E${episode['episode_number']}';
    return '${next != null ? 'Next' : 'Last'}: $code - ${episode['air_date']}';
  }

  Widget _buildBadge(String text) {
    final info = context.colors.info;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: info.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: info.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.event, color: info, size: 18),
          const SizedBox(width: 8),
          Flexible(
            child: Text(
              text,
              style: TextStyle(color: info, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }
}

class _CollapseFade extends StatelessWidget {
  final ValueListenable<double> progress;
  final Interval interval;
  final bool fadeIn;
  final Widget child;

  const _CollapseFade({
    required this.progress,
    required this.interval,
    required this.child,
    this.fadeIn = false,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<double>(
      valueListenable: progress,
      builder: (context, value, child) {
        final t = interval.transform(value);
        return Opacity(opacity: fadeIn ? t : 1 - t, child: child);
      },
      child: child,
    );
  }
}

class _ViewSelectorHeader extends SliverPersistentHeaderDelegate {
  final Color color;
  final AppColors colors;
  final ViewSelector selector;

  const _ViewSelectorHeader({
    required this.color,
    required this.colors,
    required this.selector,
  });

  @override
  double get minExtent => selector.size.height;

  @override
  double get maxExtent => selector.size.height;

  @override
  Widget build(BuildContext context, double shrink, bool overlaps) {
    final scrolledUnder = overlaps || shrink > 0;
    return Material(
      color: color,
      elevation: scrolledUnder ? AppTheme.scrolledUnderElevation : 0,
      shadowColor: colors.scrolledUnderShadow,
      shape: colors.headerEdge(scrolledUnder: scrolledUnder),
      child: Padding(padding: const EdgeInsets.only(left: 16), child: selector),
    );
  }

  @override
  bool shouldRebuild(_ViewSelectorHeader old) =>
      old.color != color ||
      old.colors != colors ||
      old.selector.selected != selector.selected ||
      old.selector.labels != selector.labels;
}
