import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/entities/recipe.dart';
import '../providers/recipe_providers.dart';
import '../../../../core/constants/app_constants.dart';

/// Recipe card widget
/// Displays recipe information with image, title, stats, and favorite button
class RecipeCard extends ConsumerWidget {
  final Recipe recipe;
  final VoidCallback onTap;

  const RecipeCard({required this.recipe, required this.onTap, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Recipe Image
            _buildImage(context, ref),

            // Recipe Info
            Padding(
              padding: const EdgeInsets.all(AppSizes.paddingM),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Title
                  Text(
                    recipe.title,
                    style: Theme.of(context).textTheme.titleMedium,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),

                  const SizedBox(height: AppSizes.paddingS),

                  // Stats Row
                  _buildStatsRow(context),

                  const SizedBox(height: AppSizes.paddingS),

                  // Difficulty & Category
                  _buildTags(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Build recipe image with favorite button overlay
  Widget _buildImage(BuildContext context, WidgetRef ref) {
    return Stack(
      children: [
        // Image
        AspectRatio(
          aspectRatio: 16 / 9,
          child: CachedNetworkImage(
            imageUrl: recipe.imageUrl,
            fit: BoxFit.cover,
            placeholder: (context, url) => Container(
              color: Colors.grey[300],
              child: const Center(child: CircularProgressIndicator()),
            ),
            errorWidget: (context, url, error) => Container(
              color: Colors.grey[300],
              child: const Icon(Icons.restaurant, size: 50, color: Colors.grey),
            ),
          ),
        ),

        // Favorite Button
        Positioned(
          top: AppSizes.paddingS,
          right: AppSizes.paddingS,
          child: CircleAvatar(
            backgroundColor: Colors.white,
            radius: 20,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: Icon(
                recipe.isFavorite ? Icons.favorite : Icons.favorite_border,
                color: recipe.isFavorite ? AppColors.error : Colors.grey,
                size: 20,
              ),
              onPressed: () {
                ref.read(recipeListProvider.notifier).toggleFavorite(recipe.id);
              },
            ),
          ),
        ),

        // Rating Badge
        if (recipe.rating > 0)
          Positioned(
            bottom: AppSizes.paddingS,
            left: AppSizes.paddingS,
            child: Container(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSizes.paddingS,
                vertical: AppSizes.paddingXS,
              ),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.7),
                borderRadius: BorderRadius.circular(AppSizes.radiusS),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.star, color: Colors.amber, size: 14),
                  const SizedBox(width: 4),
                  Text(
                    recipe.rating.toStringAsFixed(1),
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  /// Build stats row (time, servings, calories)
  Widget _buildStatsRow(BuildContext context) {
    return Wrap(
      children: [
        // Time
        _buildStat(
          context,
          icon: Icons.timer_outlined,
          text: '${recipe.totalTime} min',
        ),

        const SizedBox(width: AppSizes.paddingM),

        // Servings
        _buildStat(
          context,
          icon: Icons.restaurant_menu,
          text: '${recipe.servings} servings',
        ),

        // Calories
        Text(
          '${recipe.calories} cal',
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AppColors.textSecondary,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  /// Build single stat item
  Widget _buildStat(
    BuildContext context, {
    required IconData icon,
    required String text,
  }) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(
            context,
          ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
  }

  /// Build difficulty and category tags
  Widget _buildTags(BuildContext context) {
    return Row(
      children: [
        // Difficulty chip
        _buildChip(
          context,
          label: recipe.difficulty,
          color: _getDifficultyColor(recipe.difficulty),
        ),

        const SizedBox(width: AppSizes.paddingS),

        // Category chip
        _buildChip(context, label: recipe.category, color: AppColors.secondary),
      ],
    );
  }

  /// Build a colored chip
  Widget _buildChip(
    BuildContext context, {
    required String label,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSizes.paddingS,
        vertical: AppSizes.paddingXS,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppSizes.radiusS),
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.bold,
          color: color,
        ),
      ),
    );
  }

  /// Get color based on difficulty
  Color _getDifficultyColor(String difficulty) {
    switch (difficulty.toLowerCase()) {
      case 'easy':
        return AppColors.success;
      case 'medium':
        return AppColors.warning;
      case 'hard':
        return AppColors.error;
      default:
        return AppColors.textSecondary;
    }
  }
}
