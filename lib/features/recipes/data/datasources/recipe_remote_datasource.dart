import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/recipe_model.dart';
import '../../../../core/utils/logger.dart';

import '../../../../core/config/api_config.dart';

abstract class RecipeRemoteDataSource {
  Future<List<RecipeModel>> getRecipes();
  Future<RecipeModel> getRecipeById(String id);
  Future<List<RecipeModel>> searchRecipes(String query);
}

class RecipeRemoteDataSourceImpl implements RecipeRemoteDataSource {
  final http.Client _client;
  final String _baseUrl = ApiConfig.spoonacularBaseUrl;
  final String _apiKey = ApiConfig.spoonacularApiKey;

  RecipeRemoteDataSourceImpl({http.Client? client})
    : _client = client ?? http.Client();

  @override
  Future<List<RecipeModel>> getRecipes() async {
    try {
      final url = Uri.parse(
        '$_baseUrl/recipes/complexSearch?apiKey=$_apiKey&addRecipeInformation=true&fillIngredients=true&number=20',
      );
      AppLogger.info('Fetching recipes from Spoonacular...');
      final response = await _client.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data['results'] as List;
        return results.map((json) => RecipeModel.fromJson(json)).toList();
      } else {
        AppLogger.error(
          'Failed to load recipes: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to load recipes: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      AppLogger.error('Error fetching recipes from Spoonacular', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<RecipeModel> getRecipeById(String id) async {
    try {
      AppLogger.info('Fetching recipe detail: $id');
      final url = Uri.parse(
        '$_baseUrl/recipes/$id/information?apiKey=$_apiKey',
      );
      final response = await _client.get(url);

      if (response.statusCode == 200) {
        return RecipeModel.fromJson(json.decode(response.body));
      } else {
        AppLogger.error('Recipe not found: $id - ${response.statusCode}');
        throw Exception('Recipe not found: $id');
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'Error fetching recipe detail from Spoonacular',
        e,
        stackTrace,
      );
      rethrow;
    }
  }

  @override
  Future<List<RecipeModel>> searchRecipes(String query) async {
    try {
      AppLogger.info('Searching recipes: $query');
      final url = Uri.parse(
        '$_baseUrl/recipes/complexSearch?apiKey=$_apiKey&query=$query&addRecipeInformation=true&fillIngredients=true&number=20',
      );
      final response = await _client.get(url);

      if (response.statusCode == 200) {
        final Map<String, dynamic> data = json.decode(response.body);
        final List<dynamic> results = data['results'] as List;
        return results.map((json) => RecipeModel.fromJson(json)).toList();
      } else {
        AppLogger.error(
          'Failed to search recipes: ${response.statusCode} - ${response.body}',
        );
        throw Exception('Failed to search recipes: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      AppLogger.error(
        'Error searching recipes from Spoonacular',
        e,
        stackTrace,
      );
      rethrow;
    }
  }
}
