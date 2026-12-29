import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/shopping_item.dart';
import '../cubits/shopping_list_cubit.dart';
import '../widgets/shopping_item_tile.dart';
import '../widgets/state_views.dart';
import '../widgets/theme_mode_button.dart';

/// Écran de la liste de courses :
/// - Ajout manuel avec cumul automatique sans doublon
/// - Articles cochés déplacés en bas et barrés
/// - Animation via [AnimatedList] et animations implicites
/// - Confirmation avant de vider les articles cochés
class ShoppingListScreen extends StatefulWidget {
  const ShoppingListScreen({super.key});

  @override
  State<ShoppingListScreen> createState() => _ShoppingListScreenState();
}

class _ShoppingListScreenState extends State<ShoppingListScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _quantityController = TextEditingController();
  final GlobalKey<AnimatedListState> _listKey = GlobalKey<AnimatedListState>();
  List<ShoppingItem> _displayedItems = [];

  @override
  void initState() {
    super.initState();
    _displayedItems =
        List<ShoppingItem>.from(context.read<ShoppingListCubit>().state.items);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _quantityController.dispose();
    super.dispose();
  }

  void _syncAnimatedList(List<ShoppingItem> nextItems) {
    final listState = _listKey.currentState;
    if (listState == null) {
      setState(() {
        _displayedItems = List<ShoppingItem>.from(nextItems);
      });
      return;
    }

    // 1. Retirer les articles supprimés ou déplacés.
    for (var i = _displayedItems.length - 1; i >= 0; i--) {
      final existing = _displayedItems[i];
      final targetIndex = nextItems.indexWhere((item) => item.id == existing.id);
      if (targetIndex == -1 || targetIndex != i) {
        final removed = _displayedItems.removeAt(i);
        listState.removeItem(
          i,
          (context, animation) => SizeTransition(
            sizeFactor: animation,
            child: FadeTransition(
              opacity: animation,
              child: ShoppingItemTile(
                item: removed,
                onToggle: () {},
                onDelete: () {},
              ),
            ),
          ),
          duration: const Duration(milliseconds: 220),
        );
      }
    }

    // 2. Insérer les nouveaux articles et ceux qui ont changé de position.
    for (var i = 0; i < nextItems.length; i++) {
      final incoming = nextItems[i];
      if (i < _displayedItems.length && _displayedItems[i].id == incoming.id) {
        _displayedItems[i] = incoming;
      } else {
        _displayedItems.insert(i, incoming);
        listState.insertItem(
          i,
          duration: const Duration(milliseconds: 220),
        );
      }
    }

    setState(() {});
  }

  void _addManualItem() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      return;
    }
    final quantity = _quantityController.text.trim();
    context
        .read<ShoppingListCubit>()
        .addManualItem(name: name, quantity: quantity);
    _nameController.clear();
    _quantityController.clear();
    FocusScope.of(context).unfocus();
  }

  Future<void> _confirmClearChecked(BuildContext context) async {
    final checkedCount = context.read<ShoppingListCubit>().state.checkedCount;
    if (checkedCount == 0) {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Vider les articles cochés ?'),
        content: Text(
          'Voulez-vous supprimer $checkedCount article${checkedCount > 1 ? 's' : ''} coché${checkedCount > 1 ? 's' : ''} de votre liste de courses ?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Annuler'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Vider'),
          ),
        ],
      ),
    );

    if (confirmed == true && context.mounted) {
      await context.read<ShoppingListCubit>().clearChecked();
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ShoppingListCubit, ShoppingListState>(
      listener: (context, state) => _syncAnimatedList(state.items),
      builder: (context, state) {
        final checkedCount = state.checkedCount;

        return Scaffold(
          appBar: AppBar(
            title: const Text('Liste de courses'),
            actions: [
              if (checkedCount > 0)
                IconButton(
                  tooltip: 'Vider les articles cochés',
                  onPressed: () => _confirmClearChecked(context),
                  icon: const Icon(Icons.cleaning_services_outlined),
                ),
              const ThemeModeButton(),
            ],
          ),
          body: Column(
            children: [
              _AddItemBar(
                nameController: _nameController,
                quantityController: _quantityController,
                onSubmit: _addManualItem,
              ),
              if (checkedCount > 0)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${state.uncheckedCount} à acheter · $checkedCount coché${checkedCount > 1 ? 's' : ''}',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context)
                                  .colorScheme
                                  .onSurfaceVariant,
                            ),
                      ),
                      TextButton.icon(
                        onPressed: () => _confirmClearChecked(context),
                        icon: const Icon(Icons.delete_sweep_outlined, size: 18),
                        label: const Text('Vider les cochés'),
                      ),
                    ],
                  ),
                ),
              Expanded(
                child: _displayedItems.isEmpty
                    ? const EmptyView(
                        icon: Icons.shopping_cart_outlined,
                        title: 'Votre liste est vide',
                        message:
                            'Ajoutez des articles ci-dessus ou importez les ingrédients d’une recette.',
                      )
                    : AnimatedList(
                        key: _listKey,
                        padding: const EdgeInsets.only(top: 4, bottom: 24),
                        initialItemCount: _displayedItems.length,
                        itemBuilder: (context, index, animation) {
                          if (index >= _displayedItems.length) {
                            return const SizedBox.shrink();
                          }
                          final item = _displayedItems[index];
                          return SizeTransition(
                            sizeFactor: animation,
                            child: FadeTransition(
                              opacity: animation,
                              child: ShoppingItemTile(
                                key: ValueKey<String>(item.id),
                                item: item,
                                onToggle: () => context
                                    .read<ShoppingListCubit>()
                                    .toggleItem(item.id),
                                onDelete: () => context
                                    .read<ShoppingListCubit>()
                                    .removeItem(item.id),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _AddItemBar extends StatelessWidget {
  const _AddItemBar({
    required this.nameController,
    required this.quantityController,
    required this.onSubmit,
  });

  final TextEditingController nameController;
  final TextEditingController quantityController;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            flex: 3,
            child: TextField(
              controller: nameController,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Ajouter un article…',
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(
            flex: 2,
            child: TextField(
              controller: quantityController,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => onSubmit(),
              decoration: const InputDecoration(
                hintText: 'Qté (ex : 200 g)',
              ),
            ),
          ),
          const SizedBox(width: 8),
          FilledButton(
            style: FilledButton.styleFrom(
              padding: EdgeInsets.zero,
              minimumSize: const Size(48, 48),
            ),
            onPressed: onSubmit,
            child: const Icon(
              Icons.add_rounded,
              semanticLabel: 'Ajouter à la liste',
            ),
          ),
        ],
      ),
    );
  }
}
