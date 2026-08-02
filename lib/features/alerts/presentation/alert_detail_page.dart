import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/utils/date_utils.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_confirm_dialog.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/alerts/providers/alerts_provider.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AlertDetailPage extends ConsumerWidget {
  const AlertDetailPage({super.key, required this.alertId});

  final String alertId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsControllerProvider);
    final user = ref.watch(currentUserProvider);
    final session = ref.watch(sessionProvider);

    return alertsAsync.when(
      data: (alerts) {
        final alert = alerts.where((a) => a.id == alertId).firstOrNull;
        if (alert == null) {
          return const AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Alert not found',
            message: 'This alert could not be found in the current feed.',
          );
        }

        final canManage =
            user != null &&
            (user.role == UserRole.admin || user.role == UserRole.coordinator);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(
                title: alert.title,
                subtitle: alert.areaFocus,
                action: canManage
                    ? Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.go('/alerts/${alert.id}/edit'),
                            icon: const Icon(Icons.edit_rounded),
                            label: const Text('Edit'),
                          ),
                          if (session != null)
                            IconButton(
                              onPressed: () async {
                                final confirmed = await AppConfirmDialog.show(
                                  context,
                                  title: 'Delete Alert?',
                                  message:
                                      'This will remove the alert from the cloud feed.',
                                );
                                if (!confirmed) {
                                  return;
                                }
                                await ref
                                    .read(alertsControllerProvider.notifier)
                                    .deleteAlert(
                                      alert,
                                      actorUserId: session.userId,
                                      actorName: session.userName,
                                    );
                                if (context.mounted) {
                                  context.go('/alerts');
                                }
                              },
                              icon: const Icon(Icons.delete_outline_rounded),
                              color: Theme.of(context).colorScheme.error,
                            ),
                        ],
                      )
                    : null,
              ),
              const SizedBox(height: 16),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          AppBadge(
                            label: alert.severity.label.toUpperCase(),
                            backgroundColor: _getSeverityColor(alert.severity).withValues(alpha: 0.1),
                          ),
                          AppBadge(
                            label: alert.audience.label.toUpperCase(),
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                          AppBadge(
                            label: alert.isActive ? 'ACTIVE' : 'ARCHIVED',
                            backgroundColor: (alert.isActive ? Colors.green : Colors.grey).withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      Text(
                        'Alert Message',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        alert.message,
                        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                              height: 1.6,
                              color: Theme.of(context).colorScheme.onSurfaceVariant,
                            ),
                      ),
                      const SizedBox(height: 24),
                      const Divider(),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Icon(
                            Icons.event_note_rounded,
                            size: 16,
                            color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Published ${AppDateUtils.relative(alert.createdAt)}',
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                                  color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                                ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  Color _getSeverityColor(AlertSeverity severity) {
    return switch (severity) {
      AlertSeverity.info => Colors.blue,
      AlertSeverity.watch => Colors.orange,
      AlertSeverity.warning => Colors.deepOrange,
      AlertSeverity.critical => Colors.red,
    };
  }
}
