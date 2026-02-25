import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/recipe_providers.dart';
import '../../../../core/constants/app_constants.dart';

/// Recipe Detail Page
/// Shows complete recipe information with hero animation
class RecipeDetailPage extends ConsumerWidget {
  final String recipeId;

  const RecipeDetailPage({
    required this.recipeId,
    super.key,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeAsync = ref.watch(recipeDetailProvider(recipeId));

    return Scaffold(
      body: recipeAsync.when(
        data: (recipe) => CustomScrollView(
          slivers: [
            // App Bar with Image
            SliverAppBar(
              expandedHeight: 300,
              pinned: true,
              flexibleSpace: FlexibleSpaceBar(
                title: Text(
                  recipe.title,
                  style: const TextStyle(
                    shadows: [
                      Shadow(
                        color: Colors.black54,
                        blurRadius: 10,
                      ),
                    ],
                  ),
                ),
                background: Hero(
                  tag: 'recipe-${recipe.id}',
                  child: CachedNetworkImage(
                    imageUrl: recipe.imageUrl,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
              actions: [
                // Favorite Button
                IconButton(
                  icon: Icon(
                    recipe.isFavorite
                        ? Icons.favorite
                        : Icons.favorite_border,
                    color: recipe.isFavorite ? AppColors.error : null,
                  ),
                  onPressed: () {
                    ref
                        .read(recipeListProvider.notifier)
                        .toggleFavorite(recipe.id);
                  },
                ),
                IconButton(
                  icon: const Icon(Icons.share),
                  onPressed: () {
                  },
                ),
              ],
            ),

            // Content
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Description
                    Text(
                      recipe.description,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),

                    const SizedBox(height: AppSizes.paddingL),

                    // Stats
                    _buildStatsSection(context, recipe),

                    const SizedBox(height: AppSizes.paddingL),

                    // Ingredients
                    _buildSection(
                      context,
                      title: AppStrings.ingredients,
                      icon: Icons.shopping_cart,
                      children: recipe.ingredients
                          .map((ingredient) => _buildIngredientItem(
                                context,
                                ingredient,
                              ))
                          .toList(),
                    ),

                    const SizedBox(height: AppSizes.paddingL),

                    // Instructions
                    _buildSection(
                      context,
                      title: AppStrings.instructions,
                      icon: Icons.format_list_numbered,
                      children: recipe.instructions
                          .asMap()
                          .entries
                          .map((entry) => _buildInstructionItem(
                                context,
                                step: entry.key + 1,
                                instruction: entry.value,
                              ))
                          .toList(),
                    ),

                    const SizedBox(height: AppSizes.paddingXL),
                  ],
                ),
              ),
            ),
          ],
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.error_outline, size: 60),
              const SizedBox(height: 16),
              Text('Error: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(recipeDetailProvider(recipeId));
                },
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Build stats section (time, servings, calories, difficulty)
  Widget _buildStatsSection(BuildContext context, recipe) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceAround,
      children: [
        _buildStatItem(
          context,
          icon: Icons.timer,
          label: 'Time',
          value: '${recipe.totalTime} min',
        ),
        _buildStatItem(
          context,
          icon: Icons.restaurant_menu,
          label: 'Servings',
          value: '${recipe.servings}',
        ),
        _buildStatItem(
          context,
          icon: Icons.local_fire_department,
          label: 'Calories',
          value: '${recipe.calories}',
        ),
        _buildStatItem(
          context,
          icon: Icons.signal_cellular_alt,
          label: 'Difficulty',
          value: recipe.difficulty,
        ),
      ],
    );
  }

  /// Build single stat item
  Widget _buildStatItem(
    BuildContext context, {
    required IconData icon,
    required String label,
    required String value,
  }) {
    return Column(
      children: [
        Icon(icon, color: AppColors.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: AppColors.textSecondary,
              ),
        ),
      ],
    );
  }

  /// Build a section (Ingredients or Instructions)
  Widget _buildSection(
    BuildContext context, {
    required String title,
    required IconData icon,
    required List<Widget> children,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: AppColors.primary),
            const SizedBox(width: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall,
            ),
          ],
        ),
        const SizedBox(height: AppSizes.paddingM),
        ...children,
      ],
    );
  }

  /// Build ingredient item
  Widget _buildIngredientItem(BuildContext context, String ingredient) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingS),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle,
            size: 20,
            color: AppColors.success,
          ),
          const SizedBox(width: AppSizes.paddingS),
          Expanded(
            child: Text(
              ingredient,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  /// Build instruction item
  Widget _buildInstructionItem(
    BuildContext context, {
    required int step,
    required String instruction,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSizes.paddingM),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(
            radius: 16,
            backgroundColor: AppColors.primary,
            child: Text(
              '$step',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(width: AppSizes.paddingM),
          Expanded(
            child: Text(
              instruction,
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }
}