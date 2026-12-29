import 'package:cuisinons/domain/services/instruction_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('InstructionParser', () {
    test('découpe les paragraphes et supprime les préfixes STEP', () {
      const raw = 'STEP 1\nBoil water for 10 minutes.\n\n2. Add pasta and stir.';
      final steps = InstructionParser.parse(raw);

      expect(steps, hasLength(2));
      expect(steps[0].index, 1);
      expect(steps[0].text, 'Boil water for 10 minutes.');
      expect(steps[0].suggestedDuration, const Duration(minutes: 10));
      expect(steps[1].index, 2);
      expect(steps[1].text, 'Add pasta and stir.');
      expect(steps[1].suggestedDuration, isNull);
    });

    test('détecte les durées en heures, minutes et secondes', () {
      expect(
        InstructionParser.extractDuration('Simmer gently for 2 hours.'),
        const Duration(hours: 2),
      );
      expect(
        InstructionParser.extractDuration('Bake for 15-20 mins until golden.'),
        const Duration(minutes: 15),
      );
      expect(
        InstructionParser.extractDuration('Whisk for 45 seconds.'),
        const Duration(seconds: 45),
      );
    });
  });
}
