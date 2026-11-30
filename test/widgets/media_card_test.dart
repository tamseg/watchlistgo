import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/theme/app_theme.dart';
import 'package:watchlistgo/widgets/action_menu.dart';
import 'package:watchlistgo/widgets/media_card.dart';

void main() {
  testWidgets('a card lights up while its action menu is open', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.darkTheme,
        home: Scaffold(
          body: MediaCard(
            title: 'Card',
            trailing: ActionMenu(
              items: [
                ActionMenuItem(icon: Icons.check, label: 'Do', onTap: () {}),
              ],
            ),
          ),
        ),
      ),
    );

    Color border() {
      final container = tester.widget<AnimatedContainer>(
        find.byType(AnimatedContainer),
      );
      final decoration = container.decoration! as BoxDecoration;
      return (decoration.border! as Border).top.color;
    }

    expect(border(), AppColors.dark.cardBorder);

    await tester.tap(find.byIcon(Icons.more_vert));
    await tester.pumpAndSettle();
    expect(border(), AppColors.dark.litCardBorder);

    await tester.tapAt(const Offset(5, 500));
    await tester.pumpAndSettle();
    expect(border(), AppColors.dark.cardBorder);
  });
}
