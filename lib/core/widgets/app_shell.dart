import 'package:aidbridge/app/constants/app_constants.dart';
import 'package:aidbridge/app/router/app_permissions.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class ShellDestination {
  const ShellDestination({
    required this.label,
    required this.icon,
    required this.path,
    this.permission,
  });

  final String label;
  final IconData icon;
  final String path;
  final AppPermission? permission;
}

const _kMaxMobileDestinations = 4;

class AppShell extends StatelessWidget {
  const AppShell({
    super.key,
    required this.child,
    required this.role,
    required this.currentPath,
  });

  final Widget child;
  final UserRole? role;
  final String currentPath;

  List<ShellDestination> _allDestinations() {
    return const [
      ShellDestination(
        label: 'Dashboard',
        icon: Icons.space_dashboard_outlined,
        path: '/dashboard',
        permission: AppPermission.viewDashboard,
      ),
      ShellDestination(
        label: 'Incidents',
        icon: Icons.report_problem_outlined,
        path: '/incidents',
        permission: AppPermission.viewIncidents,
      ),
      ShellDestination(
        label: 'Shelters',
        icon: Icons.home_work_outlined,
        path: '/shelters',
        permission: AppPermission.viewShelters,
      ),
      ShellDestination(
        label: 'Alerts',
        icon: Icons.campaign_outlined,
        path: '/alerts',
        permission: AppPermission.viewAlerts,
      ),
      ShellDestination(
        label: 'Responders',
        icon: Icons.groups_outlined,
        path: '/responders',
        permission: AppPermission.viewResponders,
      ),
      ShellDestination(
        label: 'SOS',
        icon: Icons.sos_rounded,
        path: '/sos',
        permission: AppPermission.viewSos,
      ),
      ShellDestination(
        label: 'Contacts',
        icon: Icons.contact_phone_outlined,
        path: '/contacts',
        permission: AppPermission.viewContacts,
      ),
      ShellDestination(
        label: 'Checklist',
        icon: Icons.checklist_outlined,
        path: '/checklist',
        permission: AppPermission.viewChecklist,
      ),
      ShellDestination(
        label: 'History',
        icon: Icons.history_outlined,
        path: '/history',
        permission: AppPermission.viewHistory,
      ),
      ShellDestination(
        label: 'Users',
        icon: Icons.manage_accounts_outlined,
        path: '/users',
        permission: AppPermission.viewUsers,
      ),
      ShellDestination(
        label: 'Profile',
        icon: Icons.person_outline,
        path: '/profile',
      ),
    ];
  }

  List<ShellDestination> _visibleDestinations(UserRole? role) {
    if (role == null) return const [];
    return _allDestinations().where((d) {
      if (d.permission == null) return true;
      return RolePermissions.hasPermission(role, d.permission!);
    }).toList();
  }

  int _currentIndex(List<ShellDestination> destinations) {
    final index = destinations.indexWhere(
      (destination) =>
          currentPath == destination.path ||
          currentPath.startsWith('${destination.path}/'),
    );
    return index < 0 ? 0 : index;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final destinations = _visibleDestinations(role);
    final selectedIndex = _currentIndex(destinations);
    final primaryDestinations =
        destinations.length <= _kMaxMobileDestinations + 1
        ? destinations
        : destinations.sublist(0, _kMaxMobileDestinations);
    
    final hasSettings = destinations.length > _kMaxMobileDestinations + 1;
    final isSettingsSelected = currentPath.startsWith('/profile/settings');

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        AppConstants.appName,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.w900,
                          letterSpacing: -0.5,
                        ),
                      ),
                      Text(
                        AppConstants.appSubtitle, 
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => context.push('/profile'),
                    icon: const Icon(Icons.person_outline, size: 22),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(child: child),
            ],
          ),
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: theme.dividerColor, width: 0.8)),
        ),
        child: NavigationBar(
          selectedIndex: isSettingsSelected 
              ? primaryDestinations.length 
              : (selectedIndex >= primaryDestinations.length ? -1 : selectedIndex),
          onDestinationSelected: (index) {
            if (hasSettings && index == primaryDestinations.length) {
              context.go('/profile/settings');
              return;
            }
            context.go(primaryDestinations[index].path);
          },
          destinations: [
            ...primaryDestinations.map(
              (item) => NavigationDestination(
                icon: Icon(item.icon),
                label: item.label,
              ),
            ),
            if (hasSettings)
              const NavigationDestination(
                icon: Icon(Icons.settings_rounded),
                selectedIcon: Icon(Icons.settings_rounded),
                label: 'Settings',
              ),
          ],
        ),
      ),
    );
  }
}
