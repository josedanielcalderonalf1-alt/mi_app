import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../core/providers/auth_provider.dart';
import '../core/providers/onboarding_provider.dart';
import '../core/widgets/scaffold_with_nav_bar.dart';
import '../features/auth/screens/login_screen.dart';
import '../features/onboarding/screens/onboarding_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/projects/screens/projects_list_screen.dart';
import '../features/workspace/screens/workspace_screen.dart';
import '../features/workspace/screens/add_material_screen.dart';
import '../features/workspace/screens/add_labor_screen.dart';
import '../features/workspace/screens/history_screen.dart';
import '../features/workspace/screens/project_summary_screen.dart';
import '../features/reports/screens/reports_screen.dart';
import '../features/pdf_generator/screens/create_quote_screen.dart';
import '../features/profile/screens/business_profile_screen.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

class AppRouterNotifier extends ChangeNotifier {
  final Ref ref;
  AppRouterNotifier(this.ref) {
    ref.listen(authProvider, (_, next) => notifyListeners());
    ref.listen(onboardingProvider, (_, next) => notifyListeners());
  }
}

final _routerNotifierProvider = Provider((ref) => AppRouterNotifier(ref));

final routerProvider = Provider<GoRouter>((ref) {
  final notifier = ref.watch(_routerNotifierProvider);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    refreshListenable: notifier,
    redirect: (context, state) {
      final isAuthenticated = ref.read(authProvider);
      final hasCompletedOnboarding = ref.read(onboardingProvider).hasCompletedOnboarding;

      final isGoingToLogin = state.matchedLocation == '/login';
      final isGoingToOnboarding = state.matchedLocation == '/onboarding';

      if (!isAuthenticated && !isGoingToLogin) {
        return '/login';
      }

      if (isAuthenticated) {
        if (!hasCompletedOnboarding && !isGoingToOnboarding) {
          return '/onboarding';
        }
        if (hasCompletedOnboarding && (isGoingToLogin || isGoingToOnboarding)) {
          return '/home';
        }
      }

      return null;
    },
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/onboarding',
        builder: (context, state) => const OnboardingScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, navigationShell) {
          return ScaffoldWithNavBar(navigationShell: navigationShell);
        },
        branches: [
          // ─── Tab 1: Inicio (Dashboard) ───
          StatefulShellBranch(
            navigatorKey: _shellNavigatorKey,
            routes: [
              GoRoute(
                path: '/home',
                builder: (context, state) => const DashboardScreen(),
                routes: [
                  // Cotización independiente (desde Dashboard)
                  GoRoute(
                    path: 'create-quote',
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (context, state) => const CreateQuoteScreen(projectId: null),
                  ),
                ],
              ),
            ],
          ),
          // ─── Tab 2: Mis Obras ───
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/projects',
                builder: (context, state) => const ProjectsListScreen(),
                routes: [
                  GoRoute(
                    path: 'workspace/:id',
                    builder: (context, state) => WorkspaceScreen(
                      id: state.pathParameters['id']!,
                    ),
                    routes: [
                      GoRoute(
                        path: 'add-material',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => AddMaterialScreen(
                          projectId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'add-labor',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => AddLaborScreen(
                          projectId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'history',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => HistoryScreen(
                          projectId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'summary',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => ProjectSummaryScreen(
                          projectId: state.pathParameters['id']!,
                        ),
                      ),
                      GoRoute(
                        path: 'create-quote',
                        parentNavigatorKey: _rootNavigatorKey,
                        builder: (context, state) => CreateQuoteScreen(
                          projectId: state.pathParameters['id']!,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          // ─── Tab 3: Mi Perfil ───
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/profile',
                builder: (context, state) => const BusinessProfileScreen(),
              ),
            ],
          ),
        ],
      ),
      // ─── Rutas independientes (push, sin tab) ───
      GoRoute(
        path: '/reports',
        builder: (context, state) => const ReportsScreen(),
      ),
    ],
  );
});
