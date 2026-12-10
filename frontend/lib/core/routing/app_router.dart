import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../features/analysis/presentation/screens/analysis_screen.dart';
import '../../features/brief/presentation/screens/brief_screen.dart';
import '../../features/landing/presentation/screens/landing_screen.dart';
import '../../features/questions/presentation/screens/questions_screen.dart';
import '../../features/workspace/presentation/screens/workspace_screen.dart';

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
        builder: (_, __) => const WorkspaceScreen(),
      ),
      GoRoute(
        path: '/app/analysis',
        builder: (_, __) => const AnalysisScreen(),
      ),
      GoRoute(
        path: '/app/questions',
        builder: (_, __) => const QuestionsScreen(),
      ),
      GoRoute(
        path: '/app/brief',
        builder: (_, __) => const BriefScreen(),
      ),
    ],
  );
});
