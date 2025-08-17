import 'package:auto_route/auto_route.dart';
import 'package:dartz/dartz.dart';
import 'package:get_it/get_it.dart';
import 'package:spring_fall_mobile/core/error/failures.dart';
import 'package:spring_fall_mobile/core/routing/app_router.dart';
import 'package:spring_fall_mobile/features/authentication/domain/entities/user.dart';

import '../../features/authentication/domain/repositories/auth_repository.dart';

/// Authentication guard that protects routes requiring user authentication
/// Redirects unauthenticated users to the login page
class AuthGuard extends AutoRouteGuard {
  /// Authentication repository instance
  final AuthRepository _authRepository = GetIt.instance<AuthRepository>();

  @override
  void onNavigation(NavigationResolver resolver, StackRouter router) {
    _checkAuthentication(resolver, router);
  }

  /// Checks authentication status and handles navigation accordingly
  void _checkAuthentication(
    NavigationResolver resolver,
    StackRouter router,
  ) async {
    try {
      final bool isAuthenticated = await _isUserAuthenticated();

      if (isAuthenticated) {
        // User is authenticated, allow navigation
        resolver.next();
      } else {
        // User is not authenticated, redirect to login
        router.replace(const LoginRoute());
      }
    } catch (error) {
      // On error, redirect to login for security
      router.replace(const LoginRoute());
    }
  }

  /// Checks if the current user is authenticated
  /// Returns true if user has a valid session, false otherwise
  Future<bool> _isUserAuthenticated() async {
    try {
      final Either<Failure, User> result = await _authRepository.getCurrentUser();
      return result.fold(
        (Failure failure) => false, // Authentication failure
        (User user) => true, // User is authenticated
      );
    } catch (error) {
      return false;
    }
  }
}
