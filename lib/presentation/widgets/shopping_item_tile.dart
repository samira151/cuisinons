import 'package:flutter/material.dart';

import '../../domain/entities/shopping_item.dart';

/// Ligne d'article dans la liste de courses.
/// - Animation implicite du style (barré + opacité) quand l'article est coché.
/// - Cibles tactiles ≥ 48 dp et étiquettes [Semantics] complètes.
class ShoppingItemTile extends StatelessWidget {
  const ShoppingItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
  });

  final ShoppingItem item;
  final VoidCallback onToggle;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final semanticLabel = StringBuffer(item.name);
    if (item.quantity.isNotEmpty) {
      semanticLabel.write(', ${item.quantity}');
    }
    semanticLabel.write(item.isChecked ? ', acheté' : ', à acheter');

    return AnimatedContainer(
      duration: const Duration(milliseconds: 240),
      curve: Curves.easeOutCubic,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      decoration: BoxDecoration(
        color: item.isChecked
            ? colorScheme.surfaceContainerHighest
            : colorScheme.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: item.isChecked
              ? Colors.transparent
              : colorScheme.outlineVariant,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onToggle,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Row(
                children: [
                  Semantics(
                    checked: item.isChecked,
                    label: semanticLabel.toString(),
                    child: SizedBox(
                      width: 48,
                      height: 48,
                      child: Checkbox(
                        value: item.isChecked,
                        onChanged: (_) => onToggle(),
                      ),
                    ),
                  ),
                  Expanded(
                    child: AnimatedOpacity(
                      duration: const Duration(milliseconds: 200),
                      opacity: item.isChecked ? 0.58 : 1.0,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          AnimatedDefaultTextStyle(
                            duration: const Duration(milliseconds: 200),
                            style: (theme.textTheme.bodyLarge ??
                                    const TextStyle(fontSize: 16))
                                .copyWith(
                              fontWeight: FontWeight.w600,
                              color: colorScheme.onSurface,
                              decoration: item.isChecked
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                            ),
                            child: Text(
                              item.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (item.quantity.isNotEmpty) ...[
                            const SizedBox(height: 2),
                            AnimatedDefaultTextStyle(
                              duration: const Duration(milliseconds: 200),
                              style: (theme.textTheme.bodySmall ??
                                      const TextStyle(fontSize: 12))
                                  .copyWith(
                                color: colorScheme.onSurfaceVariant,
                                decoration: item.isChecked
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                              child: Text(item.quantity),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Supprimer ${item.name}',
                    onPressed: onDelete,
                    icon: Icon(
                      Icons.delete_outline_rounded,
                      color: colorScheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
