import 'package:food_menu/features/recipes/data/datasources/recipe_local_datasource.dart';
import 'package:food_menu/features/recipes/data/datasources/recipe_remote_datasource.dart';
import 'package:food_menu/features/recipes/data/models/recipe_model.dart';
import 'package:food_menu/features/recipes/domain/repositories/recipe_repository.dart';
import '../../domain/entities/recipe.dart';
import '../../../../core/utils/logger.dart';

/// Recipe repository implementation
/// Coordinates between remote and local data sources
/// Implements the repository interface from domain layer
class RecipeRepositoryImpl implements RecipeRepository {
  final RecipeRemoteDataSource remoteDataSource;
  final RecipeLocalDataSource localDataSource;

  const RecipeRepositoryImpl({
    required this.remoteDataSource,
    required this.localDataSource,
  });

  @override
  Future<List<Recipe>> getRecipes() async {
    try {
      AppLogger.info(' Fetching recipes...');

      // Get recipes from remote source
      final recipeModels = await remoteDataSource.getRecipes();

      // Get favorite IDs from local storage
      final favoriteIds = await localDataSource.getFavoriteIds();

      // Convert to entities with favorite status
      final recipes = recipeModels.toEntities(favoriteIds: favoriteIds);

      AppLogger.info(' Fetched ${recipes.length} recipes');
      return recipes;
    } catch (e, stackTrace) {
      AppLogger.error(' Error fetching recipes', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<Recipe> getRecipeById(String id) async {
    try {
      AppLogger.info(' Fetching recipe: $id');

      final recipeModel = await remoteDataSource.getRecipeById(id);
      final isFavorite = await localDataSource.isFavorite(id);

      return recipeModel.toEntity(isFavorite: isFavorite);
    } catch (e, stackTrace) {
      AppLogger.error(' Error fetching recipe $id', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<Recipe>> searchRecipes(String query) async {
    try {
      AppLogger.info(' Searching recipes: $query');

      final recipeModels = await remoteDataSource.searchRecipes(query);
      final favoriteIds = await localDataSource.getFavoriteIds();

      final recipes = recipeModels.toEntities(favoriteIds: favoriteIds);

      AppLogger.info(' Found ${recipes.length} recipes');
      return recipes;
    } catch (e, stackTrace) {
      AppLogger.error(' Error searching recipes', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<Recipe>> getRecipesByCategory(String category) async {
    try {
      AppLogger.info(' Fetching recipes for category: $category');

      // Get all recipes and filter by category
      final allRecipes = await getRecipes();
      final filteredRecipes = allRecipes
          .where((recipe) => recipe.category == category.toLowerCase())
          .toList();

      AppLogger.info(' Found ${filteredRecipes.length} recipes in $category');
      return filteredRecipes;
    } catch (e, stackTrace) {
      AppLogger.error(' Error fetching recipes by category', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<Recipe>> getFavoriteRecipes() async {
    try {
      AppLogger.info(' Fetching favorite recipes');

      final favoriteIds = await localDataSource.getFavoriteIds();
      final allRecipes = await getRecipes();

      final favoriteRecipes = allRecipes
          .where((recipe) => favoriteIds.contains(recipe.id))
          .toList();

      AppLogger.info(' Found ${favoriteRecipes.length} favorite recipes');
      return favoriteRecipes;
    } catch (e, stackTrace) {
      AppLogger.error(' Error fetching favorites', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> toggleFavorite(String recipeId) async {
    try {
      final isFavorite = await localDataSource.isFavorite(recipeId);

      if (isFavorite) {
        await localDataSource.removeFavorite(recipeId);
        AppLogger.info('💔 Removed from favorites: $recipeId');
      } else {
        await localDataSource.addFavorite(recipeId);
        AppLogger.info('❤️ Added to favorites: $recipeId');
      }
    } catch (e, stackTrace) {
      AppLogger.error(' Error toggling favorite', e, stackTrace);
      rethrow;
    }
  }
}
