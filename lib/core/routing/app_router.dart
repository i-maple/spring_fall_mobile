import 'package:auto_route/auto_route.dart';
import '../guards/auth_guard.dart';

part 'app_router.gr.dart';

/// Main application router configuration
/// Defines all routes and their navigation structure
@AutoRouterConfig()
class AppRouter extends RootStackRouter {
  @override
  List<AutoRoute> get routes => <AutoRoute>[
    // Authentication routes (public)
    AutoRoute(page: LoginRoute.page, path: '/login', initial: true),

    // Protected routes (require authentication)
    AutoRoute(page: HomeRoute.page, path: '/home', guards: <AutoRouteGuard>[AuthGuard()]),

    // Redirect unknown routes to login
    AutoRoute(path: '*', page: LoginRoute.page),
  ];
}
