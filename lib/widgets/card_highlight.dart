import 'package:material_ui/material_ui.dart';

class CardHighlight extends InheritedWidget {
  final ValueNotifier<bool> lit;

  const CardHighlight({required this.lit, required super.child, super.key});

  static ValueNotifier<bool>? maybeOf(BuildContext context) =>
      context.getInheritedWidgetOfExactType<CardHighlight>()?.lit;

  @override
  bool updateShouldNotify(CardHighlight oldWidget) => oldWidget.lit != lit;
}
