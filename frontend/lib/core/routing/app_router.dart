import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/client_form/presentation/screens/client_form_screen.dart';
import '../../features/landing/presentation/screens/landing_screen.dart';
import '../../features/projects/presentation/screens/project_workspace_screen.dart';
import '../../features/projects/presentation/screens/projects_dashboard_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(
        path: '/',
        builder: (_, __) => const LandingScreen(),
      ),
      GoRoute(
        path: '/app',
        builder: (_, __) => const ProjectsDashboardScreen(),
      ),
      GoRoute(
        path: '/app/projects/:projectId',
        builder: (_, state) => ProjectWorkspaceScreen(
          projectId: state.pathParameters['projectId'] ?? '',
        ),
      ),
      GoRoute(
        path: '/client/:shareToken',
        builder: (_, state) => ClientFormScreen(
          shareToken: state.pathParameters['shareToken'] ?? '',
        ),
      ),
    ],
  );
});
