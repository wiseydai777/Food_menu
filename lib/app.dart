import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/theme/app_theme.dart';
import 'core/constants/app_constants.dart';
import 'features/recipes/presentation/pages/recipe_list_page.dart';
import 'features/recipes/presentation/pages/recipe_detail_page.dart';
import 'features/favorites/presentation/pages/favorites_page.dart';
import 'features/shopping_list/presentation/pages/shopping_list_page.dart';
import 'features/profile/presentation/pages/profile_page.dart';
import 'features/meal_planning/presentation/pages/meal_plan_page.dart';

final themeModeProvider = StateProvider<ThemeMode>(
  (ref) => ThemeMode.light,
);

/// Root app widget
class RecipeApp extends ConsumerWidget {
  const RecipeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: AppStrings.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      routerConfig: _router,
    );
  }

  // ---------------------------------------------------------------
  // ROUTER CONFIGURATION
  // ---------------------------------------------------------------
  static final GoRouter _router = GoRouter(
    initialLocation: '/',
    routes: [
      // Shell route for bottom navigation
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          // Home
          GoRoute(
            path: '/',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: RecipeListPage(),
            ),
          ),

          // Favorites
          GoRoute(
            path: '/favorites',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: FavoritesPage(),
            ),
          ),

          // Meal Plan
          GoRoute(
            path: '/meal-plan',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: MealPlanPage(),
            ),
          ),

          // Shopping List
          GoRoute(
            path: '/shopping-list',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ShoppingListPage(),
            ),
          ),

          // Profile
          GoRoute(
            path: '/profile',
            pageBuilder: (context, state) => const NoTransitionPage(
              child: ProfilePage(),
            ),
          ),
        ],
      ),

      // Recipe Detail (outside shell)
      GoRoute(
        path: '/recipe/:id',
        builder: (context, state) {
          final recipeId = state.pathParameters['id']!;
          return RecipeDetailPage(recipeId: recipeId);
        },
      ),
    ],
  );
}

// ---------------------------------------------------------------
// MAIN SHELL WITH BOTTOM NAVIGATION
// ---------------------------------------------------------------
class MainShell extends StatefulWidget {
  final Widget child;

  const MainShell({
    required this.child,
    super.key,
  });

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  final List<_NavDestination> _destinations = [
    _NavDestination(
      path: '/',
      icon: Icons.home_outlined,
      selectedIcon: Icons.home,
      label: AppStrings.navHome,
    ),
    _NavDestination(
      path: '/favorites',
      icon: Icons.favorite_outline,
      selectedIcon: Icons.favorite,
      label: AppStrings.navFavorites,
    ),
    _NavDestination(
      path: '/meal-plan',
      icon: Icons.calendar_today_outlined,
      selectedIcon: Icons.calendar_today,
      label: AppStrings.navMealPlan,
    ),
    _NavDestination(
      path: '/shopping-list',
      icon: Icons.shopping_cart_outlined,
      selectedIcon: Icons.shopping_cart,
      label: AppStrings.navShoppingList,
    ),
    _NavDestination(
      path: '/profile',
      icon: Icons.person_outline,
      selectedIcon: Icons.person,
      label: AppStrings.navProfile,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: widget.child,
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.1),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: _onItemTapped,
          type: BottomNavigationBarType.fixed,
          elevation: 0,
          items: _destinations.map((destination) {
            final isSelected =
                _currentIndex == _destinations.indexOf(destination);
            return BottomNavigationBarItem(
              icon: Icon(
                isSelected
                    ? destination.selectedIcon
                    : destination.icon,
              ),
              label: destination.label,
            );
          }).toList(),
        ),
      ),
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
    context.go(_destinations[index].path);
  }
}

// ---------------------------------------------------------------
// NAV DESTINATION MODEL
// ---------------------------------------------------------------
class _NavDestination {
  final String path;
  final IconData icon;
  final IconData selectedIcon;
  final String label;

  _NavDestination({
    required this.path,
    required this.icon,
    required this.selectedIcon,
    required this.label,
  });
}