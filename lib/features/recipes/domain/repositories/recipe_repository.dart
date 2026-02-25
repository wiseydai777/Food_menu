import '../../domain/entities/recipe.dart';

/// Recipe repository interface
abstract class RecipeRepository {
  Future<List<Recipe>> getRecipes();
  Future<Recipe> getRecipeById(String id);
  Future<List<Recipe>> searchRecipes(String query);
  Future<List<Recipe>> getRecipesByCategory(String category);
  Future<List<Recipe>> getFavoriteRecipes();
  Future<void> toggleFavorite(String recipeId);
}
