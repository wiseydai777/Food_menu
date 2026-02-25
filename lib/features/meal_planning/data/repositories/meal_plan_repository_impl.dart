import 'package:food_menu/features/meal_planning/domain/repositories/meal_plan_repository.dart';
import '../../domain/entities/meal_plan.dart';
import '../datasources/meal_plan_local_datasource.dart';
import '../../../../core/utils/logger.dart';

/// Meal plan repository implementation
class MealPlanRepositoryImpl implements MealPlanRepository {
  final MealPlanLocalDataSource localDataSource;

  const MealPlanRepositoryImpl({required this.localDataSource});

  @override
  Future<List<MealPlan>> getMealPlans() async {
    try {
      AppLogger.info(' Getting all meal plans...');
      return await localDataSource.getMealPlans();
    } catch (e, stackTrace) {
      AppLogger.error('Error getting meal plans', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<List<MealPlan>> getMealPlansForWeek(DateTime weekStart) async {
    try {
      AppLogger.info(' Getting meal plans for week: $weekStart');
      return await localDataSource.getMealPlansForWeek(weekStart);
    } catch (e, stackTrace) {
      AppLogger.error('Error getting week meal plans', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> saveMealPlan(MealPlan mealPlan) async {
    try {
      AppLogger.info('Saving meal plan: ${mealPlan.recipeTitle}');
      await localDataSource.saveMealPlan(mealPlan);
    } catch (e, stackTrace) {
      AppLogger.error('Error saving meal plan', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteMealPlan(String id) async {
    try {
      AppLogger.info('Deleting meal plan: $id');
      await localDataSource.deleteMealPlan(id);
    } catch (e, stackTrace) {
      AppLogger.error('Error deleting meal plan', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> deleteMealPlansForDay(DateTime date) async {
    try {
      AppLogger.info('Deleting meals for day: $date');
      await localDataSource.deleteMealPlansForDay(date);
    } catch (e, stackTrace) {
      AppLogger.error('Error deleting day meals', e, stackTrace);
      rethrow;
    }
  }

  @override
  Future<void> clearAllMealPlans() async {
    try {
      AppLogger.info('Clearing all meal plans...');
      await localDataSource.clearAllMealPlans();
    } catch (e, stackTrace) {
      AppLogger.error('Error clearing meal plans', e, stackTrace);
      rethrow;
    }
  }
}
