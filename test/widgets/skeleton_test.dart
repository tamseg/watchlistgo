import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:skeletonizer/skeletonizer.dart';
import 'package:watchlistgo/theme/app_theme.dart';
import 'package:watchlistgo/widgets/media_card.dart';

void main() {
  testWidgets('a card skeleton is a skeletonized card of the same size', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.lightTheme,
        home: Scaffold(
          body: Column(
            children: [
              MediaCard.skeleton(),
              const MediaCard(title: 'Real'),
            ],
          ),
        ),
      ),
    );

    final cards = find.byType(MediaCard);
    expect(tester.getSize(cards.first), tester.getSize(cards.last));
    expect(find.byWidgetPredicate((w) => w is Skeletonizer), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
