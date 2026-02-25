import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/recipes/data/repositories/recipe_repository_impl.dart';
import '../../data/datasources/recipe_local_datasource.dart';
import '../../data/datasources/recipe_remote_datasource.dart';
import '../../domain/entities/recipe.dart';
import '../../domain/repositories/recipe_repository.dart';
import '../../../../core/utils/logger.dart';

// ============================================================================
// DATA SOURCE PROVIDERS
// ============================================================================

/// Remote data source provider
final recipeRemoteDataSourceProvider = Provider<RecipeRemoteDataSource>((ref) {
  return RecipeRemoteDataSourceImpl();
});

/// Local data source provider
final recipeLocalDataSourceProvider = Provider<RecipeLocalDataSource>((ref) {
  return RecipeLocalDataSource();
});

// ============================================================================
// REPOSITORY PROVIDER
// ============================================================================

/// Recipe repository provider
/// Provides the repository implementation with injected data sources
final recipeRepositoryProvider = Provider<RecipeRepository>((ref) {
  return RecipeRepositoryImpl(
    remoteDataSource: ref.watch(recipeRemoteDataSourceProvider),
    localDataSource: ref.watch(recipeLocalDataSourceProvider),
  );
});

// ============================================================================
// STATE PROVIDERS (UI STATE)
// ============================================================================

/// View mode provider (grid or list)
enum ViewMode { grid, list }

final viewModeProvider = StateProvider<ViewMode>((ref) => ViewMode.grid);

/// Search query provider
final searchQueryProvider = StateProvider<String>((ref) => '');

/// Selected category provider
/// null means "all categories"
final selectedCategoryProvider = StateProvider<String?>((ref) => null);

/// Available categories
final categoriesProvider = Provider<List<String>>((ref) {
  return ['breakfast', 'lunch', 'dinner', 'dessert', 'snacks', 'drinks'];
});

// ============================================================================
// RECIPE LIST PROVIDER (MAIN STATE)
// ============================================================================

/// Recipe list state
class RecipeListState {
  final List<Recipe> recipes;
  final bool isLoading;
  final String? error;

  const RecipeListState({
    this.recipes = const [],
    this.isLoading = false,
    this.error,
  });

  RecipeListState copyWith({
    List<Recipe>? recipes,
    bool? isLoading,
    String? error,
  }) {
    return RecipeListState(
      recipes: recipes ?? this.recipes,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }
}

/// Recipe list notifier
/// Manages recipe list state with loading, error, and data
class RecipeListNotifier extends StateNotifier<RecipeListState> {
  final RecipeRepository repository;

  RecipeListNotifier(this.repository) : super(const RecipeListState()) {
    // Load recipes on initialization
    loadRecipes();
  }

  /// Load all recipes
  Future<void> loadRecipes() async {
    AppLogger.info(' Loading recipes...');

    // Set loading state
    state = state.copyWith(isLoading: true, error: null);

    try {
      // Fetch recipes from repository
      final recipes = await repository.getRecipes();

      // Update state with recipes
      state = state.copyWith(recipes: recipes, isLoading: false, error: null);

      AppLogger.info(' Loaded ${recipes.length} recipes');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to load recipes', e, stackTrace);

      // Update state with error
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load recipes. Please try again.',
      );
    }
  }

  /// Refresh recipes (for pull-to-refresh)
  Future<void> refreshRecipes() async {
    AppLogger.info('Refreshing recipes...');

    try {
      final recipes = await repository.getRecipes();
      state = state.copyWith(recipes: recipes, error: null);
      AppLogger.info(' Refreshed ${recipes.length} recipes');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to refresh recipes', e, stackTrace);
      // Don't update error state on refresh failure
      // User can still see old data
    }
  }

  /// Search recipes
  Future<void> searchRecipes(String query) async {
    AppLogger.info(' Searching: $query');

    if (query.isEmpty) {
      // If query is empty, reload all recipes
      await loadRecipes();
      return;
    }

    state = state.copyWith(isLoading: true, error: null);

    try {
      final recipes = await repository.searchRecipes(query);
      state = state.copyWith(recipes: recipes, isLoading: false);
      AppLogger.info(' Found ${recipes.length} recipes');
    } catch (e, stackTrace) {
      AppLogger.error(' Search failed', e, stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Search failed. Please try again.',
      );
    }
  }

  /// Filter by category
  Future<void> filterByCategory(String? category) async {
    AppLogger.info(' Filtering by: ${category ?? "all"}');

    state = state.copyWith(isLoading: true, error: null);

    try {
      final recipes = category == null
          ? await repository.getRecipes()
          : await repository.getRecipesByCategory(category);

      state = state.copyWith(recipes: recipes, isLoading: false);
      AppLogger.info(' Found ${recipes.length} recipes');
    } catch (e, stackTrace) {
      AppLogger.error(' Filter failed', e, stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Filter failed. Please try again.',
      );
    }
  }

  /// Toggle favorite
  Future<void> toggleFavorite(String recipeId) async {
    try {
      await repository.toggleFavorite(recipeId);

      // Update recipe in current list
      final updatedRecipes = state.recipes.map((recipe) {
        if (recipe.id == recipeId) {
          return recipe.copyWith(isFavorite: !recipe.isFavorite);
        }
        return recipe;
      }).toList();

      state = state.copyWith(recipes: updatedRecipes);
      AppLogger.info(' Toggled favorite: $recipeId');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to toggle favorite', e, stackTrace);
    }
  }
}

/// Recipe list provider
/// Provides recipe list state and notifier methods
final recipeListProvider =
    StateNotifierProvider<RecipeListNotifier, RecipeListState>((ref) {
      final repository = ref.watch(recipeRepositoryProvider);
      return RecipeListNotifier(repository);
    });

// ============================================================================
// FILTERED RECIPES PROVIDER (COMPUTED STATE)
// ============================================================================

/// Filtered recipes based on search and category
/// This is a computed provider that combines multiple states
final filteredRecipesProvider = Provider<List<Recipe>>((ref) {
  final recipeListState = ref.watch(recipeListProvider);
  final searchQuery = ref.watch(searchQueryProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  var recipes = recipeListState.recipes;

  // Filter by search query (local filtering for better UX)
  if (searchQuery.isNotEmpty) {
    final query = searchQuery.toLowerCase();
    recipes = recipes.where((recipe) {
      return recipe.title.toLowerCase().contains(query) ||
          recipe.description.toLowerCase().contains(query) ||
          recipe.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  }

  // Filter by category
  if (selectedCategory != null) {
    recipes = recipes.where((recipe) {
      return recipe.category == selectedCategory;
    }).toList();
  }

  return recipes;
});

// ============================================================================
// INDIVIDUAL RECIPE PROVIDER
// ============================================================================

/// Individual recipe provider
/// Fetches a single recipe by ID
final recipeDetailProvider = FutureProvider.family<Recipe, String>((
  ref,
  recipeId,
) async {
  final repository = ref.watch(recipeRepositoryProvider);
  return await repository.getRecipeById(recipeId);
});
