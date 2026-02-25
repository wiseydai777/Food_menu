import 'package:hive/hive.dart';
import '../../../../core/utils/logger.dart';

/// Local data source for favorites
/// Handles local storage with Hive
class RecipeLocalDataSource {
  static const String _favoritesBoxName = 'favorites';

  /// Get all favorite recipe IDs
  Future<List<String>> getFavoriteIds() async {
    try {
      final box = await Hive.openBox<String>(_favoritesBoxName);
      return box.values.toList();
    } catch (e) {
      AppLogger.error(' Error getting favorites', e);
      return [];
    }
  }

  /// Check if recipe is favorited
  Future<bool> isFavorite(String recipeId) async {
    try {
      final box = await Hive.openBox<String>(_favoritesBoxName);
      return box.containsKey(recipeId);
    } catch (e) {
      AppLogger.error(' Error checking favorite', e);
      return false;
    }
  }

  /// Add recipe to favorites
  Future<void> addFavorite(String recipeId) async {
    try {
      final box = await Hive.openBox<String>(_favoritesBoxName);
      await box.put(recipeId, recipeId);
      AppLogger.info('Added to favorites: $recipeId');
    } catch (e) {
      AppLogger.error(' Error adding favorite', e);
      rethrow;
    }
  }

  /// Remove recipe from favorites
  Future<void> removeFavorite(String recipeId) async {
    try {
      final box = await Hive.openBox<String>(_favoritesBoxName);
      await box.delete(recipeId);
      AppLogger.info('Removed from favorites: $recipeId');
    } catch (e) {
      AppLogger.error(' Error removing favorite', e);
      rethrow;
    }
  }

  /// Clear all favorites
  Future<void> clearFavorites() async {
    try {
      final box = await Hive.openBox<String>(_favoritesBoxName);
      await box.clear();
      AppLogger.info(' Cleared all favorites');
    } catch (e) {
      AppLogger.error(' Error clearing favorites', e);
      rethrow;
    }
  }
}
