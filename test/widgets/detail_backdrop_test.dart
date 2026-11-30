import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/theme/app_theme.dart';
import 'package:watchlistgo/widgets/detail_backdrop.dart';

void main() {
  testWidgets('without a logo the title spans the header width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(411, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: const Scaffold(
          body: DetailBackdrop(
            backdropUrl: null,
            logo: null,
            title: 'Cyberpunk: Edgerunners 2',
          ),
        ),
      ),
    );

    final title = find.text('Cyberpunk: Edgerunners 2');
    expect(tester.getTopLeft(title).dx, 16);
    expect(tester.getTopRight(title).dx, 411 - 16);
    expect(tester.takeException(), isNull);
  });
}
