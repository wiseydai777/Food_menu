import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:food_menu/features/auth/presentation/providers/register_screen.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:food_menu/core/config/supabase_config.dart';
import 'package:food_menu/app.dart';
import 'package:food_menu/features/auth/presentation/providers/screens/auth_providers.dart';
import 'package:food_menu/features/auth/presentation/providers/screens/login_page.dart';
import 'package:food_menu/core/utils/logger.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  AppLogger.init();
  await Supabase.initialize(
    url: SupabaseConfig.supabaseUrl,
    anonKey: SupabaseConfig.supabaseAnonKey,
  );

  runApp(const ProviderScope(child: AuthGate()));
}

class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final authState = ref.watch(authNotifierProvider);

    if (authState.isAuthenticated) {
      return const RecipeApp();
    }

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: '/login',
      routes: {
        '/login': (context) => const LoginPage(),
        '/register': (context) => RegisterScreen(
          onNavigateToLogin: () {
            Navigator.of(context).pushReplacementNamed('/login');
          },
        ),
      },
    );
  }
}
