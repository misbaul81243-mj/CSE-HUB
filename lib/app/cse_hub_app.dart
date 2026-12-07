import 'package:material_ui/material_ui.dart';

import '../core/theme/app_theme.dart';
import '../screens/achievements/achievements_screen.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/registration_screen.dart';
import '../screens/clubs/club_details_screen.dart';
import '../screens/events/event_details_screen.dart';
import '../screens/governance/club_admin_dashboard_screen.dart';
import '../screens/governance/super_admin_dashboard_screen.dart';
import '../screens/notifications/notifications_screen.dart';
import '../screens/onboarding/onboarding_screen.dart';
import '../screens/resources/resource_library_screen.dart';
import '../screens/settings/settings_screen.dart';
import '../screens/splash/splash_screen.dart';
import '../screens/teams/team_formation_screen.dart';
import '../state/app_scope.dart';
import '../state/app_state.dart';
import 'app_routes.dart';
import 'main_shell.dart';

/// Root widget for CSE HUB configuring Material 3 theming, state scope, and routing.
class CseHubApp extends StatefulWidget {
  const CseHubApp({super.key, this.initialRoute = AppRoutes.splash});

  final String initialRoute;

  @override
  State<CseHubApp> createState() => _CseHubAppState();
}

class _CseHubAppState extends State<CseHubApp> {
  final AppState _appState = AppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  Route<dynamic> _onGenerateRoute(RouteSettings settings) {
    final Widget page = switch (settings.name) {
      AppRoutes.splash => const SplashScreen(),
      AppRoutes.onboarding => const OnboardingScreen(),
      AppRoutes.login => const LoginScreen(),
      AppRoutes.register => const RegistrationScreen(),
      AppRoutes.mainShell => const MainShell(),
      AppRoutes.clubDetails => ClubDetailsScreen(
          clubId: (settings.arguments as String?) ?? 'club_programming',
        ),
      AppRoutes.eventDetails => EventDetailsScreen(
          eventId: (settings.arguments as String?) ?? 'evt_icpc_mock',
        ),
      AppRoutes.notifications => const NotificationsScreen(),
      AppRoutes.resources => const ResourceLibraryScreen(),
      AppRoutes.achievements => const AchievementsScreen(),
      AppRoutes.settings => const SettingsScreen(),
      AppRoutes.superAdminDashboard => const SuperAdminDashboardScreen(),
      AppRoutes.clubAdminDashboard => ClubAdminDashboardScreen(
          clubId: (settings.arguments as String?) ?? 'club_programming',
        ),
      AppRoutes.teamFormation => const TeamFormationScreen(),
      _ => const MainShell(),
    };

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => page,
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppScope(
      appState: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'CSE HUB',
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            themeMode: _appState.themeMode,
            initialRoute: widget.initialRoute,
            onGenerateInitialRoutes: (initialRoute) => [
              _onGenerateRoute(RouteSettings(name: initialRoute)),
            ],
            onGenerateRoute: _onGenerateRoute,
          );
        },
      ),
    );
  }
}
