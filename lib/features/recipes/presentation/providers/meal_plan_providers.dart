import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/meal_planning/data/datasources/meal_plan_local_datasource.dart';
import 'package:food_menu/features/meal_planning/data/repositories/meal_plan_repository_impl.dart';
import 'package:food_menu/features/meal_planning/domain/entities/meal_plan.dart';
import 'package:food_menu/features/meal_planning/domain/repositories/meal_plan_repository.dart';
import 'package:uuid/uuid.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../../core/utils/logger.dart';

// ============================================================================
// DATA SOURCE & REPOSITORY PROVIDERS
// ============================================================================

final mealPlanLocalDataSourceProvider = Provider<MealPlanLocalDataSource>((
  ref,
) {
  return MealPlanLocalDataSource();
});

final mealPlanRepositoryProvider = Provider<MealPlanRepository>((ref) {
  return MealPlanRepositoryImpl(
    localDataSource: ref.watch(mealPlanLocalDataSourceProvider),
  );
});

// ============================================================================
// WEEK NAVIGATION PROVIDER
// ============================================================================

/// Returns the start of the current week (Monday)
DateTime _getWeekStart(DateTime date) {
  final monday = date.subtract(Duration(days: date.weekday - 1));
  return DateTime(monday.year, monday.month, monday.day);
}

/// Currently selected week start
final selectedWeekProvider = StateProvider<DateTime>((ref) {
  return _getWeekStart(DateTime.now());
});

// ============================================================================
// MEAL PLAN STATE
// ============================================================================

class MealPlanState {
  final List<MealPlan> mealPlans;
  final bool isLoading;
  final String? error;

  const MealPlanState({
    this.mealPlans = const [],
    this.isLoading = false,
    this.error,
  });

  MealPlanState copyWith({
    List<MealPlan>? mealPlans,
    bool? isLoading,
    String? error,
  }) {
    return MealPlanState(
      mealPlans: mealPlans ?? this.mealPlans,
      isLoading: isLoading ?? this.isLoading,
      error: error,
    );
  }

  /// Get meals for a specific day and slot
  List<MealPlan> getMealsForDayAndSlot(DateTime date, MealSlot slot) {
    return mealPlans.where((meal) {
      return meal.date.year == date.year &&
          meal.date.month == date.month &&
          meal.date.day == date.day &&
          meal.slot == slot;
    }).toList();
  }

  /// Get all meals for a specific day
  List<MealPlan> getMealsForDay(DateTime date) {
    return mealPlans.where((meal) {
      return meal.date.year == date.year &&
          meal.date.month == date.month &&
          meal.date.day == date.day;
    }).toList();
  }

  /// Get total calories for a day
  int getTotalCaloriesForDay(DateTime date) {
    return getMealsForDay(
      date,
    ).fold(0, (sum, meal) => sum + meal.recipeCalories);
  }
}

// ============================================================================
// MEAL PLAN NOTIFIER
// ============================================================================

class MealPlanNotifier extends StateNotifier<MealPlanState> {
  final MealPlanRepository repository;
  final _uuid = const Uuid();

  MealPlanNotifier(this.repository) : super(const MealPlanState()) {
    loadMealPlans();
  }

  /// Load all meal plans
  Future<void> loadMealPlans() async {
    AppLogger.info(' Loading meal plans...');
    state = state.copyWith(isLoading: true, error: null);

    try {
      final mealPlans = await repository.getMealPlans();
      state = state.copyWith(mealPlans: mealPlans, isLoading: false);
      AppLogger.info(' Loaded ${mealPlans.length} meal plans');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to load meal plans', e, stackTrace);
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to load meal plans',
      );
    }
  }

  /// Add a recipe to a specific day and slot
  Future<void> addMeal({
    required Recipe recipe,
    required DateTime date,
    required MealSlot slot,
  }) async {
    try {
      final mealPlan = MealPlan(
        id: _uuid.v4(),
        recipeId: recipe.id,
        recipeTitle: recipe.title,
        recipeImageUrl: recipe.imageUrl,
        recipeCalories: recipe.calories,
        date: date,
        slot: slot,
      );

      await repository.saveMealPlan(mealPlan);

      // Update local state
      state = state.copyWith(mealPlans: [...state.mealPlans, mealPlan]);

      AppLogger.info(' Added meal: ${recipe.title}');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to add meal', e, stackTrace);
    }
  }

  /// Remove a meal plan
  Future<void> removeMeal(String mealPlanId) async {
    try {
      await repository.deleteMealPlan(mealPlanId);

      // Update local state
      state = state.copyWith(
        mealPlans: state.mealPlans
            .where((meal) => meal.id != mealPlanId)
            .toList(),
      );

      AppLogger.info(' Removed meal: $mealPlanId');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to remove meal', e, stackTrace);
    }
  }

  /// Move a meal to a different day/slot (drag and drop)
  Future<void> moveMeal({
    required String mealPlanId,
    required DateTime newDate,
    required MealSlot newSlot,
  }) async {
    try {
      // Find existing meal
      final existingMeal = state.mealPlans.firstWhere(
        (meal) => meal.id == mealPlanId,
      );

      // Create updated meal
      final updatedMeal = existingMeal.copyWith(date: newDate, slot: newSlot);

      // Save to repository
      await repository.saveMealPlan(updatedMeal);

      // Update local state
      final updatedMeals = state.mealPlans.map((meal) {
        return meal.id == mealPlanId ? updatedMeal : meal;
      }).toList();

      state = state.copyWith(mealPlans: updatedMeals);

      AppLogger.info(
        ' Moved meal ${existingMeal.recipeTitle} to $newDate $newSlot',
      );
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to move meal', e, stackTrace);
    }
  }

  /// Clear all meals for a day
  Future<void> clearDay(DateTime date) async {
    try {
      await repository.deleteMealPlansForDay(date);

      state = state.copyWith(
        mealPlans: state.mealPlans.where((meal) {
          return !(meal.date.year == date.year &&
              meal.date.month == date.month &&
              meal.date.day == date.day);
        }).toList(),
      );

      AppLogger.info(' Cleared meals for day: $date');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to clear day', e, stackTrace);
    }
  }

  /// Clear all meal plans
  Future<void> clearAllMeals() async {
    try {
      await repository.clearAllMealPlans();
      state = state.copyWith(mealPlans: []);
      AppLogger.info(' Cleared all meal plans');
    } catch (e, stackTrace) {
      AppLogger.error(' Failed to clear all meals', e, stackTrace);
    }
  }
}

// ============================================================================
// PROVIDERS
// ============================================================================

final mealPlanProvider = StateNotifierProvider<MealPlanNotifier, MealPlanState>(
  (ref) {
    final repository = ref.watch(mealPlanRepositoryProvider);
    return MealPlanNotifier(repository);
  },
);

/// Get days of currently selected week
final weekDaysProvider = Provider<List<DateTime>>((ref) {
  final weekStart = ref.watch(selectedWeekProvider);
  return List.generate(7, (index) => weekStart.add(Duration(days: index)));
});

/// Total calories for the week
final weeklyCaloriesProvider = Provider<int>((ref) {
  final mealPlanState = ref.watch(mealPlanProvider);
  final weekDays = ref.watch(weekDaysProvider);

  return weekDays.fold(0, (total, day) {
    return total + mealPlanState.getTotalCaloriesForDay(day);
  });
});
