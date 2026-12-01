import 'package:material_ui/material_ui.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:skeletonizer/skeletonizer.dart';
import '../theme/app_theme.dart';
import 'card_highlight.dart';
import 'scrolling_text.dart';
import 'skeleton.dart';

class StatusLines extends StatelessWidget {
  final String label;
  final String value;

  const StatusLines({required this.label, required this.value, super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: theme.labelMedium, overflow: TextOverflow.ellipsis),
        Text(value, style: theme.bodyMedium, overflow: TextOverflow.ellipsis),
      ],
    );
  }
}

class MediaCard extends StatefulWidget {
  final String title;
  final String? subtitle;
  final String? posterUrl;
  final Widget? subtitleWidget;
  final Widget? trailing;
  final VoidCallback? onTap;

  const MediaCard({
    required this.title,
    this.subtitle,
    this.posterUrl,
    this.subtitleWidget,
    this.trailing,
    this.onTap,
    super.key,
  });

  static Widget skeleton() => Skeletonizer(
    child: MediaCard(
      title: placeholderText(2),
      subtitleWidget: StatusLines(
        label: placeholderText(2),
        value: placeholderText(3),
      ),
    ),
  );

  @override
  State<MediaCard> createState() => _MediaCardState();
}

class _MediaCardState extends State<MediaCard> {
  final _lit = ValueNotifier(false);

  @override
  void dispose() {
    _lit.dispose();
    super.dispose();
  }

  Widget _poster(AppColors colors) {
    final url = widget.posterUrl;
    final missing = DecoratedBox(
      decoration: BoxDecoration(gradient: colors.headerGradient),
    );
    if (url == null) return missing;
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      fadeInDuration: Duration.zero,
      fadeOutDuration: Duration.zero,
      placeholder: (context, url) => ColoredBox(color: colors.placeholder),
      errorWidget: (context, url, error) => missing,
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final title = widget.title;
    final subtitle = widget.subtitle;
    final subtitleWidget = widget.subtitleWidget;
    final trailing = widget.trailing;
    final card = Card(
      elevation: 0,
      color: Colors.transparent,
      margin: EdgeInsets.zero,
      child: InkWell(
        onTap: widget.onTap,
        borderRadius: BorderRadius.circular(AppTheme.cardRadius),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
          child: Row(
            children: [
              SizedBox(
                width: 52,
                height: 78,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8.0),
                  child: Skeleton.replace(
                    replacement: ColoredBox(color: colors.placeholder),
                    child: _poster(colors),
                  ),
                ),
              ),
              const SizedBox(width: 16.0),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ScrollingText(
                      text: title,
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                    const SizedBox(height: 4.0),
                    if (subtitleWidget != null)
                      subtitleWidget
                    else if (subtitle != null)
                      ScrollingText(
                        text: subtitle,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                  ],
                ),
              ),
              if (trailing != null) ...[const SizedBox(width: 8.0), trailing],
            ],
          ),
        ),
      ),
    );
    return CardHighlight(
      lit: _lit,
      child: ValueListenableBuilder<bool>(
        valueListenable: _lit,
        builder: (context, lit, child) => AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          constraints: const BoxConstraints(
            minHeight: AppTheme.cardHeight,
            maxHeight: AppTheme.cardHeight,
          ),
          decoration: colors.cardDecoration(lit: lit),
          margin: const EdgeInsets.symmetric(horizontal: 12.0, vertical: 6.0),
          child: child,
        ),
        child: card,
      ),
    );
  }
}
