import 'package:food_menu/features/shopping_list/data/datasources/shopping_list_local_datasource.dart';
import '../../domain/entities/shopping_item.dart';
import '../../domain/repositories/shopping_list_repository.dart';
import '../../../../core/utils/logger.dart';

/// Shopping list repository implementation
class ShoppingListRepositoryImpl implements ShoppingListRepository {
  final ShoppingListLocalDataSource localDataSource;

  const ShoppingListRepositoryImpl({required this.localDataSource});

  @override
  Future<List<ShoppingItem>> getShoppingItems() async {
    try {
      AppLogger.info('🛒 Getting shopping items...');
      return await localDataSource.getShoppingItems();
    } catch (e, stackTrace) {
      AppLogger.error(' Error getting shopping items', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> saveShoppingItem(ShoppingItem item) async {
    try {
      AppLogger.info(' Saving shopping item: ${item.name}');
      await localDataSource.saveShoppingItem(item);
    } catch (e, stackTrace) {
      AppLogger.error(' Error saving shopping item', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> saveShoppingItems(List<ShoppingItem> items) async {
    try {
      AppLogger.info(' Saving ${items.length} shopping items');
      await localDataSource.saveShoppingItems(items);
    } catch (e, stackTrace) {
      AppLogger.error(' Error saving shopping items', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteShoppingItem(String id) async {
    try {
      AppLogger.info(' Deleting shopping item: $id');
      await localDataSource.deleteShoppingItem(id);
    } catch (e, stackTrace) {
      AppLogger.error(' Error deleting item', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> clearShoppingList() async {
    try {
      AppLogger.info(' Clearing shopping list...');
      await localDataSource.clearShoppingList();
    } catch (e, stackTrace) {
      AppLogger.error(' Error clearing list', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteCheckedItems() async {
    try {
      AppLogger.info(' Deleting checked items...');
      await localDataSource.deleteCheckedItems();
    } catch (e, stackTrace) {
      AppLogger.error(' Error deleting checked items', e, stackTrace);
      rethrow;
    }
  }
}
