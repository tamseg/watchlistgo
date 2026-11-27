import 'package:material_ui/material_ui.dart';
import '../services/watchlist_repository.dart';

class RepositoryScope extends InheritedWidget {
  final WatchlistRepository repository;

  const RepositoryScope({
    required this.repository,
    required super.child,
    super.key,
  });

  static WatchlistRepository of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<RepositoryScope>()!.repository;

  @override
  bool updateShouldNotify(RepositoryScope old) => repository != old.repository;
}
