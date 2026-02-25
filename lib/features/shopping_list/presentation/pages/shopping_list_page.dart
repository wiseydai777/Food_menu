import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/recipes/presentation/providers/meal_plan_providers.dart';
import '../providers/shopping_list_providers.dart'; 
import '../../domain/entities/shopping_item.dart';
import '../../../../core/constants/app_constants.dart';

class ShoppingListPage extends ConsumerWidget {
  const ShoppingListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final shoppingState = ref.watch(shoppingListProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Shopping List'),
        actions: [
          // Items counter badge
          if (shoppingState.items.isNotEmpty)
            Center(
              child: Container(
                margin: const EdgeInsets.only(right: AppSizes.paddingS),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: AppSizes.paddingXS,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  '${shoppingState.uncheckedCount}/${shoppingState.items.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 12,
                  ),
                ),
              ),
            ),

          // More options menu
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) => _handleMenuAction(context, ref, value),
            itemBuilder: (context) => [
              const PopupMenuItem(
                value: 'generate',
                child: Row(
                  children: [
                    Icon(Icons.auto_awesome, color: AppColors.primary),
                    SizedBox(width: 8),
                    Text('Sync with Meal Plan'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'toggle_all',
                child: Row(
                  children: [
                    Icon(Icons.check_circle_outline),
                    SizedBox(width: 8),
                    Text('Check/Uncheck All'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'delete_checked',
                child: Row(
                  children: [
                    Icon(Icons.delete_sweep, color: AppColors.warning),
                    SizedBox(width: 8),
                    Text('Delete Checked'),
                  ],
                ),
              ),
              const PopupMenuItem(
                value: 'clear_all',
                child: Row(
                  children: [
                    Icon(Icons.delete_forever, color: AppColors.error),
                    SizedBox(width: 8),
                    Text('Clear All'),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
      body: shoppingState.isLoading
          ? const Center(child: CircularProgressIndicator())
          : shoppingState.items.isEmpty
              ? _buildEmptyState(context, ref)
              : _buildShoppingList(context, ref, shoppingState),

      // Add item FAB
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddItemDialog(context, ref),
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  // ---------------------------------------------------------------
  // EMPTY STATE
  // ---------------------------------------------------------------
  Widget _buildEmptyState(BuildContext context, WidgetRef ref) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.shopping_cart_outlined,
              size: 100,
              color: Colors.grey[300],
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              'Your shopping list is empty',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSizes.paddingS),
            Text(
              'Add items manually or sync\nwith your meal plan',
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: AppSizes.paddingL),

            // Sync with meal plan button
            ElevatedButton.icon(
              onPressed: () => _syncWithMealPlan(context, ref),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                minimumSize: const Size(200, 48),
              ),
              icon: const Icon(Icons.auto_awesome),
              label: const Text('Sync with Meal Plan'),
            ),

            const SizedBox(height: AppSizes.paddingM),

            // Add manually button
            OutlinedButton.icon(
              onPressed: () => _showAddItemDialog(context, ref),
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(200, 48),
              ),
              icon: const Icon(Icons.add),
              label: const Text('Add Item Manually'),
            ),
          ],
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // SHOPPING LIST
  // ---------------------------------------------------------------
  Widget _buildShoppingList(
    BuildContext context,
    WidgetRef ref,
    ShoppingListState shoppingState,
  ) {
    final groupedItems = shoppingState.groupedItems;
    final categories = groupedItems.keys.toList()..sort();

    return Column(
      children: [
        // Progress bar
        _buildProgressBar(context, shoppingState),

        // Sync banner
        _buildSyncBanner(context, ref),

        // Items list
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.only(
              bottom: AppSizes.paddingXL * 2,
            ),
            itemCount: categories.length,
            itemBuilder: (context, index) {
              final category = categories[index];
              final items = groupedItems[category]!;
              return _buildCategorySection(
                context,
                ref,
                category,
                items,
              );
            },
          ),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  // PROGRESS BAR
  // ---------------------------------------------------------------
  Widget _buildProgressBar(
    BuildContext context,
    ShoppingListState state,
  ) {
    final progress = state.items.isEmpty
        ? 0.0
        : state.checkedCount / state.items.length;

    return Container(
      padding: const EdgeInsets.all(AppSizes.paddingM),
      color: Colors.white,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                '${state.checkedCount} of ${state.items.length} items',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.textSecondary,
                    ),
              ),
              Text(
                '${(progress * 100).toInt()}%',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: AppColors.primary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ],
          ),
          const SizedBox(height: AppSizes.paddingS),
          ClipRRect(
            borderRadius: BorderRadius.circular(AppSizes.radiusS),
            child: LinearProgressIndicator(
              value: progress,
              backgroundColor: Colors.grey[200],
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.primary,
              ),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // SYNC BANNER
  // ---------------------------------------------------------------
  Widget _buildSyncBanner(BuildContext context, WidgetRef ref) {
    return Container(
      margin: const EdgeInsets.all(AppSizes.paddingM),
      padding: const EdgeInsets.all(AppSizes.paddingM),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary.withValues(alpha: 0.1),
            AppColors.secondary.withValues(alpha: 0.1),
          ],
        ),
        borderRadius: BorderRadius.circular(AppSizes.radiusM),
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.2),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.auto_awesome,
            color: AppColors.primary,
          ),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: Text(
              'Auto-syncs with your meal plan',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.primary,
                  ),
            ),
          ),
          TextButton(
            onPressed: () => _syncWithMealPlan(context, ref),
            child: const Text('Sync Now'),
          ),
        ],
      ),
    );
  }

  // ---------------------------------------------------------------
  // CATEGORY SECTION
  // ---------------------------------------------------------------
  Widget _buildCategorySection(
    BuildContext context,
    WidgetRef ref,
    String category,
    List<ShoppingItem> items,
  ) {
    final uncheckedItems =
        items.where((item) => !item.isChecked).toList();
    final checkedItems =
        items.where((item) => item.isChecked).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Category header
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSizes.paddingM,
            AppSizes.paddingM,
            AppSizes.paddingM,
            AppSizes.paddingS,
          ),
          child: Row(
            children: [
              Text(
                category,
                style: Theme.of(context).textTheme.titleSmall?.copyWith(
                      color: AppColors.textSecondary,
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(width: AppSizes.paddingS),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSizes.paddingS,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(AppSizes.radiusS),
                ),
                child: Text(
                  '${uncheckedItems.length}',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),

        // Unchecked items first
        ...uncheckedItems.map(
          (item) => _buildShoppingItem(context, ref, item),
        ),

        // Checked items after
        ...checkedItems.map(
          (item) => _buildShoppingItem(context, ref, item),
        ),
      ],
    );
  }

  // ---------------------------------------------------------------
  // SHOPPING ITEM
  // ---------------------------------------------------------------
  Widget _buildShoppingItem(
    BuildContext context,
    WidgetRef ref,
    ShoppingItem item,
  ) {
    return Dismissible(
      key: Key(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: AppSizes.paddingL),
        color: AppColors.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (direction) {
        ref.read(shoppingListProvider.notifier).deleteItem(item.id);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('${item.name} removed'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                ref
                    .read(shoppingListProvider.notifier)
                    .addItem(item.name, category: item.category);
              },
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.symmetric(
          horizontal: AppSizes.paddingM,
          vertical: 2,
        ),
        decoration: BoxDecoration(
          color: item.isChecked ? Colors.grey[50] : Colors.white,
          borderRadius: BorderRadius.circular(AppSizes.radiusS),
          border: Border.all(
            color: item.isChecked
                ? Colors.grey[200]!
                : AppColors.primary.withValues(alpha: 0.1),
          ),
        ),
        child: ListTile(
          dense: true,
          leading: GestureDetector(
            onTap: () {
              ref
                  .read(shoppingListProvider.notifier)
                  .toggleItem(item.id);
            },
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 24,
              height: 24,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: item.isChecked
                    ? AppColors.success
                    : Colors.transparent,
                border: Border.all(
                  color: item.isChecked
                      ? AppColors.success
                      : Colors.grey[400]!,
                  width: 2,
                ),
              ),
              child: item.isChecked
                  ? const Icon(
                      Icons.check,
                      size: 14,
                      color: Colors.white,
                    )
                  : null,
            ),
          ),
          title: Text(
            item.name,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  decoration: item.isChecked
                      ? TextDecoration.lineThrough
                      : null,
                  color: item.isChecked
                      ? AppColors.textSecondary
                      : AppColors.textPrimary,
                ),
          ),
          subtitle: item.recipeName != null
              ? Text(
                  'From: ${item.recipeName}',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                )
              : null,
          trailing: IconButton(
            icon: Icon(
              Icons.delete_outline,
              size: 18,
              color: Colors.grey[400],
            ),
            onPressed: () {
              ref
                  .read(shoppingListProvider.notifier)
                  .deleteItem(item.id);
            },
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // ADD ITEM DIALOG
  // ---------------------------------------------------------------
  void _showAddItemDialog(BuildContext context, WidgetRef ref) {
    final controller = TextEditingController();
    String selectedCategory = ' Other';

    final categories = [
      '🥦 Produce',
      ' Meat & Seafood',
      ' Dairy & Eggs',
      ' Grains & Pasta',
      ' Pantry & Spices',
      '🧊 Frozen',
      ' Other',
    ];

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => StatefulBuilder(
        builder: (context, setState) => Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom,
          ),
          child: Container(
            padding: const EdgeInsets.all(AppSizes.paddingL),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.vertical(
                top: Radius.circular(AppSizes.radiusXL),
              ),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.paddingM),
                Text(
                  'Add Item',
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSizes.paddingM),
                TextField(
                  controller: controller,
                  autofocus: true,
                  decoration: InputDecoration(
                    hintText: 'Item name...',
                    border: OutlineInputBorder(
                      borderRadius:
                          BorderRadius.circular(AppSizes.radiusM),
                    ),
                  ),
                ),
                const SizedBox(height: AppSizes.paddingM),
                Text(
                  'Category',
                  style: Theme.of(context).textTheme.titleSmall,
                ),
                const SizedBox(height: AppSizes.paddingS),
                SizedBox(
                  height: 40,
                  child: ListView.builder(
                    scrollDirection: Axis.horizontal,
                    itemCount: categories.length,
                    itemBuilder: (context, index) {
                      final cat = categories[index];
                      final isSelected = selectedCategory == cat;
                      return Padding(
                        padding: const EdgeInsets.only(
                          right: AppSizes.paddingS,
                        ),
                        child: FilterChip(
                          label: Text(
                            cat,
                            style: const TextStyle(fontSize: 11),
                          ),
                          selected: isSelected,
                          onSelected: (selected) {
                            setState(() {
                              selectedCategory = cat;
                            });
                          },
                          selectedColor:
                              AppColors.primary.withValues(alpha: 0.2),
                          checkmarkColor: AppColors.primary,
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
                ),
                const SizedBox(height: AppSizes.paddingL),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      if (controller.text.isNotEmpty) {
                        ref
                            .read(shoppingListProvider.notifier)
                            .addItem(
                              controller.text,
                              category: selectedCategory,
                            );
                        Navigator.pop(context);
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                      minimumSize: const Size(
                        double.infinity,
                        AppSizes.buttonHeightM,
                      ),
                    ),
                    child: const Text('Add to List'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ---------------------------------------------------------------
  // SYNC WITH MEAL PLAN
  // ---------------------------------------------------------------
  Future<void> _syncWithMealPlan(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final mealPlanState = ref.read(mealPlanProvider);

    if (mealPlanState.mealPlans.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No meals planned! Add meals to your meal plan first.'),
          backgroundColor: AppColors.warning,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Row(
          children: [
            SizedBox(
              width: 20,
              height: 20,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: Colors.white,
              ),
            ),
            SizedBox(width: 12),
            Text('Syncing with meal plan...'),
          ],
        ),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );

    await ref.read(shoppingListProvider.notifier).syncWithMealPlan();

    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            ' Synced ingredients from ${mealPlanState.mealPlans.length} meals!',
          ),
          backgroundColor: AppColors.success,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // ---------------------------------------------------------------
  // HANDLE MENU ACTIONS
  // ---------------------------------------------------------------
  void _handleMenuAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) {
    switch (action) {
      case 'generate':
        _syncWithMealPlan(context, ref);
        break;
      case 'toggle_all':
        ref.read(shoppingListProvider.notifier).toggleAll();
        break;
      case 'delete_checked':
        ref.read(shoppingListProvider.notifier).deleteCheckedItems();
        break;
      case 'clear_all':
        _showClearAllDialog(context, ref);
        break;
    }
  }

  // ---------------------------------------------------------------
  // CLEAR ALL DIALOG
  // ---------------------------------------------------------------
  void _showClearAllDialog(BuildContext context, WidgetRef ref) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Clear Shopping List'),
        content: const Text('Remove all items from shopping list?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              ref
                  .read(shoppingListProvider.notifier)
                  .clearShoppingList();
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
}