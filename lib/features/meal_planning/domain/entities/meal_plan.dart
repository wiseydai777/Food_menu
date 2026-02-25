/// Meal plan entity
/// Represents a single meal assigned to a day and meal slot
class MealPlan {
  final String id;
  final String recipeId;
  final String recipeTitle;
  final String recipeImageUrl;
  final int recipeCalories;
  final DateTime date;
  final MealSlot slot; // breakfast, lunch, dinner, snack

  const MealPlan({
    required this.id,
    required this.recipeId,
    required this.recipeTitle,
    required this.recipeImageUrl,
    required this.recipeCalories,
    required this.date,
    required this.slot,
  });

  /// Convert to JSON for local storage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'recipeId': recipeId,
      'recipeTitle': recipeTitle,
      'recipeImageUrl': recipeImageUrl,
      'recipeCalories': recipeCalories,
      'date': date.toIso8601String(),
      'slot': slot.name,
    };
  }

  /// Convert from JSON
  factory MealPlan.fromJson(Map<String, dynamic> json) {
    return MealPlan(
      id: json['id'] as String,
      recipeId: json['recipeId'] as String,
      recipeTitle: json['recipeTitle'] as String,
      recipeImageUrl: json['recipeImageUrl'] as String,
      recipeCalories: json['recipeCalories'] as int,
      date: DateTime.parse(json['date'] as String),
      slot: MealSlot.values.firstWhere(
        (s) => s.name == json['slot'],
        orElse: () => MealSlot.lunch,
      ),
    );
  }

  MealPlan copyWith({
    String? id,
    String? recipeId,
    String? recipeTitle,
    String? recipeImageUrl,
    int? recipeCalories,
    DateTime? date,
    MealSlot? slot,
  }) {
    return MealPlan(
      id: id ?? this.id,
      recipeId: recipeId ?? this.recipeId,
      recipeTitle: recipeTitle ?? this.recipeTitle,
      recipeImageUrl: recipeImageUrl ?? this.recipeImageUrl,
      recipeCalories: recipeCalories ?? this.recipeCalories,
      date: date ?? this.date,
      slot: slot ?? this.slot,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is MealPlan && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

/// Meal slot enum
enum MealSlot {
  breakfast,
  lunch,
  dinner,
  snack;

  String get displayName {
    switch (this) {
      case MealSlot.breakfast:
        return 'Breakfast';
      case MealSlot.lunch:
        return 'Lunch';
      case MealSlot.dinner:
        return 'Dinner';
      case MealSlot.snack:
        return 'Snack';
    }
  }

  String get emoji {
    switch (this) {
      case MealSlot.breakfast:
        return '🌅';
      case MealSlot.lunch:
        return '☀️';
      case MealSlot.dinner:
        return '🌙';
      case MealSlot.snack:
        return '🍎';
    }
  }
}