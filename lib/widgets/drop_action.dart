import 'package:material_ui/material_ui.dart';
import '../services/watchlist_repository.dart';
import 'action_menu.dart';
import 'custom_snackbar.dart';

ActionMenuItem dropMenuItem(
  BuildContext context,
  WatchlistRepository repository,
  int seriesId, {
  bool separated = false,
}) {
  final dropped = repository.isDropped(seriesId);
  return ActionMenuItem(
    icon: dropped ? Icons.play_circle_outline : Icons.block,
    label: dropped ? 'Resume watching' : 'Drop series',
    separated: separated,
    onTap: () => _setDropped(context, repository, seriesId, !dropped),
  );
}

Future<void> _setDropped(
  BuildContext context,
  WatchlistRepository repository,
  int seriesId,
  bool dropped,
) async {
  final messenger = ScaffoldMessenger.of(context);
  final title = repository.seriesTitle(seriesId);
  final name = title == null ? 'series' : '"$title"';
  await repository.setDropped(seriesId, dropped: dropped);
  showSnackBarOn(
    messenger,
    '${dropped ? 'Dropped' : 'Resumed'} $name',
    actionLabel: 'Undo',
    onAction: () => repository.setDropped(seriesId, dropped: !dropped),
  );
}
