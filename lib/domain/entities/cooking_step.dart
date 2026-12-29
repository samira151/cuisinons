import 'package:equatable/equatable.dart';

/// Étape individuelle affichée dans le mode cuisine.
class CookingStep extends Equatable {
  const CookingStep({
    required this.index,
    required this.text,
    this.suggestedDuration,
  });

  /// Position (1-based pour l'affichage).
  final int index;
  final String text;

  /// Durée de cuisson détectée automatiquement, le cas échéant.
  final Duration? suggestedDuration;

  @override
  List<Object?> get props => [index, text, suggestedDuration];
}
