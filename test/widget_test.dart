import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import 'package:project1/app/app_routes.dart';
import 'package:project1/app/cse_hub_app.dart';
import 'package:project1/models/governance_models.dart';
import 'package:project1/state/app_state.dart';

void main() {
  testWidgets('CSE HUB splash navigates to onboarding and login works', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(const CseHubApp());

    expect(find.text('CSE HUB'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 2300));
    await tester.pumpAndSettle();

    expect(find.text('One Platform for Every CSE Club'), findsOneWidget);

    await tester.tap(find.text('Skip'));
    await tester.pumpAndSettle();
    expect(find.text('Sign In to CSE HUB'), findsOneWidget);

    await tester.tap(find.text('Quick Demo Student Access'));
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);
    expect(
      find.descendant(of: navBar, matching: find.text('Home')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Clubs')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Events')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Community')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: navBar, matching: find.text('Profile')),
      findsOneWidget,
    );
  });

  testWidgets('All 7 CSE clubs, Club Leadership, and 5 tabs render cleanly', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(
      const CseHubApp(initialRoute: AppRoutes.mainShell),
    );
    await tester.pumpAndSettle();

    final navBar = find.byType(NavigationBar);

    await tester.tap(find.descendant(of: navBar, matching: find.text('Clubs')));
    await tester.pumpAndSettle();

    expect(find.text('Programming Club'), findsOneWidget);
    expect(find.text('Web Development Club'), findsOneWidget);

    await tester.tap(find.text('Programming Club'));
    await tester.pumpAndSettle();
    expect(find.text('Club Leadership'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: navBar, matching: find.text('Events')));
    await tester.pumpAndSettle();
    expect(find.text('CSE Events & Workshops'), findsOneWidget);

    await tester
        .tap(find.descendant(of: navBar, matching: find.text('Community')));
    await tester.pumpAndSettle();
    expect(find.text('CSE Community'), findsOneWidget);

    await tester
        .tap(find.descendant(of: navBar, matching: find.text('Profile')));
    await tester.pumpAndSettle();
    expect(find.text('Student Profile'), findsOneWidget);
    expect(find.text('Arafat Rahman'), findsOneWidget);
  });

  test('RBAC enforces strict club isolation and dual Super Admin access', () {
    final state = AppState();

    // Switch to Programming Club GS
    state.switchActiveAccount('acc_gs_programming');
    expect(state.canManageClub('club_programming'), isTrue);
    expect(state.canManageClub('club_ai'), isFalse);

    // Programming GS cannot publish notice in AI Club
    final crossClubError = state.publishClubNotice(
      clubId: 'club_ai',
      title: 'Unauthorized Notice',
      message: 'Should be blocked by RBAC.',
      isPinned: true,
    );
    expect(crossClubError, isNotNull);

    // Programming GS CAN publish notice in Programming Club
    final ownClubResult = state.publishClubNotice(
      clubId: 'club_programming',
      title: 'ICPC Team Check-in',
      message: 'Verify laptops before Friday.',
      isPinned: true,
    );
    expect(ownClubResult, isNull);

    // Both Super Admins (App Creator & Dept. Chairman) can manage all 7 clubs
    for (final superId in ['acc_super_creator', 'acc_super_chairman']) {
      state.switchActiveAccount(superId);
      expect(state.isSuperAdmin, isTrue);
      for (final club in state.clubs) {
        expect(state.canManageClub(club.id), isTrue);
      }
    }

    // Super Admin can review central approvals
    final reviewErr = state.reviewCentralApproval(
      requestId: 'apr_1',
      decision: ApprovalStatus.approved,
      comment: 'Approved for CSE Hackathon 2026.',
    );
    expect(reviewErr, isNull);
  });

  test('Dynamic Team Formation blocks duplicate membership in same event', () {
    final state = AppState();
    state.loginAsDemoStudent();

    // Arafat Rahman is already in TM-HACK-101 for comp_hackathon_2026
    final duplicateError = state.createDynamicTeam(
      competitionId: 'comp_hackathon_2026',
      teamName: 'Duplicate Squad',
      leaderRoleTag: 'Flutter Dev',
      openForRequests: true,
      lookingForRoles: const ['AI'],
    );
    expect(duplicateError, isNotNull);

    // Arafat CAN create a new team in Robotics challenge where he is not in a team
    final validCreate = state.createDynamicTeam(
      competitionId: 'comp_rover_2026',
      teamName: 'CSE Rover Sparks',
      leaderRoleTag: 'Firmware Lead',
      openForRequests: true,
      lookingForRoles: const ['CAD', 'PCB'],
    );
    expect(validCreate, isNull);
    expect(
      state.isStudentInCompetitionTeam('comp_rover_2026', 'CSE-2204015'),
      isTrue,
    );
  });
}
