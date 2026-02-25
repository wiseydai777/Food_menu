import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:shimmer/shimmer.dart';
import '../providers/recipe_providers.dart';
import '../widgets/recipe_card.dart';
import '../widgets/recipe_search_bar.dart';
import '../widgets/category_filter_chips.dart';
import '../../../../core/constants/app_constants.dart';

/// Recipe List Page
/// Main page showing all recipes with search, filter, and view mode toggle
class RecipeListPage extends ConsumerWidget {
  const RecipeListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recipeListState = ref.watch(recipeListProvider);
    final filteredRecipes = ref.watch(filteredRecipesProvider);
    final viewMode = ref.watch(viewModeProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.appName),
        actions: [
          // View mode toggle
          IconButton(
            icon: Icon(
              viewMode == ViewMode.grid ? Icons.list : Icons.grid_view,
            ),
            onPressed: () {
              ref.read(viewModeProvider.notifier).state =
                  viewMode == ViewMode.grid ? ViewMode.list : ViewMode.grid;
            },
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(recipeListProvider.notifier).refreshRecipes();
        },
        child: CustomScrollView(
          slivers: [
            // Search Bar
            const SliverToBoxAdapter(
              child: RecipeSearchBar(),
            ),

            // Category Filters
            const SliverToBoxAdapter(
              child: CategoryFilterChips(),
            ),

            const SliverToBoxAdapter(
              child: SizedBox(height: AppSizes.paddingS),
            ),

            // Loading State
            if (recipeListState.isLoading && recipeListState.recipes.isEmpty)
              SliverFillRemaining(
                child: _buildLoadingState(context, viewMode),
              )

            // Error State
            else if (recipeListState.error != null &&
                recipeListState.recipes.isEmpty)
              SliverFillRemaining(
                child: _buildErrorState(
                  context,
                  ref,
                  recipeListState.error!,
                ),
              )

            // Empty State
            else if (filteredRecipes.isEmpty)
              const SliverFillRemaining(
                child: _EmptyState(),
              )

            // Recipe Grid/List
            else if (viewMode == ViewMode.grid)
              SliverPadding(
                padding: const EdgeInsets.all(AppSizes.paddingM),
                sliver: SliverGrid(
                  gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: 2,
                    childAspectRatio: 0.7,
                    crossAxisSpacing: AppSizes.paddingM,
                    mainAxisSpacing: AppSizes.paddingM,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final recipe = filteredRecipes[index];
                      return RecipeCard(
                        recipe: recipe,
                        onTap: () {
                          context.push('/recipe/${recipe.id}');
                        },
                      );
                    },
                    childCount: filteredRecipes.length,
                  ),
                ),
              )
            else
              SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final recipe = filteredRecipes[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSizes.paddingM,
                        vertical: AppSizes.paddingS,
                      ),
                      child: RecipeCard(
                        recipe: recipe,
                        onTap: () {
                          context.push('/recipe/${recipe.id}');
                        },
                      ),
                    );
                  },
                  childCount: filteredRecipes.length,
                ),
              ),
          ],
        ),
      ),
    );
  }

  /// Build loading state with shimmer effect
  Widget _buildLoadingState(BuildContext context, ViewMode viewMode) {
    return viewMode == ViewMode.grid
        ? _buildGridShimmer()
        : _buildListShimmer();
  }

  /// Build grid shimmer loading
  Widget _buildGridShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: GridView.builder(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          childAspectRatio: 0.7,
          crossAxisSpacing: AppSizes.paddingM,
          mainAxisSpacing: AppSizes.paddingM,
        ),
        itemCount: 6,
        itemBuilder: (context, index) {
          return Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
          );
        },
      ),
    );
  }

  /// Build list shimmer loading
  Widget _buildListShimmer() {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: ListView.builder(
        padding: const EdgeInsets.all(AppSizes.paddingM),
        itemCount: 5,
        itemBuilder: (context, index) {
          return Container(
            height: 120,
            margin: const EdgeInsets.only(bottom: AppSizes.paddingM),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(AppSizes.radiusM),
            ),
          );
        },
      ),
    );
  }

  /// Build error state
  Widget _buildErrorState(
    BuildContext context,
    WidgetRef ref,
    String error,
  ) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSizes.paddingL),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 80,
              color: AppColors.error.withValues(alpha:0.5),
            ),
            const SizedBox(height: AppSizes.paddingM),
            Text(
              error,
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSizes.paddingL),
            ElevatedButton.icon(
              onPressed: () {
                ref.read(recipeListProvider.notifier).loadRecipes();
              },
              icon: const Icon(Icons.refresh),
              label: const Text('Try Again'),
            ),
          ],
        ),
      ),
    );
  }
}

/// Empty state widget
class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search_off,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: AppSizes.paddingM),
          Text(
            'No recipes found',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
          const SizedBox(height: AppSizes.paddingS),
          Text(
            'Try adjusting your search or filters',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
          ),
        ],
      ),
    );
  }
}