import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/shopping_item.dart';
import '../../../../core/utils/logger.dart';

/// Local data source for shopping list
class ShoppingListLocalDataSource {
  static const String _boxName = 'shopping_list';

  /// Get all shopping items
  Future<List<ShoppingItem>> getShoppingItems() async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      return box.values
          .map((json) => ShoppingItem.fromJson(
                jsonDecode(json) as Map<String, dynamic>,
              ))
          .toList();
    } catch (e) {
      AppLogger.error(' Error getting shopping items', e);
      return [];
    }
  }

  /// Get meal plans for a specific week
  Future<List<ShoppingItem>> getShoppingItemsForWeek(DateTime weekStart) async {
    try {
      final allItems = await getShoppingItems();
      weekStart.add(const Duration(days: 7));

      return allItems.where((item) {
        // Filter logic if needed
        return true;
      }).toList();
    } catch (e) {
      AppLogger.error(' Error getting shopping items for week', e);
      return [];
    }
  }

  /// Save a shopping item
  Future<void> saveShoppingItem(ShoppingItem item) async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      await box.put(item.id, jsonEncode(item.toJson()));
      AppLogger.info(' Saved shopping item: ${item.id}');
    } catch (e) {
      AppLogger.error(' Error saving shopping item', e);
      rethrow;
    }
  }

  /// Save multiple items at once
  Future<void> saveShoppingItems(List<ShoppingItem> items) async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      for (final item in items) {
        await box.put(item.id, jsonEncode(item.toJson()));
      }
      AppLogger.info(' Saved ${items.length} shopping items');
    } catch (e) {
      AppLogger.error(' Error saving shopping items', e);
      rethrow;
    }
  }

  /// Delete a shopping item
  Future<void> deleteShoppingItem(String id) async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      await box.delete(id);
      AppLogger.info(' Deleted shopping item: $id');
    } catch (e) {
      AppLogger.error(' Error deleting shopping item', e);
      rethrow;
    }
  }

  /// Clear all shopping items
  Future<void> clearShoppingList() async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      await box.clear();
      AppLogger.info(' Cleared shopping list');
    } catch (e) {
      AppLogger.error(' Error clearing shopping list', e);
      rethrow;
    }
  }

  /// Delete all checked items
  Future<void> deleteCheckedItems() async {
    try {
      final items = await getShoppingItems();
      final box = await Hive.openBox<String>(_boxName);
      for (final item in items.where((i) => i.isChecked)) {
        await box.delete(item.id);
      }
      AppLogger.info(' Deleted checked items');
    } catch (e) {
      AppLogger.error(' Error deleting checked items', e);
      rethrow;
    }
  }
}