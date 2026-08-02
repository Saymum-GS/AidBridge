import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/alerts/providers/alerts_provider.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';

class AlertsListPage extends ConsumerWidget {
  const AlertsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final alertsAsync = ref.watch(alertsControllerProvider);
    final user = ref.watch(currentUserProvider);
    final canManage =
        user != null &&
        (user.role == UserRole.admin || user.role == UserRole.coordinator);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Emergency Broadcasts',
          subtitle: 'Active alerts and public announcements for Dhaka.',
          action: canManage
              ? FilledButton.icon(
                  onPressed: () => context.go('/alerts/new'),
                  icon: const Icon(Icons.add_alert_rounded),
                  label: const Text('New alert'),
                )
              : null,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: alertsAsync.when(
            data: (alerts) {
              if (alerts.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.campaign_rounded,
                  title: 'No alerts available',
                  message: 'The emergency feed for Dhaka is currently clear.',
                );
              }
              return ListView.separated(
                itemCount: alerts.length,
                padding: const EdgeInsets.only(bottom: 24),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final alert = alerts[index];
                  final theme = Theme.of(context);
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.dividerColor, width: 0.8),
                    ),
                    child: InkWell(
                      onTap: () => context.go('/alerts/${alert.id}'),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: _getSeverityColor(alert.severity).withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Icon(
                                Icons.warning_amber_rounded,
                                color: _getSeverityColor(alert.severity),
                                size: 24,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    alert.title,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    alert.message,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    children: [
                                      AppBadge(
                                        label: alert.severity.label.toUpperCase(),
                                        backgroundColor: _getSeverityColor(alert.severity).withValues(alpha: 0.1),
                                      ),
                                      const SizedBox(width: 8),
                                      AppBadge(
                                        label: alert.audience.label.toUpperCase(),
                                        backgroundColor: theme.colorScheme.primary.withValues(alpha: 0.1),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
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
            loading: () => Center(
              child: SpinKitDoubleBounce(
                color: Theme.of(context).colorScheme.primary,
                size: 50.0,
              ),
            ),
            error: (err, stack) => Center(child: Text('Error: $err')),
          ),
        ),
      ],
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
