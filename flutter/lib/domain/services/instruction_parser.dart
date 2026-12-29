import '../entities/cooking_step.dart';

/// Découpe les instructions brutes d'une recette en étapes lisibles
/// et extrait une éventuelle durée de cuisson pour le minuteur.
class InstructionParser {
  const InstructionParser._();

  static final RegExp _durationRegex = RegExp(
    r'(\d+)\s*(?:[-–]\s*\d+\s*)?(hours?|hrs?|h|minutes?|mins?|min|seconds?|secs?|sec)\b',
    caseSensitive: false,
  );

  static List<CookingStep> parse(String rawInstructions) {
    final normalized = rawInstructions
        .replaceAll('\r\n', '\n')
        .replaceAll('\r', '\n')
        .trim();

    if (normalized.isEmpty) {
      return const [];
    }

    var segments = normalized
        .split(RegExp(r'\n+'))
        .map((line) => line.trim())
        .where((line) => line.isNotEmpty)
        .map(_stripStepPrefix)
        .where((line) => line.isNotEmpty && !RegExp(r'^STEP\s*\d+$', caseSensitive: false).hasMatch(line))
        .toList();

    // Si tout est dans un seul paragraphe très long, découper par phrases.
    if (segments.length == 1 && segments.first.length > 180) {
      final sentences = segments.first
          .split(RegExp(r'(?<=[.!?])\s+'))
          .map((s) => s.trim())
          .where((s) => s.isNotEmpty)
          .toList();
      if (sentences.length > 1) {
        segments = sentences;
      }
    }

    return [
      for (var i = 0; i < segments.length; i++)
        CookingStep(
          index: i + 1,
          text: segments[i],
          suggestedDuration: extractDuration(segments[i]),
        ),
    ];
  }

  /// Extrait la première durée plausible trouvée dans le texte d'une étape.
  static Duration? extractDuration(String text) {
    final match = _durationRegex.firstMatch(text);
    if (match == null) {
      return null;
    }
    final amount = int.tryParse(match.group(1) ?? '');
    if (amount == null || amount <= 0) {
      return null;
    }
    final unit = (match.group(2) ?? '').toLowerCase();
    if (unit.startsWith('h')) {
      return Duration(hours: amount);
    }
    if (unit.startsWith('m')) {
      return Duration(minutes: amount);
    }
    if (unit.startsWith('s')) {
      return Duration(seconds: amount);
    }
    return null;
  }

  static String _stripStepPrefix(String line) {
    return line
        .replaceFirst(RegExp(r'^(?:step\s*\d+\s*[:.)-]?|\d+\s*[.)])\s*', caseSensitive: false), '')
        .trim();
  }
}
