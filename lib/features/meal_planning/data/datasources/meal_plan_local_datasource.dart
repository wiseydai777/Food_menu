import 'dart:convert';
import 'package:hive/hive.dart';
import '../../domain/entities/meal_plan.dart';
import '../../../../core/utils/logger.dart';

/// Local data source for meal plans
/// Stores and retrieves meal plans using Hive
class MealPlanLocalDataSource {
  static const String _boxName = 'meal_plans';

  /// Get all meal plans
  Future<List<MealPlan>> getMealPlans() async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      return box.values
          .map(
            (json) =>
                MealPlan.fromJson(jsonDecode(json) as Map<String, dynamic>),
          )
          .toList();
    } catch (e) {
      AppLogger.error(' Error getting meal plans', e);
      return [];
    }
  }

  /// Get meal plans for a specific week
  Future<List<MealPlan>> getMealPlansForWeek(DateTime weekStart) async {
    try {
      final allMealPlans = await getMealPlans();
      final weekEnd = weekStart.add(const Duration(days: 7));

      return allMealPlans.where((meal) {
        return meal.date.isAfter(weekStart.subtract(const Duration(days: 1))) &&
            meal.date.isBefore(weekEnd);
      }).toList();
    } catch (e) {
      AppLogger.error(' Error getting meal plans for week', e);
      return [];
    }
  }

  /// Save a meal plan
  Future<void> saveMealPlan(MealPlan mealPlan) async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      await box.put(mealPlan.id, jsonEncode(mealPlan.toJson()));
      AppLogger.info(' Saved meal plan: ${mealPlan.id}');
    } catch (e) {
      AppLogger.error(' Error saving meal plan', e);
      rethrow;
    }
  }

  /// Delete a meal plan
  Future<void> deleteMealPlan(String id) async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      await box.delete(id);
      AppLogger.info(' Deleted meal plan: $id');
    } catch (e) {
      AppLogger.error(' Error deleting meal plan', e);
      rethrow;
    }
  }

  /// Delete all meal plans for a specific day
  Future<void> deleteMealPlansForDay(DateTime date) async {
    try {
      final allMealPlans = await getMealPlans();
      final toDelete = allMealPlans.where(
        (meal) =>
            meal.date.year == date.year &&
            meal.date.month == date.month &&
            meal.date.day == date.day,
      );

      final box = await Hive.openBox<String>(_boxName);
      for (final meal in toDelete) {
        await box.delete(meal.id);
      }
      AppLogger.info(' Deleted meals for day: $date');
    } catch (e) {
      AppLogger.error(' Error deleting meals for day', e);
      rethrow;
    }
  }

  /// Clear all meal plans
  Future<void> clearAllMealPlans() async {
    try {
      final box = await Hive.openBox<String>(_boxName);
      await box.clear();
      AppLogger.info(' Cleared all meal plans');
    } catch (e) {
      AppLogger.error(' Error clearing meal plans', e);
      rethrow;
    }
  }
}
