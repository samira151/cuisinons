import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../domain/entities/ingredient.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../../domain/services/shopping_list_merger.dart';

class ShoppingListState extends Equatable {
  const ShoppingListState({
    this.items = const [],
    this.isLoaded = false,
  });

  final List<ShoppingItem> items;
  final bool isLoaded;

  int get uncheckedCount => items.where((item) => !item.isChecked).length;

  int get checkedCount => items.where((item) => item.isChecked).length;

  @override
  List<Object?> get props => [items, isLoaded];
}

class ShoppingListCubit extends Cubit<ShoppingListState> {
  ShoppingListCubit(this._repository) : super(const ShoppingListState());

  final ShoppingListRepository _repository;

  Future<void> load() async {
    final saved = await _repository.getItems();
    emit(
      ShoppingListState(
        items: ShoppingListMerger.sortItems(saved),
        isLoaded: true,
      ),
    );
  }

  Future<void> addIngredients(List<IngredientQuantity> ingredients) async {
    final updated = ShoppingListMerger.mergeIngredients(
      state.items,
      ingredients,
      nowEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    emit(ShoppingListState(items: updated, isLoaded: true));
    await _repository.saveItems(updated);
  }

  Future<void> addManualItem({
    required String name,
    String quantity = '',
  }) async {
    final updated = ShoppingListMerger.addManualItem(
      state.items,
      name: name,
      quantity: quantity,
      nowEpochMs: DateTime.now().millisecondsSinceEpoch,
    );
    emit(ShoppingListState(items: updated, isLoaded: true));
    await _repository.saveItems(updated);
  }

  Future<void> toggleItem(String id) async {
    final toggled = state.items
        .map(
          (item) => item.id == id
              ? item.copyWith(isChecked: !item.isChecked)
              : item,
        )
        .toList(growable: false);
    final sorted = ShoppingListMerger.sortItems(toggled);
    emit(ShoppingListState(items: sorted, isLoaded: true));
    await _repository.saveItems(sorted);
  }

  Future<void> removeItem(String id) async {
    final updated =
        state.items.where((item) => item.id != id).toList(growable: false);
    emit(ShoppingListState(items: updated, isLoaded: true));
    await _repository.saveItems(updated);
  }

  Future<void> clearChecked() async {
    final updated =
        state.items.where((item) => !item.isChecked).toList(growable: false);
    emit(ShoppingListState(items: updated, isLoaded: true));
    await _repository.saveItems(updated);
  }
}
