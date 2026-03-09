import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/categories/presentation/categories_page.dart';
import '../../features/dashboard/presentation/dashboard_page.dart';
import '../../features/dashboard/presentation/home_charts_edit_page.dart';
import '../../features/dashboard/presentation/home_edit_page.dart';
import '../../features/establishments/presentation/establishments_page.dart';
import '../../features/expenses/presentation/add_expense_page.dart';
import '../../features/expenses/presentation/expenses_main_page.dart';
import '../../features/incomes/presentation/incomes_page.dart';
import '../../features/limits/presentation/add_limit_page.dart';
import '../../features/limits/presentation/edit_limit_page.dart';
import '../../features/limits/presentation/limits_page.dart';
import '../../features/onboarding/presentation/onboarding_page.dart';
import '../../features/settings/data/settings_repository.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../features/settings/presentation/terms_page.dart';

class AppRouter {
  AppRouter._();

  static GoRouter router() {
    return GoRouter(
      initialLocation: '/',
      redirect: (context, state) {
        final settings =
            ProviderScope.containerOf(context).read(settingsProvider);
        final path = state.uri.path;
        final isOnboarding = path == '/onboarding';
        if (!settings.hasOnboarded && !isOnboarding) {
          return '/onboarding';
        }
        if (settings.hasOnboarded && isOnboarding) {
          return '/';
        }
        return null;
      },
      routes: [
        GoRoute(
          path: '/onboarding',
          builder: (context, state) => const OnboardingPage(),
        ),
      ShellRoute(
        builder: (context, state, child) => AppShell(child: child),
        routes: [
          GoRoute(
            path: '/',
            builder: (context, state) => const DashboardPage(),
          ),
          GoRoute(
            path: '/home/charts/edit',
            builder: (context, state) => const HomeChartsEditPage(),
          ),
          GoRoute(
            path: '/home/edit',
            builder: (context, state) => const HomeEditPage(),
          ),
          GoRoute(
            path: '/expense',
            builder: (context, state) => const ExpensesMainPage(),
          ),
          GoRoute(
            path: '/expense/add',
            builder: (context, state) => const AddExpensePage(),
          ),
          GoRoute(
            path: '/limits',
            builder: (context, state) => const LimitsPage(),
          ),
          GoRoute(
            path: '/limits/add',
            builder: (context, state) => const AddLimitPage(),
          ),
          GoRoute(
            path: '/settings',
            builder: (context, state) => const SettingsPage(),
          ),
        ],
      ),
      GoRoute(
        path: '/incomes',
        builder: (context, state) => const IncomesPage(),
      ),
      GoRoute(
        path: '/categories',
        builder: (context, state) => const CategoriesPage(),
      ),
      GoRoute(
        path: '/establishments',
        builder: (context, state) => const EstablishmentsPage(),
      ),
      GoRoute(
        path: '/limits/edit/:id',
        builder: (context, state) =>
            EditLimitPage(limitId: state.pathParameters['id']!),
      ),
      GoRoute(
        path: '/terms',
        builder: (context, state) => const TermsPage(),
      ),
      ],
    );
  }
}

class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.child});

  final Widget child;

  int _locationToIndex(String location) {
    if (location.startsWith('/expenses') || location.startsWith('/expense')) return 1;
    if (location.startsWith('/limits')) return 2;
    if (location.startsWith('/settings')) return 3;
    return 0;
  }

  @override
  Widget build(BuildContext context) {
    final location = GoRouterState.of(context).uri.toString();
    final currentIndex = _locationToIndex(location);

    return Scaffold(
      body: child,
      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/');
              break;
            case 1:
              context.go('/expense');
              break;
            case 2:
              context.go('/limits');
              break;
            case 3:
              context.go('/settings');
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_circle_outline),
            selectedIcon: Icon(Icons.add_circle),
            label: 'Gasto',
          ),
          NavigationDestination(
            icon: Icon(Icons.speed_outlined),
            selectedIcon: Icon(Icons.speed),
            label: 'Limites',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Config.',
          ),
        ],
      ),
    );
  }
}
