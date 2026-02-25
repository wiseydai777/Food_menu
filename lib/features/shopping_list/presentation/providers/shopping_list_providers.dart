import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/recipes/presentation/providers/meal_plan_providers.dart';
import 'package:food_menu/features/shopping_list/data/datasources/shopping_list_local_datasource.dart';
import 'package:food_menu/features/shopping_list/domain/entities/shopping_item.dart';
import 'package:food_menu/features/shopping_list/domain/repositories/shopping_list_repository.dart';
import 'package:food_menu/features/recipes/presentation/providers/recipe_providers.dart';
import 'package:food_menu/features/shopping_list/data/repositories/shopping_list_repository_impl.dart';
import 'package:uuid/uuid.dart';
import '../../../../core/utils/logger.dart';

// ============================================================================
// DATA SOURCE & REPOSITORY PROVIDERS
// ============================================================================

final shoppingListLocalDataSourceProvider =
    Provider<ShoppingListLocalDataSource>((ref) {
      return ShoppingListLocalDataSource();
    });

final shoppingListRepositoryProvider = Provider<ShoppingListRepository>((ref) {
  return ShoppingListRepositoryImpl(
    localDataSource: ref.watch(shoppingListLocalDataSourceProvider),
  );
});

// ============================================================================
// SHOPPING LIST STATE
// ============================================================================

class ShoppingListState {
  final List<ShoppingItem> items;
  final bool isLoading;
  final String? error;

  const ShoppingListState({
    this.items = const [],
    this.isLoading = false,
    this.error,
  });

  ShoppingListState copyWith({
    List<ShoppingItem>? items,
    bool? isLoading,
    String? error,
  }) {
    return ShoppingListState(
      items: items ?? this.items,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Get items grouped by category
  Map<String, List<ShoppingItem>> get groupedItems {
    final Map<String, List<ShoppingItem>> grouped = {};
    for (final item in items) {
      grouped.putIfAbsent(item.category, () => []).add(item);
    }
    return grouped;
  }

  /// Get unchecked items count
  int get uncheckedCount => items.where((item) => !item.isChecked).length;

  /// Get checked items count
  int get checkedCount => items.where((item) => item.isChecked).length;

  /// Check if all items are checked
  bool get allChecked =>
      items.isNotEmpty && items.every((item) => item.isChecked);
}

// ============================================================================
// SHOPPING LIST NOTIFIER (AUTO-SYNC WITH MEAL PLAN)
// ============================================================================

class ShoppingListNotifier extends StateNotifier<ShoppingListState> {
  final ShoppingListRepository repository;
  final Ref ref;
  final _uuid = const Uuid();

  ShoppingListNotifier(this.repository, this.ref)
    : super(const ShoppingListState()) {
    loadShoppingItems();

    // Auto-sync with meal plan changes
    ref.listen(mealPlanProvider, (previous, next) {
      if (previous?.mealPlans != next.mealPlans) {
        _autoSyncWithMealPlan();
      }
    });
  }

  /// Auto-sync shopping list with meal plan
  Future<void> _autoSyncWithMealPlan() async {
    try {
      AppLogger.info(' Auto-syncing shopping list with meal plan...');

      final mealPlans = ref.read(mealPlanProvider).mealPlans;
      final recipes = ref.read(recipeListProvider).recipes;

      // Debug logs
      if (mealPlans.isEmpty) {
        AppLogger.info(' No meal plans found');
        return;
      }

      if (mealPlans.isEmpty) {
        AppLogger.info(' No meal plans found');
        return;
      }

      // Remove all auto-generated items (items with recipeId)
      final manualItems = state.items
          .where((item) => item.recipeId == null)
          .toList();

      // Generate new items from current meal plan
      final Set<String> addedIngredients = {};
      final List<ShoppingItem> newAutoItems = [];

      for (final meal in mealPlans) {
        final recipe = recipes.where((r) => r.id == meal.recipeId);
        if (recipe.isEmpty) continue;

        final foundRecipe = recipe.first;

        for (final ingredient in foundRecipe.ingredients) {
          final key = ingredient.toLowerCase();
          if (!addedIngredients.contains(key)) {
            addedIngredients.add(key);
            newAutoItems.add(
              ShoppingItem(
                id: _uuid.v4(),
                name: ingredient,
                recipeId: foundRecipe.id,
                recipeName: foundRecipe.title,
                category: _categorizeIngredient(ingredient),
              ),
            );
          }
        }
      }

      // Combine manual items + new auto-generated items
      final allItems = [...manualItems, ...newAutoItems];

      // Save to repository
      await repository.clearShoppingList();
      if (allItems.isNotEmpty) {
        await repository.saveShoppingItems(allItems);
      }

      state = state.copyWith(items: allItems);
      AppLogger.info(
        ' Auto-synced ${newAutoItems.length} ingredients from meal plan',
      );
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to auto-sync', e, stackTrace);
    }
  }

  /// Load all shopping items
  Future<void> loadShoppingItems() async {
    AppLogger.info('🛒 Loading shopping items...');
    state = state.copyWith(isLoading: true, error: null);

    try {
      final items = await repository.getShoppingItems();
      state = state.copyWith(items: items, isLoading: false);
      AppLogger.info(' Loaded ${items.length} shopping items');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to load shopping items', e, stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load shopping list',
      );
    }
  }

  /// Add a single item manually
  Future<void> addItem(String name, {String category = 'Other'}) async {
    try {
      final item = ShoppingItem(id: _uuid.v4(), name: name, category: category);

      await repository.saveShoppingItem(item);
      state = state.copyWith(items: [...state.items, item]);
      AppLogger.info(' Added manual item: $name');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to add item', e, stackTrace);
    }
  }

  /// Toggle item checked status
  Future<void> toggleItem(String itemId) async {
    try {
      final updatedItems = state.items.map((item) {
        if (item.id == itemId) {
          return item.copyWith(isChecked: !item.isChecked);
        }
        return item;
      }).toList();

      final updatedItem = updatedItems.firstWhere((item) => item.id == itemId);
      await repository.saveShoppingItem(updatedItem);

      state = state.copyWith(items: updatedItems);
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to toggle item', e, stackTrace);
    }
  }

  /// Delete a single item
  Future<void> deleteItem(String itemId) async {
    try {
      await repository.deleteShoppingItem(itemId);
      state = state.copyWith(
        items: state.items.where((item) => item.id != itemId).toList(),
      );
      AppLogger.info(' Deleted item: $itemId');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to delete item', e, stackTrace);
    }
  }

  /// Delete all checked items
  Future<void> deleteCheckedItems() async {
    try {
      await repository.deleteCheckedItems();
      state = state.copyWith(
        items: state.items.where((item) => !item.isChecked).toList(),
      );
      AppLogger.info(' Deleted checked items');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to delete checked items', e, stackTrace);
    }
  }

  /// Clear entire shopping list
  Future<void> clearShoppingList() async {
    try {
      await repository.clearShoppingList();
      state = state.copyWith(items: []);
      AppLogger.info(' Cleared shopping list');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to clear shopping list', e, stackTrace);
    }
  }

  /// Manual sync with meal plan (button trigger)
  Future<void> syncWithMealPlan() async {
    await _autoSyncWithMealPlan();
  }

  /// Check/uncheck all items
  Future<void> toggleAll() async {
    try {
      final allChecked = state.allChecked;
      final updatedItems = state.items
          .map((item) => item.copyWith(isChecked: !allChecked))
          .toList();

      await repository.saveShoppingItems(updatedItems);
      state = state.copyWith(items: updatedItems);
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to toggle all', e, stackTrace);
    }
  }

  /// Categorize ingredient automatically
  String _categorizeIngredient(String ingredient) {
    final lower = ingredient.toLowerCase();

    if (_containsAny(lower, [
      'tomato',
      'onion',
      'garlic',
      'pepper',
      'lettuce',
      'spinach',
      'carrot',
      'celery',
      'cucumber',
      'avocado',
      'lemon',
      'lime',
      'banana',
      'apple',
      'berry',
      'herb',
      'cilantro',
      'parsley',
      'basil',
      'ginger',
    ])) {
      return '🥦 Produce';
    }

    if (_containsAny(lower, [
      'chicken',
      'beef',
      'pork',
      'lamb',
      'turkey',
      'bacon',
      'sausage',
      'fish',
      'salmon',
      'shrimp',
      'pancetta',
      'ground',
      'steak',
      'meat',
    ])) {
      return '🥩 Meat & Seafood';
    }

    if (_containsAny(lower, [
      'milk',
      'cheese',
      'butter',
      'cream',
      'yogurt',
      'egg',
      'parmesan',
      'mozzarella',
      'feta',
      'ricotta',
    ])) {
      return ' Dairy & Eggs';
    }

    if (_containsAny(lower, [
      'flour',
      'bread',
      'pasta',
      'rice',
      'noodle',
      'oat',
      'spaghetti',
      'tortilla',
      'taco',
      'cereal',
      'grain',
    ])) {
      return ' Grains & Pasta';
    }

    if (_containsAny(lower, [
      'oil',
      'vinegar',
      'sauce',
      'paste',
      'can',
      'stock',
      'broth',
      'tomatoes',
      'beans',
      'coconut',
      'honey',
      'sugar',
      'salt',
      'pepper',
      'spice',
      'seasoning',
    ])) {
      return ' Pantry & Spices';
    }

    if (_containsAny(lower, ['frozen', 'ice'])) {
      return '🧊 Frozen';
    }

    return '🛒 Other';
  }

  bool _containsAny(String text, List<String> keywords) {
    return keywords.any((keyword) => text.contains(keyword));
  }
}

// ============================================================================
// PROVIDERS - THIS WAS MISSING!
// ============================================================================

final shoppingListProvider =
    StateNotifierProvider<ShoppingListNotifier, ShoppingListState>((ref) {
      final repository = ref.watch(shoppingListRepositoryProvider);
      return ShoppingListNotifier(repository, ref);
    });

final totalItemsProvider = Provider<int>((ref) {
  return ref.watch(shoppingListProvider).items.length;
});

final uncheckedItemsProvider = Provider<int>((ref) {
  return ref.watch(shoppingListProvider).uncheckedCount;
});
