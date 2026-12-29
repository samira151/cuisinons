import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../datasources/local_storage_data_source.dart';
import '../models/shopping_item_model.dart';

/// Implémentation locale de [ShoppingListRepository].
class ShoppingListRepositoryImpl implements ShoppingListRepository {
  ShoppingListRepositoryImpl(this._localDataSource);

  final LocalStorageDataSource _localDataSource;

  @override
  Future<List<ShoppingItem>> getItems() async {
    final models = await _localDataSource.readShoppingItems();
    return models.map((model) => model.toEntity()).toList(growable: false);
  }

  @override
  Future<void> saveItems(List<ShoppingItem> items) async {
    final models =
        items.map(ShoppingItemModel.fromEntity).toList(growable: false);
    await _localDataSource.writeShoppingItems(models);
  }
}
