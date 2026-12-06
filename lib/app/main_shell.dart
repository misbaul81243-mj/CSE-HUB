import 'package:material_ui/material_ui.dart';

import '../screens/clubs/all_clubs_screen.dart';
import '../screens/community/community_screen.dart';
import '../screens/events/events_screen.dart';
import '../screens/home/home_dashboard_screen.dart';
import '../screens/profile/student_profile_screen.dart';
import '../state/app_scope.dart';

/// Main application shell hosting the five bottom navigation tabs:
/// Home, Clubs, Events, Community, and Profile.
class MainShell extends StatelessWidget {
  const MainShell({super.key});

  static const List<Widget> _pages = [
    HomeDashboardScreen(),
    AllClubsScreen(),
    EventsScreen(),
    CommunityScreen(),
    StudentProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final appState = AppScope.of(context);
    final selectedIndex = appState.selectedTabIndex;
    final theme = Theme.of(context);

    return Scaffold(
      body: IndexedStack(
        index: selectedIndex,
        children: _pages,
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            top: BorderSide(
              color: theme.colorScheme.outline.withValues(alpha: 0.45),
            ),
          ),
        ),
        child: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: appState.setTabIndex,
          destinations: const [
            NavigationDestination(
              icon: Icon(Icons.home_outlined),
              selectedIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            NavigationDestination(
              icon: Icon(Icons.groups_outlined),
              selectedIcon: Icon(Icons.groups_rounded),
              label: 'Clubs',
            ),
            NavigationDestination(
              icon: Icon(Icons.event_outlined),
              selectedIcon: Icon(Icons.event_rounded),
              label: 'Events',
            ),
            NavigationDestination(
              icon: Icon(Icons.forum_outlined),
              selectedIcon: Icon(Icons.forum_rounded),
              label: 'Community',
            ),
            NavigationDestination(
              icon: Icon(Icons.person_outline_rounded),
              selectedIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}
