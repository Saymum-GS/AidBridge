import 'package:aidbridge/app/router/app_permissions.dart';
import 'package:aidbridge/app/theme/theme_mode_provider.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/features/auth/providers/auth_provider.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final user = ref.watch(currentUserProvider);
    final session = ref.watch(sessionProvider);
    final theme = Theme.of(context);

    if (user == null) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    final menuItems = [
      if (RolePermissions.hasPermission(user.role, AppPermission.viewResponders))
        _MenuData(label: 'Field Responders', icon: Icons.groups_rounded, path: '/responders'),
      if (RolePermissions.hasPermission(user.role, AppPermission.viewSos))
        _MenuData(label: 'Emergency SOS', icon: Icons.sos_rounded, path: '/sos'),
      if (RolePermissions.hasPermission(user.role, AppPermission.viewContacts))
        _MenuData(label: 'Emergency Contacts', icon: Icons.contact_phone_rounded, path: '/contacts'),
      if (RolePermissions.hasPermission(user.role, AppPermission.viewChecklist))
        _MenuData(label: 'Readiness Checklist', icon: Icons.checklist_rounded, path: '/checklist'),
      if (RolePermissions.hasPermission(user.role, AppPermission.viewHistory))
        _MenuData(label: 'Activity History', icon: Icons.history_rounded, path: '/history'),
      if (RolePermissions.hasPermission(user.role, AppPermission.viewUsers))
        _MenuData(label: 'User Management', icon: Icons.manage_accounts_rounded, path: '/users'),
      _MenuData(label: 'My Profile', icon: Icons.person_rounded, path: '/profile'),
      _MenuData(label: 'About AidBridge', icon: Icons.info_outline_rounded, path: '/profile/about'),
    ];

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      appBar: AppBar(
        title: const Text('Settings'),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          _buildUserCard(context, user),
          const SizedBox(height: 40),
          Text(
            'Navigation',
            style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 16),
          ...menuItems.map((item) => _buildMenuItem(context, item)),
          const SizedBox(height: 40),
          Text(
            'Appearance',
            style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: 0.5,
                ),
          ),
          const SizedBox(height: 16),
          Container(
            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: theme.dividerColor, width: 0.8),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: ThemeMode.values.map((m) {
                final isSelected = mode == m;
                return RadioListTile<ThemeMode>(
                  value: m,
                  groupValue: mode,
                  activeColor: theme.colorScheme.primary,
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                  title: Text(
                    m.name[0].toUpperCase() + m.name.substring(1),
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: isSelected ? FontWeight.w800 : FontWeight.w500,
                    ),
                  ),
                  onChanged: (v) =>
                      v != null ? ref.read(themeModeProvider.notifier).updateThemeMode(v) : null,
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 48),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                if (session != null) {
                  ref.read(authControllerProvider.notifier).logout(session);
                }
              },
              icon: const Icon(Icons.logout_rounded, size: 20),
              label: const Text(
                'Sign out of account',
                style: TextStyle(fontWeight: FontWeight.w800),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor: theme.colorScheme.error,
                side: BorderSide(color: theme.colorScheme.error.withValues(alpha: 0.2)),
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                ),
              ),
            ),
          ),
          const SizedBox(height: 48),
        ],
      ),
    );
  }

  Widget _buildUserCard(BuildContext context, AppUser user) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withValues(alpha: 0.05),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.colorScheme.primary.withValues(alpha: 0.1), width: 1),
      ),
      child: Row(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Center(
              child: Text(
                user.fullName[0].toUpperCase(),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 28,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.fullName,
                  style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w900,
                        letterSpacing: -0.5,
                      ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        user.role.label.toUpperCase(),
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w800,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  user.email,
                  style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuItem(BuildContext context, _MenuData item) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(item.icon, size: 20, color: theme.colorScheme.onSurface),
        ),
        title: Text(
          item.label,
          style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
        ),
        trailing: Icon(
          Icons.chevron_right_rounded,
          size: 20,
          color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
        ),
        onTap: () => context.push(item.path),
        tileColor: theme.cardColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: theme.dividerColor, width: 0.8),
        ),
      ),
    );
  }
}

class _MenuData {
  final String label;
  final IconData icon;
  final String path;
  _MenuData({required this.label, required this.icon, required this.path});
}
