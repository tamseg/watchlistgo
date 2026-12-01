import 'package:material_ui/material_ui.dart';
import '../services/tmdb_service.dart';
import 'media_card.dart';

class TmdbCardLoader extends StatefulWidget {
  final String type;
  final int id;
  final String errorTitle;
  final Widget errorTrailing;
  final Widget Function(BuildContext context, Map<String, dynamic> details)
  builder;

  const TmdbCardLoader({
    required this.type,
    required this.id,
    required this.errorTitle,
    required this.errorTrailing,
    required this.builder,
    super.key,
  });

  @override
  State<TmdbCardLoader> createState() => _TmdbCardLoaderState();
}

class _TmdbCardLoaderState extends State<TmdbCardLoader>
    with AutomaticKeepAliveClientMixin {
  final _tmdb = TMDBService();
  late final _details = _tmdb.getDetails(widget.type, widget.id);

  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return FutureBuilder<Map<String, dynamic>?>(
      future: _details,
      initialData: _tmdb.peekDetails(widget.type, widget.id),
      builder: (context, snapshot) {
        final details = snapshot.data;
        if (details != null) return widget.builder(context, details);
        if (snapshot.connectionState == ConnectionState.waiting) {
          return MediaCard.skeleton();
        }
        return MediaCard(
          title: widget.errorTitle,
          subtitle: 'Tap to retry',
          trailing: widget.errorTrailing,
        );
      },
    );
  }
}
