import 'package:cuisinons/presentation/widgets/servings_selector.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ServingsSelector respecte les bornes 1 et 8', (tester) async {
    var decrementCalls = 0;
    var incrementCalls = 0;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ServingsSelector(
            servings: 1,
            onDecrement: () => decrementCalls++,
            onIncrement: () => incrementCalls++,
          ),
        ),
      ),
    );

    expect(find.text('1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.remove_rounded));
    expect(decrementCalls, 0);

    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(incrementCalls, 1);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ServingsSelector(
            servings: 8,
            onDecrement: () => decrementCalls++,
            onIncrement: () => incrementCalls++,
          ),
        ),
      ),
    );

    await tester.tap(find.byIcon(Icons.add_rounded));
    expect(incrementCalls, 1);

    await tester.tap(find.byIcon(Icons.remove_rounded));
    expect(decrementCalls, 1);
  });
}
