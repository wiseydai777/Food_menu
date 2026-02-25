import '../entities/meal_plan.dart';

/// Meal plan repository interface
/// Defines the contract for meal plan operations
abstract class MealPlanRepository {
  /// Get all meal plans
  Future<List<MealPlan>> getMealPlans();

  /// Get meal plans for a specific week
  Future<List<MealPlan>> getMealPlansForWeek(DateTime weekStart);

  /// Save a meal plan
  Future<void> saveMealPlan(MealPlan mealPlan);

  /// Delete a meal plan
  Future<void> deleteMealPlan(String id);

  /// Delete all meals for a day
  Future<void> deleteMealPlansForDay(DateTime date);

  /// Clear all meal plans
  Future<void> clearAllMealPlans();
}
