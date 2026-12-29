import 'package:flutter/material.dart';

import '../../domain/services/quantity_scaler.dart';

/// Sélecteur du nombre de personnes (de 1 à 8) avec cibles tactiles ≥ 48 dp.
class ServingsSelector extends StatelessWidget {
  const ServingsSelector({
    super.key,
    required this.servings,
    required this.onDecrement,
    required this.onIncrement,
  });

  final int servings;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final canDecrement = servings > QuantityScaler.minServings;
    final canIncrement = servings < QuantityScaler.maxServings;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Icon(Icons.people_outline_rounded, color: colorScheme.primary),
              const SizedBox(width: 8),
              Text(
                'Personnes',
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ],
          ),
          Row(
            children: [
              IconButton.filledTonal(
                tooltip: 'Diminuer le nombre de personnes',
                onPressed: canDecrement ? onDecrement : null,
                icon: const Icon(Icons.remove_rounded),
              ),
              SizedBox(
                width: 44,
                child: Semantics(
                  label: '$servings personne${servings > 1 ? 's' : ''}',
                  child: AnimatedSwitcher(
                    duration: const Duration(milliseconds: 180),
                    child: Text(
                      '$servings',
                      key: ValueKey<int>(servings),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ),
                ),
              ),
              IconButton.filledTonal(
                tooltip: 'Augmenter le nombre de personnes',
                onPressed: canIncrement ? onIncrement : null,
                icon: const Icon(Icons.add_rounded),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
