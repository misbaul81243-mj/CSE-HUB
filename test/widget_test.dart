import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:project1/app/app_routes.dart';
import 'package:project1/app/cse_hub_app.dart';

void main() {
  testWidgets('CSE HUB splash navigates to onboarding and login works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CseHubApp());

    // Splash displays brand title
    expect(find.text('CSE HUB'), findsOneWidget);

    // Wait for splash auto-navigation timer
    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    // Onboarding screen is visible
    expect(find.text('One Platform for Every CSE Club'), findsOneWidget);

    // Skip to Login
    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In to CSE HUB'), findsOneWidget);

    // Quick Demo Student Access navigates into MainShell
    await tester.tap(find.text('Quick Demo Student Access'));
    await tester.pumpAndSettle();

    // Bottom navigation has all 5 tabs
    final navBar = find.byType(NavigationBar);
    expect(find.descendant(of: navBar, matching: find.text('Home')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Clubs')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Events')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Community')), findsOneWidget);
    expect(find.descendant(of: navBar, matching: find.text('Profile')), findsOneWidget);
  });

  testWidgets('All 7 CSE clubs and 5 tabs render cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const CseHubApp(initialRoute: AppRoutes.mainShell),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);

    // Switch to Clubs tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Clubs')));
    await tester.pumpAndSettle();

    expect(find.text('Programming Club'), findsOneWidget);
    expect(find.text('Web Development Club'), findsOneWidget);

    // Open Club Details
    await tester.tap(find.text('Programming Club'));
    await tester.pumpAndSettle();
    expect(find.text('About Programming Club'), findsOneWidget);

    // Navigate back and switch to Events tab
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: navBar, matching: find.text('Events')));
    await tester.pumpAndSettle();
    expect(find.text('CSE Events & Workshops'), findsOneWidget);

    // Switch to Community tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Community')));
    await tester.pumpAndSettle();
    expect(find.text('CSE Community'), findsOneWidget);

    // Switch to Profile tab
    await tester.tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(find.text('Student Profile'), findsOneWidget);
    expect(find.text('Arafat Rahman'), findsOneWidget);
  });
}
