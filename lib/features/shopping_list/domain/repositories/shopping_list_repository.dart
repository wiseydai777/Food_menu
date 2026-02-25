import '../entities/shopping_item.dart';

/// Shopping list repository interface
abstract class ShoppingListRepository {
  Future<List<ShoppingItem>> getShoppingItems();
  Future<void> saveShoppingItem(ShoppingItem item);
  Future<void> saveShoppingItems(List<ShoppingItem> items);
  Future<void> deleteShoppingItem(String id);
  Future<void> clearShoppingList();
  Future<void> deleteCheckedItems();
}