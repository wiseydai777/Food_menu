import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../providers/recipe_providers.dart';
import '../../../../core/constants/app_constants.dart';

/// Category filter chips
/// Horizontal scrollable list of category chips
class CategoryFilterChips extends ConsumerWidget {
  const CategoryFilterChips({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final categories = ref.watch(categoriesProvider);
    final selectedCategory = ref.watch(selectedCategoryProvider);

    return SizedBox(
      height: 50,
      child: ListView.builder(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSizes.paddingM),
        itemCount: categories.length + 1, // +1 for "All" chip
        itemBuilder: (context, index) {
          // First chip is "All"
          if (index == 0) {
            return _buildChip(
              context,
              ref,
              label: 'All',
              category: null,
              isSelected: selectedCategory == null,
            );
          }

          // Other chips are categories
          final category = categories[index - 1];
          return _buildChip(
            context,
            ref,
            label: _capitalize(category),
            category: category,
            isSelected: selectedCategory == category,
          );
        },
      ),
    );
  }

  /// Build a single filter chip
  Widget _buildChip(
    BuildContext context,
    WidgetRef ref, {
    required String label,
    required String? category,
    required bool isSelected,
  }) {
    return Padding(
      padding: const EdgeInsets.only(right: AppSizes.paddingS),
      child: FilterChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (selected) {
          // Update selected category
          ref.read(selectedCategoryProvider.notifier).state = category;
        },
        backgroundColor: Colors.white,
        selectedColor: AppColors.primary.withValues(alpha:0.2),
        checkmarkColor: AppColors.primary,
        labelStyle: TextStyle(
          color: isSelected ? AppColors.primary : AppColors.textSecondary,
          fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
        ),
        side: BorderSide(
          color: isSelected ? AppColors.primary : Colors.grey[300]!,
          width: isSelected ? 2 : 1,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppSizes.radiusM),
        ),
      ),
    );
  }

  /// Capitalize first letter
  String _capitalize(String text) {
    if (text.isEmpty) return text;
    return text[0].toUpperCase() + text.substring(1);
  }
}