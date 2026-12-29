import 'package:cuisinons/presentation/cubits/cooking_timer_cubit.dart';
import 'package:cuisinons/presentation/widgets/circular_timer_widget.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('CircularTimerWidget affiche le temps formaté et les contrôles',
      (tester) async {
    var toggled = false;
    var reset = false;
    var added = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CircularTimerWidget(
            timerState: const CookingTimerState(
              totalSeconds: 120,
              remainingSeconds: 75,
            ),
            onToggle: () => toggled = true,
            onReset: () => reset = true,
            onAddThirtySeconds: () => added = true,
          ),
        ),
      ),
    );

    expect(find.text('01:15'), findsOneWidget);
    expect(find.text('Démarrer'), findsOneWidget);

    await tester.tap(find.text('Démarrer'));
    expect(toggled, isTrue);

    await tester.tap(find.byIcon(Icons.replay_rounded));
    expect(reset, isTrue);

    await tester.tap(find.byIcon(Icons.more_time_rounded));
    expect(added, isTrue);
  });
}
