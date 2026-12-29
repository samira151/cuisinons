import 'package:cuisinons/domain/entities/shopping_item.dart';
import 'package:cuisinons/presentation/widgets/shopping_item_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('ShoppingItemTile affiche un article à cocher et réagit aux clics',
      (tester) async {
    var toggled = false;
    var deleted = false;

    const item = ShoppingItem(
      id: 'item-1',
      name: 'Penne',
      quantity: '400 g',
      isChecked: false,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShoppingItemTile(
            item: item,
            onToggle: () => toggled = true,
            onDelete: () => deleted = true,
          ),
        ),
      ),
    );

    expect(find.text('Penne'), findsOneWidget);
    expect(find.text('400 g'), findsOneWidget);

    final checkbox = tester.widget<Checkbox>(find.byType(Checkbox));
    expect(checkbox.value, isFalse);

    await tester.tap(find.byType(Checkbox));
    expect(toggled, isTrue);

    await tester.tap(find.byIcon(Icons.delete_outline_rounded));
    expect(deleted, isTrue);

    // Vérifie la cible tactile minimale de 48 dp.
    final checkboxSize = tester.getSize(find.byType(Checkbox));
    expect(checkboxSize.width, greaterThanOrEqualTo(48));
    expect(checkboxSize.height, greaterThanOrEqualTo(48));
  });

  testWidgets('ShoppingItemTile barre le texte lorsqu’il est coché',
      (tester) async {
    const checkedItem = ShoppingItem(
      id: 'item-2',
      name: 'Lait',
      quantity: '1 l',
      isChecked: true,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ShoppingItemTile(
            item: checkedItem,
            onToggle: () {},
            onDelete: () {},
          ),
        ),
      ),
    );

    final animatedTextStyle = tester.widget<AnimatedDefaultTextStyle>(
      find
          .ancestor(
            of: find.text('Lait'),
            matching: find.byType(AnimatedDefaultTextStyle),
          )
          .first,
    );
    expect(animatedTextStyle.style.decoration, TextDecoration.lineThrough);
  });
}
