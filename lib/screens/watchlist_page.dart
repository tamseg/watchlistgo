import 'package:material_ui/material_ui.dart';
import '../theme/app_theme.dart';
import '../widgets/media_card.dart';
import '../widgets/skeleton.dart';
import '../widgets/view_selector.dart';

const double _expandedHeaderHeight = 92.0;
const double _collapsedBarHeight = 44.0;
const double _expandedTitleSize = 34.0;
const double _collapsedTitleSize = 18.0;
const double _titleBottomPadding = 11.0;
const double _contentInset = 26.0;

class WatchlistView<T> {
  final String label;
  final bool Function(T item) includes;
  final String emptyMessage;

  const WatchlistView({
    required this.label,
    required this.includes,
    required this.emptyMessage,
  });
}

class WatchlistPage<T> extends StatefulWidget {
  final String title;
  final List<T> items;
  final IconData emptyIcon;
  final String emptyLabel;
  final Widget Function(T item) itemBuilder;
  final List<WatchlistView<T>> views;
  final Future<void> Function(int view)? prepare;

  const WatchlistPage({
    required this.title,
    required this.items,
    required this.emptyIcon,
    required this.emptyLabel,
    required this.itemBuilder,
    this.views = const [],
    this.prepare,
    super.key,
  });

  @override
  State<WatchlistPage<T>> createState() => _WatchlistPageState<T>();
}

class _WatchlistPageState<T> extends State<WatchlistPage<T>> {
  int _selectedView = 0;
  bool _scrolledUnder = false;
  final _started = <int>{};
  final _ready = <int>{};

  bool get _preparing =>
      widget.prepare != null &&
      widget.items.isNotEmpty &&
      !_ready.contains(_selectedView);

  void _startPreparing(int view) {
    if (!_started.add(view)) return;
    widget.prepare!(view)
        .timeout(skeletonPatience, onTimeout: () {})
        .catchError((_) {})
        .then((_) {
          if (mounted) setState(() => _ready.add(view));
        });
  }

  void _select(int view) => setState(() {
    _selectedView = view;
    if (!widget.items.any(widget.views[view].includes)) _ready.add(view);
  });

  WatchlistView<T>? get _view =>
      widget.views.isEmpty ? null : widget.views[_selectedView];

  Widget _buildEmptyState(List<String> lines) {
    final color = context.colors.mutedIcon;
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(widget.emptyIcon, size: 64, color: color.withValues(alpha: 0.5)),
          for (final line in lines) ...[
            const SizedBox(height: 8),
            Text(line, style: TextStyle(color: color, fontSize: 16)),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pageColor = Theme.of(context).scaffoldBackgroundColor;
    final view = _view;
    final visible = view == null
        ? widget.items
        : widget.items.where(view.includes).toList();
    final selectorHeight = view == null ? 0.0 : ViewSelectorSize.small.height;

    final listPadding = EdgeInsets.fromLTRB(
      14.0,
      8.0,
      14.0,
      MediaQuery.paddingOf(context).bottom + 16.0,
    );

    final Widget content;
    if (_preparing) {
      final selected = _selectedView;
      if (!_started.contains(selected)) {
        WidgetsBinding.instance.addPostFrameCallback(
          (_) => _startPreparing(selected),
        );
      }
      content = SliverPadding(
        padding: listPadding,
        sliver: SliverList.list(
          children: [
            for (var i = 0; i < firstScreenCards; i++) MediaCard.skeleton(),
          ],
        ),
      );
    } else if (widget.items.isEmpty) {
      content = SliverFillRemaining(
        hasScrollBody: false,
        child: _buildEmptyState([
          'Your ${widget.emptyLabel} watchlist is empty.',
          'Go to Search to find your favorites!',
        ]),
      );
    } else if (visible.isEmpty) {
      content = SliverFillRemaining(
        hasScrollBody: false,
        child: _buildEmptyState([view!.emptyMessage]),
      );
    } else {
      content = SliverPadding(
        padding: listPadding,
        sliver: SliverList.list(
          children: visible.map(widget.itemBuilder).toList(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        toolbarHeight: 0,
        backgroundColor: pageColor,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
      ),
      body: NotificationListener<ScrollUpdateNotification>(
        onNotification: (notification) {
          final under =
              notification.metrics.pixels >
              _expandedHeaderHeight - _collapsedBarHeight;
          if (notification.depth == 0 && under != _scrolledUnder) {
            setState(() => _scrolledUnder = under);
          }
          return false;
        },
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              primary: false,
              pinned: true,
              expandedHeight: _expandedHeaderHeight + selectorHeight,
              toolbarHeight: _collapsedBarHeight,
              automaticallyImplyLeading: false,
              backgroundColor: pageColor,
              surfaceTintColor: Colors.transparent,
              elevation: 0,
              scrolledUnderElevation: AppTheme.scrolledUnderElevation,
              shadowColor: context.colors.scrolledUnderShadow,
              shape: context.colors.headerEdge(scrolledUnder: _scrolledUnder),
              flexibleSpace: FlexibleSpaceBar(
                centerTitle: false,
                titlePadding: EdgeInsetsDirectional.only(
                  start: _contentInset,
                  bottom: _titleBottomPadding + selectorHeight,
                ),
                expandedTitleScale: _expandedTitleSize / _collapsedTitleSize,
                title: Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: _collapsedTitleSize,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              bottom: view == null
                  ? null
                  : PreferredSize(
                      preferredSize: Size.fromHeight(
                        ViewSelectorSize.small.height,
                      ),
                      child: ViewSelector(
                        labels: [for (final v in widget.views) v.label],
                        counts: [
                          for (final v in widget.views)
                            widget.items.where(v.includes).length,
                        ],
                        selected: _selectedView,
                        onSelected: _select,
                        inset: _contentInset,
                      ),
                    ),
            ),
            content,
          ],
        ),
      ),
    );
  }
}
