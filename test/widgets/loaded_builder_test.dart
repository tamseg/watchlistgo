import 'dart:async';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:watchlistgo/services/public_documents.dart';
import 'package:watchlistgo/widgets/loaded_builder.dart';

const ready = (status: LoadStatus.ready, value: 'data');

Future<StreamController<Loaded<String>>> pumpBuilder(
  WidgetTester tester,
) async {
  final controller = StreamController<Loaded<String>>();
  addTearDown(controller.close);
  await tester.pumpWidget(
    Directionality(
      textDirection: TextDirection.ltr,
      child: LoadedBuilder<String>(
        watch: () => controller.stream,
        patience: const Duration(seconds: 30),
        builder: (context, state) => Text(state.status.name),
      ),
    ),
  );
  return controller;
}

void main() {
  testWidgets('waits while the document is being created', (tester) async {
    final controller = await pumpBuilder(tester);
    controller.add(loadingDocument);
    await tester.pumpAndSettle();
    expect(find.text('loading'), findsOneWidget);

    controller.add(ready);
    await tester.pumpAndSettle();
    expect(find.text('ready'), findsOneWidget);
  });

  testWidgets('gives up after its patience runs out', (tester) async {
    await pumpBuilder(tester);
    await tester.pump(const Duration(seconds: 31));
    expect(find.text('unavailable'), findsOneWidget);
  });

  testWidgets('shows data that arrives after giving up', (tester) async {
    final controller = await pumpBuilder(tester);
    await tester.pump(const Duration(seconds: 31));
    controller.add(ready);
    await tester.pumpAndSettle();
    expect(find.text('ready'), findsOneWidget);
  });

  testWidgets('an unreadable document is unavailable right away', (
    tester,
  ) async {
    final controller = await pumpBuilder(tester);
    controller.add(unavailableDocument);
    await tester.pumpAndSettle();
    expect(find.text('unavailable'), findsOneWidget);
  });
}
