import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_confirm_dialog.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UsersListPage extends ConsumerWidget {
  const UsersListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersControllerProvider);
    final session = ref.watch(sessionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Registered Users',
          subtitle: 'Manage administrative and responder access.',
          action: FilledButton.icon(
            onPressed: () => context.go('/users/new'),
            icon: const Icon(Icons.person_add_alt_rounded),
            label: const Text('Add User'),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: usersAsync.when(
            data: (users) {
              if (users.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.people_rounded,
                  title: 'No users found',
                  message: 'The cloud directory for users is currently empty.',
                );
              }
              return ListView.separated(
                itemCount: users.length,
                padding: const EdgeInsets.only(bottom: 24),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final user = users[index];
                  final theme = Theme.of(context);
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.dividerColor, width: 0.8),
                    ),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => context.go('/users/${user.id}/edit'),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          children: [
                            Container(
                              width: 44,
                              height: 44,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primary.withValues(alpha: 0.1),
                                shape: BoxShape.circle,
                              ),
                              child: Text(
                                user.initials,
                                style: theme.textTheme.labelLarge?.copyWith(
                                  fontWeight: FontWeight.w900,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    user.fullName,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${user.email} • ${user.neighborhood}',
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  AppBadge(
                                    label: user.role.label.toUpperCase(),
                                    backgroundColor: _getRoleColor(user.role).withValues(alpha: 0.1),
                                  ),
                                ],
                              ),
                            ),
                            if (session != null && !user.isDemoAccount)
                              IconButton(
                                onPressed: () async {
                                  final confirmed = await AppConfirmDialog.show(
                                    context,
                                    title: 'Delete user?',
                                    message: 'This user will be removed from the cloud directory.',
                                  );
                                  if (!confirmed) return;
                                  await ref.read(usersControllerProvider.notifier).deleteUser(
                                        user.id,
                                        actorUserId: session.userId,
                                        actorName: session.userName,
                                      );
                                },
                                icon: const Icon(Icons.delete_outline_rounded, size: 20),
                                color: theme.colorScheme.error,
                              ),
                            Icon(
                              Icons.chevron_right_rounded,
                              size: 20,
                              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) =>
                Center(child: Text('Error loading users: $err')),
          ),
        ),
      ],
    );
  }

  Color _getRoleColor(UserRole role) {
    return switch (role) {
      UserRole.admin => Colors.deepPurple,
      UserRole.coordinator => Colors.blue,
      UserRole.responder => Colors.orange,
      UserRole.citizen => Colors.green,
    };
  }
}
