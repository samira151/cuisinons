import '../entities/ingredient.dart';
import '../entities/meal.dart';

/// Utilitaire pur Dart permettant d'analyser, adapter (1 à 8 personnes)
/// et formater les quantités d'ingrédients issues de TheMealDB.
class QuantityScaler {
  const QuantityScaler._();

  static const int minServings = 1;
  static const int maxServings = 8;

  static const Map<String, String> _unicodeFractions = {
    '½': ' 1/2 ',
    '¼': ' 1/4 ',
    '¾': ' 3/4 ',
    '⅓': ' 1/3 ',
    '⅔': ' 2/3 ',
    '⅛': ' 1/8 ',
    '⅜': ' 3/8 ',
    '⅝': ' 5/8 ',
    '⅞': ' 7/8 ',
  };

  /// Adapte une quantité brute depuis [baseServings] vers [targetServings].
  static String scaleMeasure(
    String rawMeasure, {
    required int targetServings,
    int baseServings = Meal.defaultServings,
  }) {
    final trimmed = rawMeasure.trim();
    if (trimmed.isEmpty) {
      return '';
    }
    final clampedTarget = targetServings.clamp(minServings, maxServings);
    if (clampedTarget == baseServings || baseServings <= 0) {
      return trimmed;
    }

    final factor = clampedTarget / baseServings;
    final normalized = _replaceUnicodeFractions(trimmed);

    // Cas d'une plage numérique (ex: "2-3 cloves" ou "2 - 3 tbsp").
    final rangeMatch = RegExp(
      r'^(\d+(?:[.,]\d+)?(?:\s+\d+/\d+|\s*/\s*\d+)?)\s*[-–to]+\s*(\d+(?:[.,]\d+)?(?:\s+\d+/\d+|\s*/\s*\d+)?)\s*(.*)$',
      caseSensitive: false,
    ).firstMatch(normalized);
    if (rangeMatch != null) {
      final start = _parseNumber(rangeMatch.group(1) ?? '');
      final end = _parseNumber(rangeMatch.group(2) ?? '');
      final unit = (rangeMatch.group(3) ?? '').trim();
      if (start != null && end != null) {
        final scaledStart = formatAmount(start * factor);
        final scaledEnd = formatAmount(end * factor);
        final rangeText = '$scaledStart-$scaledEnd';
        return unit.isEmpty ? rangeText : '$rangeText $unit';
      }
    }

    final parsed = parseMeasure(trimmed);
    final amount = parsed.amount;
    if (amount == null) {
      return trimmed;
    }

    final formatted = formatAmount(amount * factor);
    return parsed.unit.isEmpty ? formatted : '$formatted ${parsed.unit}';
  }

  /// Adapte la liste complète des couples (ingrédient, quantité) d'une recette.
  static List<IngredientQuantity> scaleIngredients(
    List<IngredientQuantity> ingredients, {
    required int targetServings,
    int baseServings = Meal.defaultServings,
  }) {
    return ingredients
        .map(
          (entry) => (
            ingredient: entry.ingredient,
            quantity: scaleMeasure(
              entry.quantity,
              targetServings: targetServings,
              baseServings: baseServings,
            ),
          ),
        )
        .toList(growable: false);
  }

  /// Extrait un montant numérique et son unité sous forme de record [ParsedMeasure].
  static ParsedMeasure parseMeasure(String rawMeasure) {
    final normalized = _replaceUnicodeFractions(rawMeasure.trim())
        .replaceAll(RegExp(r'\s+'), ' ');
    if (normalized.isEmpty) {
      return (amount: null, unit: '');
    }

    // Nombre mixte (ex: "1 1/2 cups").
    final mixedMatch =
        RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)\s*(.*)$').firstMatch(normalized);
    if (mixedMatch != null) {
      final whole = double.tryParse(mixedMatch.group(1) ?? '');
      final numPart = double.tryParse(mixedMatch.group(2) ?? '');
      final denPart = double.tryParse(mixedMatch.group(3) ?? '');
      if (whole != null && numPart != null && denPart != null && denPart != 0) {
        return (
          amount: whole + (numPart / denPart),
          unit: (mixedMatch.group(4) ?? '').trim(),
        );
      }
    }

    // Fraction simple (ex: "1/2 tsp").
    final fractionMatch =
        RegExp(r'^(\d+)\s*/\s*(\d+)\s*(.*)$').firstMatch(normalized);
    if (fractionMatch != null) {
      final numPart = double.tryParse(fractionMatch.group(1) ?? '');
      final denPart = double.tryParse(fractionMatch.group(2) ?? '');
      if (numPart != null && denPart != null && denPart != 0) {
        return (
          amount: numPart / denPart,
          unit: (fractionMatch.group(3) ?? '').trim(),
        );
      }
    }

    // Décimal ou entier suivi éventuellement d'une unité (ex: "400g", "1.5 L", "2 cloves").
    final numberMatch =
        RegExp(r'^(\d+(?:[.,]\d+)?)\s*(.*)$').firstMatch(normalized);
    if (numberMatch != null) {
      final value = _parseSimpleNumber(numberMatch.group(1) ?? '');
      if (value != null) {
        return (
          amount: value,
          unit: (numberMatch.group(2) ?? '').trim(),
        );
      }
    }

    return (amount: null, unit: normalized);
  }

  /// Formate un nombre proprement (ex: 2.0 -> "2", 1.5 -> "1.5", 0.333 -> "0.33").
  static String formatAmount(double value) {
    final roundedInt = value.roundToDouble();
    if ((value - roundedInt).abs() < 0.01) {
      return roundedInt.toInt().toString();
    }
    final oneDecimal = (value * 10).round() / 10;
    if ((value - oneDecimal).abs() < 0.01) {
      return oneDecimal.toStringAsFixed(1);
    }
    return value
        .toStringAsFixed(2)
        .replaceAll(RegExp(r'0+$'), '')
        .replaceAll(RegExp(r'\.$'), '');
  }

  static String _replaceUnicodeFractions(String input) {
    var result = input;
    for (final entry in _unicodeFractions.entries) {
      result = result.replaceAll(entry.key, entry.value);
    }
    return result.trim();
  }

  static double? _parseNumber(String raw) {
    final trimmed = raw.trim();
    final mixed = RegExp(r'^(\d+)\s+(\d+)\s*/\s*(\d+)$').firstMatch(trimmed);
    if (mixed != null) {
      final whole = double.tryParse(mixed.group(1) ?? '');
      final numPart = double.tryParse(mixed.group(2) ?? '');
      final denPart = double.tryParse(mixed.group(3) ?? '');
      if (whole != null && numPart != null && denPart != null && denPart != 0) {
        return whole + (numPart / denPart);
      }
    }
    final fraction = RegExp(r'^(\d+)\s*/\s*(\d+)$').firstMatch(trimmed);
    if (fraction != null) {
      final numPart = double.tryParse(fraction.group(1) ?? '');
      final denPart = double.tryParse(fraction.group(2) ?? '');
      if (numPart != null && denPart != null && denPart != 0) {
        return numPart / denPart;
      }
    }
    return _parseSimpleNumber(trimmed);
  }

  static double? _parseSimpleNumber(String raw) {
    return double.tryParse(raw.trim().replaceAll(',', '.'));
  }
}
