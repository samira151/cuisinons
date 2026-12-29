import '../entities/shopping_item.dart';

/// Contrat de persistance locale de la liste de courses.
abstract interface class ShoppingListRepository {
  Future<List<ShoppingItem>> getItems();

  Future<void> saveItems(List<ShoppingItem> items);
}
