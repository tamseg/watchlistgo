import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../models/episode.dart';
import '../models/episode_labels.dart';
import '../models/episode_progress.dart';
import '../models/personal_status.dart';
import '../models/tracked_title.dart';
import '../services/public_documents.dart';
import '../services/watchlist_repository.dart';
import '../theme/app_theme.dart';
import 'action_menu.dart';
import 'custom_snackbar.dart';
import 'drop_action.dart';
import 'loaded_builder.dart';
import 'series_status_scope.dart';
import 'skeleton.dart';

const _rowPadding = EdgeInsets.symmetric(horizontal: 16);
const _minRowHeight = 56.0;

class EpisodeList extends StatelessWidget {
  final int seriesId;
  final WatchlistRepository repository;
  final Stream<Loaded<SeriesEpisodes>> Function() watch;
  final DateTime Function() now;
  final bool revealNext;

  const EpisodeList({
    required this.seriesId,
    required this.repository,
    required this.watch,
    this.now = DateTime.now,
    this.revealNext = false,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    return LoadedBuilder<SeriesEpisodes>(
      watch: watch,
      builder: (context, state) => switch (state) {
        (status: LoadStatus.loading, value: _) => const _ListSkeleton(),
        (status: LoadStatus.ready, value: final data?)
            when data.shows.isNotEmpty =>
          StreamBuilder<WatchedEpisodes>(
            stream: repository.watchedStream(seriesId),
            initialData: repository.watchedEpisodes(seriesId),
            builder: (context, snapshot) => _EpisodeSlivers(
              seriesId: seriesId,
              repository: repository,
              data: data,
              watched: snapshot.data ?? const {},
              now: now(),
              revealNext: revealNext,
            ),
          ),
        _ => const _Message(text: 'Episode list unavailable'),
      },
    );
  }
}

class _Message extends StatelessWidget {
  final String text;

  const _Message({required this.text});

  @override
  Widget build(BuildContext context) {
    return SliverToBoxAdapter(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
        child: Center(
          child: Text(
            text,
            style: const TextStyle(
              color: AppTheme.secondaryTextColor,
              fontSize: 16,
            ),
          ),
        ),
      ),
    );
  }
}

class _ListSkeleton extends StatelessWidget {
  const _ListSkeleton();

  @override
  Widget build(BuildContext context) {
    return SliverSkeletonizer(
      child: SliverToBoxAdapter(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    placeholderText(3),
                    style: const TextStyle(fontSize: 20),
                  ),
                  const SizedBox(height: 4),
                  Text(placeholderText(5)),
                ],
              ),
            ),
            for (var i = 0; i < 3; i++)
              _SeasonHeader(
                label: placeholderText(2),
                progress: (watched: 0, released: 10),
                expanded: false,
                onTap: () {},
              ),
          ],
        ),
      ),
    );
  }
}

typedef _SeasonKey = (int show, int season);

const _expandDuration = Duration(milliseconds: 350);

class _EpisodeSlivers extends StatefulWidget {
  final int seriesId;
  final WatchlistRepository repository;
  final SeriesEpisodes data;
  final WatchedEpisodes watched;
  final DateTime now;
  final bool revealNext;

  const _EpisodeSlivers({
    required this.seriesId,
    required this.repository,
    required this.data,
    required this.watched,
    required this.now,
    required this.revealNext,
  });

  @override
  State<_EpisodeSlivers> createState() => _EpisodeSliversState();
}

class _EpisodeSliversState extends State<_EpisodeSlivers> {
  final _expanded = <_SeasonKey>{};
  final _revealKey = GlobalKey();
  int? _revealId;
  bool _specialsExpanded = false;

  EpisodeProgress get _progress =>
      EpisodeProgress(widget.data.episodes, widget.watched, widget.now);

  @override
  void initState() {
    super.initState();
    final next = _progress.nextToWatch;
    if (next == null) return;
    _revealId = next.id;
    _expanded.add((next.show, next.season));
    if (!widget.revealNext) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _reveal());
  }

  void _reveal() {
    final context = _revealKey.currentContext;
    final row = context?.findRenderObject();
    if (context == null || row is! RenderBox) return;
    final top = row.localToGlobal(Offset.zero).dy;
    if (top < MediaQuery.sizeOf(context).height) return;
    Scrollable.ensureVisible(
      context,
      duration: const Duration(milliseconds: 300),
      alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd,
    );
  }

  void _toggleSeason(_SeasonKey key) => setState(() {
    if (!_expanded.remove(key)) _expanded.add(key);
  });

  Future<void> _toggle(Episode episode, bool watched) => widget.repository
      .setEpisodesWatched(widget.seriesId, [episode.id], watched: watched);

  Future<void> _bulk(
    List<int> ids, {
    required bool watched,
    bool timeKnown = true,
  }) async {
    final undo = await widget.repository.setEpisodesWatched(
      widget.seriesId,
      ids,
      watched: watched,
      timeKnown: timeKnown,
    );
    if (undo == null || !mounted) return;
    final changed = ids
        .where((id) => undo.before.containsKey(id) != watched)
        .length;
    if (changed == 0) return;
    showCustomSnackBar(
      context,
      'Marked ${episodeCount(changed)} ${watched ? 'watched' : 'unwatched'}',
      actionLabel: 'Undo',
      onAction: () => widget.repository.undoEpisodes(undo),
    );
  }

  Widget _row(
    EpisodeProgress progress,
    Episode episode, {
    bool upToHere = false,
    bool earlierSeasons = false,
  }) {
    return _EpisodeRow(
      key: episode.id == _revealId ? _revealKey : ValueKey(episode.id),
      episode: episode,
      watched: progress.isWatched(episode),
      released: episode.releasedBy(widget.now),
      earlierSeasons: earlierSeasons,
      onChanged: (watched) => _toggle(episode, watched),
      onUpToHere: upToHere
          ? () => _bulk(progress.upTo(episode), watched: true)
          : null,
    );
  }

  @override
  Widget build(BuildContext context) {
    final progress = _progress;
    if (progress.regular.isEmpty && progress.specials.isEmpty) {
      return const _Message(text: 'No episodes announced yet');
    }
    final status = SeriesStatusScope.of(context)[widget.seriesId];
    final items = <Widget>[
      _Summary(
        progress: progress,
        status: status,
        onMarkAll: (watched) =>
            _bulk(progress.allReleased, watched: watched, timeKnown: !watched),
        dropItem: status == PersonalStatus.completed
            ? null
            : dropMenuItem(
                context,
                widget.repository,
                widget.seriesId,
                separated: progress.total.released > 0,
              ),
      ),
    ];
    for (final (index, season) in progress.seasons.indexed) {
      final key = (season.show, season.season);
      items.add(
        _SeasonSection(
          key: ValueKey(key),
          label: seasonGroupLabel(season, widget.data.shows),
          progress: progress.progressOf(season.episodes),
          expanded: _expanded.contains(key),
          onTap: () => _toggleSeason(key),
          onMark: (watched) =>
              _bulk(progress.releasedIn(season), watched: watched),
          rows: () => [
            for (final episode in season.episodes)
              _row(
                progress,
                episode,
                upToHere: true,
                earlierSeasons: index > 0,
              ),
          ],
        ),
      );
    }
    if (progress.specials.isNotEmpty) {
      items.add(
        _SeasonSection(
          key: const ValueKey('specials'),
          label: 'Specials',
          expanded: _specialsExpanded,
          onTap: () => setState(() => _specialsExpanded = !_specialsExpanded),
          rows: () => [
            for (final special in progress.specials) _row(progress, special),
          ],
        ),
      );
    }
    return SliverList.list(children: items);
  }
}

class _Summary extends StatelessWidget {
  final EpisodeProgress progress;
  final PersonalStatus? status;
  final ValueChanged<bool> onMarkAll;
  final ActionMenuItem? dropItem;

  const _Summary({
    required this.progress,
    required this.status,
    required this.onMarkAll,
    this.dropItem,
  });

  @override
  Widget build(BuildContext context) {
    final total = progress.total;
    final next = progress.nextToWatch;
    final counts = total.released > 0
        ? '${total.watched} of ${total.released} released episodes watched'
        : null;
    final subtitle = [?status?.label, ?counts].join(' · ');
    final items = [
      if (total.released > 0) ...[
        ActionMenuItem(
          icon: Icons.done_all,
          label: 'Mark all released episodes watched',
          onTap: () => onMarkAll(true),
        ),
        ActionMenuItem(
          icon: Icons.remove_done,
          label: 'Mark all released episodes unwatched',
          onTap: () => onMarkAll(false),
        ),
      ],
      ?dropItem,
    ];
    final String headline;
    if (total.released == 0) {
      headline = 'Nothing released yet';
    } else if (next == null) {
      headline = 'All caught up';
    } else {
      headline = 'Next to watch · ${episodeCode(next)}';
    }
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 20, 4, 12),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  headline,
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    color: AppTheme.darkTextColor,
                  ),
                ),
                if (subtitle.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      color: AppTheme.secondaryTextColor,
                      fontSize: 15,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (items.isNotEmpty) ActionMenu(items: items),
        ],
      ),
    );
  }
}

class _SeasonSection extends StatefulWidget {
  final String label;
  final Progress? progress;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<bool>? onMark;
  final List<Widget> Function() rows;

  const _SeasonSection({
    required this.label,
    required this.expanded,
    required this.onTap,
    required this.rows,
    this.progress,
    this.onMark,
    super.key,
  });

  @override
  State<_SeasonSection> createState() => _SeasonSectionState();
}

class _SeasonSectionState extends State<_SeasonSection>
    with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: _expandDuration,
    value: widget.expanded ? 1 : 0,
  )..addStatusListener((_) => setState(() {}));

  late final _size = CurvedAnimation(
    parent: _controller,
    curve: Curves.fastOutSlowIn,
  );

  @override
  void didUpdateWidget(_SeasonSection old) {
    super.didUpdateWidget(old);
    if (widget.expanded == old.expanded) return;
    if (!widget.expanded) {
      _controller.reverse();
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && widget.expanded) _controller.forward();
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _SeasonHeader(
          label: widget.label,
          progress: widget.progress,
          expanded: widget.expanded,
          onTap: widget.onTap,
          onMark: widget.onMark,
        ),
        if (widget.expanded || !_controller.isDismissed)
          SizeTransition(
            sizeFactor: _size,
            alignment: Alignment.topCenter,
            child: Column(children: widget.rows()),
          ),
      ],
    );
  }
}

class _SeasonHeader extends StatelessWidget {
  final String label;
  final Progress? progress;
  final bool expanded;
  final VoidCallback onTap;
  final ValueChanged<bool>? onMark;

  const _SeasonHeader({
    required this.label,
    required this.expanded,
    required this.onTap,
    this.progress,
    this.onMark,
  });

  @override
  Widget build(BuildContext context) {
    final progress = this.progress;
    final onMark = this.onMark;
    final released = progress?.released ?? 0;
    final complete = released > 0 && progress!.watched == released;
    return Column(
      children: [
        const Divider(height: 1, indent: 16, endIndent: 16),
        InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: _minRowHeight),
            child: Padding(
              padding: const EdgeInsets.only(left: 8, right: 4),
              child: Row(
                children: [
                  AnimatedRotation(
                    turns: expanded ? 0.25 : 0,
                    duration: _expandDuration,
                    curve: Curves.fastOutSlowIn,
                    child: const Icon(
                      Icons.chevron_right,
                      color: AppTheme.secondaryTextColor,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      label,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                        color: AppTheme.darkTextColor,
                      ),
                    ),
                  ),
                  if (complete)
                    const Padding(
                      padding: EdgeInsets.only(right: 4),
                      child: Icon(
                        Icons.check,
                        size: 18,
                        color: AppTheme.secondaryTextColor,
                      ),
                    ),
                  if (progress != null)
                    Text(
                      released == 0
                          ? 'Upcoming'
                          : '${progress.watched}/$released',
                      style: const TextStyle(
                        color: AppTheme.secondaryTextColor,
                        fontSize: 15,
                      ),
                    ),
                  if (onMark != null && released > 0)
                    ActionMenu(
                      items: [
                        ActionMenuItem(
                          icon: Icons.done_all,
                          label: 'Mark season watched',
                          onTap: () => onMark(true),
                        ),
                        ActionMenuItem(
                          icon: Icons.remove_done,
                          label: 'Mark season unwatched',
                          onTap: () => onMark(false),
                        ),
                      ],
                    )
                  else
                    const SizedBox(width: 48),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _EpisodeRow extends StatelessWidget {
  final Episode episode;
  final bool watched;
  final bool released;
  final bool earlierSeasons;
  final ValueChanged<bool> onChanged;
  final VoidCallback? onUpToHere;

  const _EpisodeRow({
    required this.episode,
    required this.watched,
    required this.released,
    required this.onChanged,
    this.earlierSeasons = false,
    this.onUpToHere,
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final onUpToHere = this.onUpToHere;
    final date = episodeDate(episode);
    return Semantics(
      label:
          '${episodeCode(episode)}, ${episode.name ?? 'TBA'}, '
          '${released ? 'aired' : 'airs'} $date',
      child: InkWell(
        onTap: released ? () => onChanged(!watched) : null,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: _minRowHeight),
          child: Padding(
            padding: _rowPadding.copyWith(right: 4),
            child: Row(
              children: [
                Checkbox(
                  value: watched,
                  activeColor: AppTheme.navActiveColor,
                  onChanged: released ? (value) => onChanged(value!) : null,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          episodeTitle(episode),
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w600,
                            color: released
                                ? AppTheme.darkTextColor
                                : AppTheme.secondaryTextColor,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          date,
                          style: const TextStyle(
                            color: AppTheme.secondaryTextColor,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                if (onUpToHere != null && released)
                  ActionMenu(
                    items: [
                      ActionMenuItem(
                        icon: Icons.event_available,
                        label: 'Mark watched up to ${episodeCode(episode)}',
                        subtitle: earlierSeasons
                            ? 'Includes earlier seasons'
                            : null,
                        onTap: onUpToHere,
                      ),
                    ],
                  )
                else
                  const SizedBox(width: 48),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
