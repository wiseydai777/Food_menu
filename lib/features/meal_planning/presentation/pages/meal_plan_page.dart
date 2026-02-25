import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:food_menu/features/recipes/presentation/providers/meal_plan_providers.dart';
import '../../domain/entities/meal_plan.dart';
import '../../../recipes/presentation/providers/recipe_providers.dart';
import '../../../recipes/domain/entities/recipe.dart';
import '../../../../core/constants/app_constants.dart';

/// Meal Plan Page
/// Weekly calendar with drag-and-drop recipe planning
class MealPlanPage extends ConsumerWidget {
  const MealPlanPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final weekDays = ref.watch(weekDaysProvider);
    final selectedWeek = ref.watch(selectedWeekProvider);
    final mealPlanState = ref.watch(mealPlanProvider);
    final weeklyCalories = ref.watch(weeklyCaloriesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Plan'),
        actions: [
          // Weekly calories
          Center(
            child: Padding(
              padding: const EdgeInsets.only(right: AppSizes.paddingS),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: AppSizes.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  '🔥 $weeklyCalories cal/week',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),

          // Clear all button
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _showClearAllDialog(context, ref),
          ),
        ],
      ),
      body: Column(
        children: [
          // Week Navigation
          _buildWeekNavigation(context, ref, selectedWeek),

          const Divider(height: 1),

          // Calendar Grid
          Expanded(
            child: mealPlanState.isLoading
                ? const Center(child: CircularProgressIndicator())
                : _buildCalendarGrid(context, ref, weekDays),
          ),
        ],
      ),

      // Add Recipe FAB
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddMealDialog(context, ref, weekDays[0]),
        backgroundColor: AppColors.primary,
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          'Add Meal',
          style: TextStyle(color: Colors.white),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // WEEK NAVIGATION
  // ---------------------------------------------------------------
  Widget _buildWeekNavigation(
    BuildContext context,
    WidgetRef ref,
    DateTime selectedWeek,
  ) {
    final now = DateTime.now();
    final isCurrentWeek = selectedWeek.year == now.year &&
        selectedWeek.month == now.month &&
        selectedWeek.day <= now.day &&
        selectedWeek.day + 7 > now.day;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingS,
      ),
      color: Colors.white,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          // Previous week
          IconButton(
            icon: const Icon(Icons.chevron_left),
            onPressed: () {
              ref.read(selectedWeekProvider.notifier).state =
                  selectedWeek.subtract(const Duration(days: 7));
            },
          ),

          // Week label
          Column(
            children: [
              Text(
                isCurrentWeek ? 'This Week' : _formatWeekRange(selectedWeek),
                style: Theme.of(context).textTheme.titleMedium,
              ),
              if (isCurrentWeek)
                Text(
                  _formatWeekRange(selectedWeek),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
            ],
          ),

          // Next week
          IconButton(
            icon: const Icon(Icons.chevron_right),
            onPressed: () {
              ref.read(selectedWeekProvider.notifier).state =
                  selectedWeek.add(const Duration(days: 7));
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // CALENDAR GRID
  // ---------------------------------------------------------------
  Widget _buildCalendarGrid(
    BuildContext context,
    WidgetRef ref,
    List<DateTime> weekDays,
  ) {
    return ListView.builder(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      itemCount: weekDays.length,
      itemBuilder: (context, index) {
        final day = weekDays[index];
        return _buildDayCard(context, ref, day);
      },
    );
  }

  // ---------------------------------------------------------------
  // DAY CARD
  // ---------------------------------------------------------------
  Widget _buildDayCard(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
  ) {
    final mealPlanState = ref.watch(mealPlanProvider);
    mealPlanState.getMealsForDay(day);
    final totalCalories = mealPlanState.getTotalCaloriesForDay(day);
    final isToday = _isToday(day);

    return Container(
      margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: isToday ? AppColors.primary : Colors.transparent,
          width: isToday ? 2 : 0,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Day Header
          _buildDayHeader(context, ref, day, totalCalories, isToday),

          const Divider(height: 1),

          // Meal Slots
          ...MealSlot.values.map(
            (slot) => _buildMealSlot(context, ref, day, slot),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // DAY HEADER
  // ---------------------------------------------------------------
  Widget _buildDayHeader(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
    int totalCalories,
    bool isToday,
  ) {
    return Padding(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      child: Row(
        children: [
          // Day circle
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: isToday ? AppColors.primary : AppColors.scaffoldBackground,
              shape: BoxShape.circle,
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _getDayName(day),
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                    color: isToday ? Colors.white : AppColors.textSecondary,
                  ),
                ),
                Text(
                  '${day.day}',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: isToday ? Colors.white : AppColors.textPrimary,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(width: AppSizes.paddingM),

          // Day info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getFullDayName(day),
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                if (totalCalories > 0)
                  Text(
                    '🔥 $totalCalories calories',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                  ),
              ],
            ),
          ),

          // Clear day button
          if (ref.watch(mealPlanProvider).getMealsForDay(day).isNotEmpty)
            IconButton(
              icon: const Icon(
                Icons.delete_outline,
                size: 20,
                color: AppColors.textSecondary,
              ),
              onPressed: () => _showClearDayDialog(context, ref, day),
            ),

          // Add meal button
          IconButton(
            icon: const Icon(
              Icons.add_circle_outline,
              color: AppColors.primary,
            ),
            onPressed: () => _showAddMealDialog(context, ref, day),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // MEAL SLOT
  // ---------------------------------------------------------------
  Widget _buildMealSlot(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
    MealSlot slot,
  ) {
    final mealPlanState = ref.watch(mealPlanProvider);
    final slotMeals = mealPlanState.getMealsForDayAndSlot(day, slot);

    return DragTarget<Map<String, dynamic>>(
      onAcceptWithDetails: (details) {
        final data = details.data;
        ref.read(mealPlanProvider.notifier).moveMeal(
              mealPlanId: data['mealPlanId'] as String,
              newDate: day,
              newSlot: slot,
            );
      },
      builder: (context, candidateData, rejectedData) {
        final isDragOver = candidateData.isNotEmpty;

        return AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          decoration: BoxDecoration(
            color: isDragOver
                ? AppColors.primary.withValues(alpha: 0.05)
                : Colors.transparent,
            border: isDragOver
                ? Border.all(
                    color: AppColors.primary.withValues(alpha: 0.3),
                  )
                : null,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Slot Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
                child: Row(
                  children: [
                    Text(slot.emoji),
                    const SizedBox(width: AppSizes.paddingS),
                    Text(
                      slot.displayName,
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                            color: AppColors.textSecondary,
                            fontWeight: FontWeight.w600,
                          ),
                    ),
                  ],
                ),
              ),

              // Meal Items
              if (slotMeals.isEmpty)
                _buildEmptySlot(context, ref, day, slot)
              else
                ...slotMeals.map(
                  (meal) => _buildMealItem(context, ref, meal),
                ),

              const SizedBox(height: AppSizes.paddingS),
            ],
          ),
        );
      },
    );
  }

  // ---------------------------------------------------------------
  // EMPTY SLOT
  // ---------------------------------------------------------------
  Widget _buildEmptySlot(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
    MealSlot slot,
  ) {
    return GestureDetector(
      onTap: () => _showAddMealDialog(context, ref, day, slot: slot),
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingM,
          vertical: AppSizes.paddingXS,
        ),
        padding: const EdgeInsets.all(AppSizes.paddingM),
        decoration: BoxDecoration(
          color: AppColors.scaffoldBackground,
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
          border: Border.all(
            color: Colors.grey[300]!,
            style: BorderStyle.solid,
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add,
              size: 16,
              color: Colors.grey[400],
            ),
            const SizedBox(width: AppSizes.paddingS),
            Text(
              'Add ${slot.displayName}',
              style: TextStyle(
                color: Colors.grey[400],
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // MEAL ITEM (Draggable)
  // ---------------------------------------------------------------
  Widget _buildMealItem(
    BuildContext context,
    WidgetRef ref,
    MealPlan meal,
  ) {
    return Draggable<Map<String, dynamic>>(
      data: {
        'mealPlanId': meal.id,
        'recipeId': meal.recipeId,
      },
      feedback: Material(
        elevation: 8,
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: Container(
          width: 200,
          padding: const EdgeInsets.all(AppSizes.paddingS),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
          ),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
                child: CachedNetworkImage(
                  imageUrl: meal.recipeImageUrl,
                  width: 40,
                  height: 40,
                  fit: BoxFit.cover,
                  errorWidget: (c, u, e) => Container(
                    width: 40,
                    height: 40,
                    color: Colors.grey[300],
                    child: const Icon(Icons.restaurant, size: 20),
                  ),
                ),
              ),
              const SizedBox(width: AppSizes.paddingS),
              Expanded(
                child: Text(
                  meal.recipeTitle,
                  style: const TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
      childWhenDragging: Opacity(
        opacity: 0.3,
        child: _buildMealItemContent(context, ref, meal),
      ),
      child: _buildMealItemContent(context, ref, meal),
    );
  }

  // ---------------------------------------------------------------
  // MEAL ITEM CONTENT
  // ---------------------------------------------------------------
  Widget _buildMealItemContent(
    BuildContext context,
    WidgetRef ref,
    MealPlan meal,
  ) {
    return Container(
      margin: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingM,
        vertical: AppSizes.paddingXS,
      ),
      padding: const EdgeInsets.all(AppSizes.paddingS),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          // Recipe image
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
            child: CachedNetworkImage(
              imageUrl: meal.recipeImageUrl,
              width: 48,
              height: 48,
              fit: BoxFit.cover,
              errorWidget: (c, u, e) => Container(
                width: 48,
                height: 48,
                color: Colors.grey[300],
                child: const Icon(Icons.restaurant),
              ),
            ),
          ),

          const SizedBox(width: AppSizes.paddingS),

          // Recipe info
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  meal.recipeTitle,
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  '🔥 ${meal.recipeCalories} cal',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                ),
              ],
            ),
          ),

          // Drag handle
          const Icon(
            Icons.drag_handle,
            color: AppColors.textSecondary,
            size: 20,
          ),

          // Delete button
          IconButton(
            padding: EdgeInsets.zero,
            constraints: const BoxConstraints(),
            icon: const Icon(
              Icons.close,
              size: 18,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              ref.read(mealPlanProvider.notifier).removeMeal(meal.id);
            },
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // ADD MEAL DIALOG
  // ---------------------------------------------------------------
  void _showAddMealDialog(
    BuildContext context,
    WidgetRef ref,
    DateTime day, {
    MealSlot? slot,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _AddMealSheet(
        selectedDay: day,
        preselectedSlot: slot,
      ),
    );
  }

  // ---------------------------------------------------------------
  // CLEAR DAY DIALOG
  // ---------------------------------------------------------------
  void _showClearDayDialog(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Day'),
        content: Text(
          'Remove all meals for ${_getFullDayName(day)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(mealPlanProvider.notifier).clearDay(day);
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // CLEAR ALL DIALOG
  // ---------------------------------------------------------------
  void _showClearAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear All Meals'),
        content: const Text(
          'Remove all meals from the entire week?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref.read(mealPlanProvider.notifier).clearAllMeals();
              Navigator.pop(context);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.error,
            ),
            child: const Text('Clear All'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // HELPERS
  // ---------------------------------------------------------------
  bool _isToday(DateTime date) {
    final now = DateTime.now();
    return date.year == now.year &&
        date.month == now.month &&
        date.day == now.day;
  }

  String _getDayName(DateTime date) {
    const days = ['MON', 'TUE', 'WED', 'THU', 'FRI', 'SAT', 'SUN'];
    return days[date.weekday - 1];
  }

  String _getFullDayName(DateTime date) {
    const days = [
      'Monday', 'Tuesday', 'Wednesday',
      'Thursday', 'Friday', 'Saturday', 'Sunday',
    ];
    return days[date.weekday - 1];
  }

  String _formatWeekRange(DateTime weekStart) {
    final weekEnd = weekStart.add(const Duration(days: 6));
    const months = [
      'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
      'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
    ];
    return '${weekStart.day} ${months[weekStart.month - 1]} '
        '- ${weekEnd.day} ${months[weekEnd.month - 1]}';
  }
}

// ============================================================================
// ADD MEAL BOTTOM SHEET
// ============================================================================
class _AddMealSheet extends ConsumerStatefulWidget {
  final DateTime selectedDay;
  final MealSlot? preselectedSlot;

  const _AddMealSheet({
    required this.selectedDay,
    this.preselectedSlot,
  });

  @override
  ConsumerState<_AddMealSheet> createState() => _AddMealSheetState();
}

class _AddMealSheetState extends ConsumerState<_AddMealSheet> {
  MealSlot _selectedSlot = MealSlot.lunch;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    if (widget.preselectedSlot != null) {
      _selectedSlot = widget.preselectedSlot!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final recipeListState = ref.watch(recipeListProvider);

    // Filter recipes by search
    final recipes = recipeListState.recipes.where((recipe) {
      if (_searchQuery.isEmpty) return true;
      return recipe.title
          .toLowerCase()
          .contains(_searchQuery.toLowerCase());
    }).toList();

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppSizes.radiusXL),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Handle
          Center(
            child: Container(
              margin: const EdgeInsets.only(top: AppSizes.paddingM),
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.grey[300],
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          // Title
          Padding(
            padding: const EdgeInsets.all(AppSizes.paddingM),
            child: Text(
              'Add Meal',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ),

          // Slot selector
          _buildSlotSelector(),

          const SizedBox(height: AppSizes.paddingS),

          // Search bar
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSizes.paddingM,
            ),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search recipes...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(AppSizes.radiusM),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingM,
                  vertical: AppSizes.paddingS,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  _searchQuery = value;
                });
              },
            ),
          ),

          const SizedBox(height: AppSizes.paddingS),

          // Recipe list
          Expanded(
            child: recipes.isEmpty
                ? const Center(child: Text('No recipes found'))
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppSizes.paddingM,
                    ),
                    itemCount: recipes.length,
                    itemBuilder: (context, index) {
                      return _buildRecipeItem(context, recipes[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }

  // Slot selector chips
  Widget _buildSlotSelector() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingM,
        ),
        itemCount: MealSlot.values.length,
        itemBuilder: (context, index) {
          final slot = MealSlot.values[index];
          final isSelected = _selectedSlot == slot;
          return Padding(
            padding: const EdgeInsets.only(right: AppSizes.paddingS),
            child: FilterChip(
              label: Text('${slot.emoji} ${slot.displayName}'),
              selected: isSelected,
              onSelected: (selected) {
                setState(() {
                  _selectedSlot = slot;
                });
              },
              selectedColor: AppColors.primary.withValues(alpha: 0.2),
              checkmarkColor: AppColors.primary,
              labelStyle: TextStyle(
                color: isSelected
                    ? AppColors.primary
                    : AppColors.textSecondary,
                fontWeight: isSelected
                    ? FontWeight.bold
                    : FontWeight.normal,
              ),
              side: BorderSide(
                color: isSelected
                    ? AppColors.primary
                    : Colors.grey[300]!,
              ),
              shape: const StadiumBorder(),
            ),
          );
        },
      ),
    );
  }

  // Recipe item in bottom sheet
  Widget _buildRecipeItem(BuildContext context, Recipe recipe) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(
        vertical: AppSizes.paddingXS,
      ),
      leading: ClipRRect(
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
        child: CachedNetworkImage(
          imageUrl: recipe.imageUrl,
          width: 56,
          height: 56,
          fit: BoxFit.cover,
          errorWidget: (c, u, e) => Container(
            width: 56,
            height: 56,
            color: Colors.grey[300],
            child: const Icon(Icons.restaurant),
          ),
        ),
      ),
      title: Text(
        recipe.title,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
      ),
      subtitle: Text(
        '🔥 ${recipe.calories} cal  ⏱ ${recipe.totalTime} min',
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AppColors.textSecondary,
            ),
      ),
      trailing: ElevatedButton(
        onPressed: () {
          ref.read(mealPlanProvider.notifier).addMeal(
                recipe: recipe,
                date: widget.selectedDay,
                slot: _selectedSlot,
              );
          Navigator.pop(context);

          // Show success snackbar
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${recipe.title} added to ${_selectedSlot.displayName}!',
              ),
              backgroundColor: AppColors.success,
              behavior: SnackBarBehavior.floating,
              duration: const Duration(seconds: 2),
            ),
          );
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(60, 36),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSizes.paddingM,
          ),
        ),
        child: const Text('Add'),
      ),
    );
  }
}