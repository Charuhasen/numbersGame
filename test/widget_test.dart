import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:numbers_game/features/auth/presentation/auth_screen.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

void main() {
  testWidgets('Auth screen renders title, fields, and buttons', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthScreen()),
      ),
    );

    expect(find.text('NUMBERS GAME'), findsOneWidget);
    expect(find.text('Challenge your mind.'), findsOneWidget);

    // Email / password fields
    expect(find.widgetWithText(TextField, 'Email'), findsOneWidget);
    expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);

    // Primary action button
    expect(find.text('Sign In'), findsOneWidget);

    // Social buttons
    expect(find.text('Continue with Apple'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
  });

  testWidgets('Toggle switches between Sign In and Sign Up', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: AuthScreen()),
      ),
    );

    expect(find.text('Sign In'), findsOneWidget);
    expect(find.text("Don't have an account? Sign Up"), findsOneWidget);

    await tester.tap(find.text("Don't have an account? Sign Up"));
    await tester.pump();

    expect(find.text('Sign Up'), findsOneWidget);
    expect(find.text('Already have an account? Sign In'), findsOneWidget);
  });
}
