import '../../domain/entities/recipe.dart';

class RecipeModel {
  final String id;
  final String title;
  final String description;
  final String imageUrl;
  final List<String> ingredients;
  final List<String> instructions;
  final int prepTime;
  final int cookTime;
  final int servings;
  final String difficulty;
  final String category;
  final int calories;
  final List<String> tags;
  final double rating;
  final int reviewCount;

  const RecipeModel({
    required this.id,
    required this.title,
    required this.description,
    required this.imageUrl,
    required this.ingredients,
    required this.instructions,
    required this.prepTime,
    required this.cookTime,
    required this.servings,
    required this.difficulty,
    required this.category,
    required this.calories,
    required this.tags,
    this.rating = 0.0,
    this.reviewCount = 0,
  });

  /// Convert from JSON
  factory RecipeModel.fromJson(Map<String, dynamic> json) {
    // Helper to parse ingredients from Spoonacular's extendedIngredients
    List<String> parseIngredients() {
      if (json['ingredients'] != null) {
        return List<String>.from(json['ingredients'] as List);
      }
      if (json['extendedIngredients'] != null) {
        return (json['extendedIngredients'] as List)
            .map((i) => i['original'] as String)
            .toList();
      }
      return [];
    }

    // Helper to parse instructions from Spoonacular's analyzedInstructions
    List<String> parseInstructions() {
      if (json['instructions'] is List) {
        return List<String>.from(json['instructions'] as List);
      }
      if (json['instructions'] is String) {
        return [json['instructions'] as String];
      }
      if (json['analyzedInstructions'] != null &&
          (json['analyzedInstructions'] as List).isNotEmpty) {
        final steps = json['analyzedInstructions'][0]['steps'] as List;
        return steps.map((s) => s['step'] as String).toList();
      }
      return [];
    }

    return RecipeModel(
      id: json['id']?.toString() ?? '',
      title: json['title'] as String? ?? 'No Title',
      description:
          json['summary'] as String? ?? json['description'] as String? ?? '',
      imageUrl: json['image'] as String? ?? json['image_url'] as String? ?? '',
      ingredients: parseIngredients(),
      instructions: parseInstructions(),
      prepTime: json['prep_time'] as int? ?? 0,
      cookTime:
          json['readyInMinutes'] as int? ?? json['cook_time'] as int? ?? 0,
      servings: json['servings'] as int? ?? 0,
      difficulty: json['difficulty'] as String? ?? 'medium',
      category: (json['dishTypes'] as List?)?.isNotEmpty == true
          ? json['dishTypes'][0] as String
          : json['category'] as String? ?? 'general',
      calories: json['calories'] as int? ?? 0,
      tags: List<String>.from(json['diets'] ?? json['tags'] ?? []),
      rating:
          (json['rating'] as num?)?.toDouble() ??
          (json['spoonacularScore'] as num?)?.toDouble() ??
          0.0,
      reviewCount:
          json['review_count'] as int? ?? json['aggregateLikes'] as int? ?? 0,
    );
  }

  /// Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'description': description,
      'image_url': imageUrl,
      'ingredients': ingredients,
      'instructions': instructions,
      'prep_time': prepTime,
      'cook_time': cookTime,
      'servings': servings,
      'difficulty': difficulty,
      'category': category,
      'calories': calories,
      'tags': tags,
      'rating': rating,
      'review_count': reviewCount,
    };
  }

  /// Convert model to domain entity
  Recipe toEntity({bool isFavorite = false}) {
    return Recipe(
      id: id,
      title: title,
      description: description,
      imageUrl: imageUrl,
      ingredients: ingredients,
      instructions: instructions,
      prepTime: prepTime,
      cookTime: cookTime,
      servings: servings,
      difficulty: difficulty,
      category: category,
      calories: calories,
      tags: tags,
      rating: rating,
      reviewCount: reviewCount,
      isFavorite: isFavorite,
    );
  }

  /// Convert domain entity to model
  factory RecipeModel.fromEntity(Recipe recipe) {
    return RecipeModel(
      id: recipe.id,
      title: recipe.title,
      description: recipe.description,
      imageUrl: recipe.imageUrl,
      ingredients: recipe.ingredients,
      instructions: recipe.instructions,
      prepTime: recipe.prepTime,
      cookTime: recipe.cookTime,
      servings: recipe.servings,
      difficulty: recipe.difficulty,
      category: recipe.category,
      calories: recipe.calories,
      tags: recipe.tags,
      rating: recipe.rating,
      reviewCount: recipe.reviewCount,
    );
  }
}

/// Extension for list conversion
extension RecipeModelListX on List<RecipeModel> {
  List<Recipe> toEntities({List<String> favoriteIds = const []}) {
    return map(
      (model) => model.toEntity(isFavorite: favoriteIds.contains(model.id)),
    ).toList();
  }
}
