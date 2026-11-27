import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/ui/app_scroll_behavior.dart';
import 'features/auth/presentation/pages/login_page.dart';
import 'features/auth/presentation/pages/splash_page.dart';
import 'features/auth/presentation/providers/auth_notifier.dart';
import 'features/products/presentation/pages/products_page.dart';

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Магазин',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const AppScrollBehavior(),
      theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
      home: const AuthGate(),
    );
  }
}

/// Выбирает стартовый экран:
/// - проверяем токен -> Splash
/// - токен действителен -> список товаров
/// - иначе -> экран логина
class AuthGate extends ConsumerWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final status = ref.watch(authProvider.select((s) => s.status));

    return switch (status) {
      AuthStatus.unknown => const SplashPage(),
      AuthStatus.authenticated => const ProductsPage(),
      AuthStatus.unauthenticated => const LoginPage(),
    };
  }
}
