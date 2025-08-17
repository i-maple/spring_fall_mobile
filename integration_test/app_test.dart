import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:spring_fall_mobile/main.dart' as app;

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();

  group('Authentication Flow Integration Test', () {
    testWidgets('complete login flow', (WidgetTester tester) async {
      // Launch the app
      app.main();
      await tester.pumpAndSettle();

      // Verify login page is displayed
      expect(find.text('Login'), findsOneWidget);
      expect(
        find.byType(TextFormField),
        findsNWidgets(2),
      ); // Email and Password fields

      // Find the text fields
      final Finder emailField = find.byKey(const ValueKey<String>('email_field')).first;
      final Finder passwordField = find.byKey(const ValueKey<String>('password_field')).first;

      // Enter credentials (we'll need to add keys to the text fields)
      await tester.enterText(emailField, 'user@example.com');
      await tester.enterText(passwordField, 'password');

      // Tap login button
      final Finder loginButton = find.widgetWithText(ElevatedButton, 'Login');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // Wait for navigation to complete
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify navigation to home page
      expect(find.text('Welcome to SpringFall Mobile!'), findsOneWidget);
      expect(find.text('Clean Architecture with BLoC'), findsOneWidget);
    });

    testWidgets('login with invalid credentials shows error', (
      WidgetTester tester,
    ) async {
      // Launch the app
      app.main();
      await tester.pumpAndSettle();

      // Find the text fields
      final Finder emailField = find.byType(TextFormField).first;
      final Finder passwordField = find.byType(TextFormField).last;

      // Enter invalid credentials
      await tester.enterText(emailField, 'invalid@example.com');
      await tester.enterText(passwordField, 'wrongpassword');

      // Tap login button
      final Finder loginButton = find.widgetWithText(ElevatedButton, 'Login');
      await tester.tap(loginButton);
      await tester.pumpAndSettle();

      // Wait for error to appear
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify error message appears
      expect(find.byType(SnackBar), findsOneWidget);
    });

    testWidgets('logout flow works correctly', (WidgetTester tester) async {
      // First login
      app.main();
      await tester.pumpAndSettle();

      // Perform login
      final Finder emailField = find.byType(TextFormField).first;
      final Finder passwordField = find.byType(TextFormField).last;

      await tester.enterText(emailField, 'user@example.com');
      await tester.enterText(passwordField, 'password');

      final Finder loginButton = find.widgetWithText(ElevatedButton, 'Login');
      await tester.tap(loginButton);
      await tester.pumpAndSettle(const Duration(seconds: 3));

      // Verify we're on home page
      expect(find.text('Welcome to SpringFall Mobile!'), findsOneWidget);

      // Tap logout button
      final Finder logoutButton = find.byIcon(Icons.logout);
      await tester.tap(logoutButton);
      await tester.pumpAndSettle();

      // Verify we're back to login page
      expect(find.text('Login'), findsOneWidget);
    });
  });
}
