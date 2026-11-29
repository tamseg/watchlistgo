import 'package:material_ui/material_ui.dart';
import '../models/personal_status.dart';
import '../services/series_status_tracker.dart';

class SeriesStatusScope extends InheritedNotifier<SeriesStatusTracker> {
  const SeriesStatusScope({
    required SeriesStatusTracker tracker,
    required super.child,
    super.key,
  }) : super(notifier: tracker);

  static Map<int, PersonalStatus> of(BuildContext context) =>
      context
          .dependOnInheritedWidgetOfExactType<SeriesStatusScope>()
          ?.notifier
          ?.statuses ??
      const {};

  static SeriesStatusTracker? trackerOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<SeriesStatusScope>()?.notifier;
}
