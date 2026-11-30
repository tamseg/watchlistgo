import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'theme/app_theme.dart';
import 'theme/theme_controller.dart';
import 'screens/home_page.dart';
import 'services/series_status_tracker.dart';
import 'services/watchlist_repository.dart';
import 'widgets/repository_scope.dart';
import 'widgets/series_status_scope.dart';
import 'widgets/skeleton.dart';

final GlobalKey<NavigatorState> navigatorKey = GlobalKey<NavigatorState>();

class WatchlistGo extends StatelessWidget {
  final WatchlistRepository repository;
  final SeriesStatusTracker statusTracker;
  final ThemeController themeController;

  const WatchlistGo({
    super.key,
    required this.repository,
    required this.statusTracker,
    required this.themeController,
  });

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeController,
      builder: (context, child) {
        return RepositoryScope(
          repository: repository,
          child: SeriesStatusScope(
            tracker: statusTracker,
            child: MaterialApp(
              navigatorKey: navigatorKey,
              title: 'WatchlistGo',
              themeMode: themeController.themeMode,
              theme: AppTheme.lightTheme,
              darkTheme: AppTheme.darkTheme,
              builder: (context, child) => SkeletonizerConfig(
                data: skeletonConfigOf(context),
                child: child!,
              ),
              home: HomePage(
                repository: repository,
                themeController: themeController,
              ),
            ),
          ),
        );
      },
    );
  }
}
