import 'package:aidbridge/core/utils/date_utils.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/core/widgets/app_stat_card.dart';
import 'package:aidbridge/features/alerts/providers/alerts_provider.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:aidbridge/l10n/app_localizations.dart';

class AdminDashboardPage extends ConsumerWidget {
  const AdminDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentsAsync = ref.watch(incidentsControllerProvider);
    final usersAsync = ref.watch(usersControllerProvider);
    final sheltersAsync = ref.watch(sheltersControllerProvider);
    final alertsAsync = ref.watch(alertsControllerProvider);
    final historyAsync = ref.watch(historyFeedProvider);
    final l10n = AppLocalizations.of(context)!;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: l10n.adminOverview,
            subtitle: l10n.adminOverviewSubtitle,
          ),
          const SizedBox(height: 20),
          _ResponsiveStatGrid(
            children: [
              AppStatCard(
                title: l10n.activeIncidents,
                value: '${incidentsAsync.asData?.value.length ?? 0}',
                icon: Icons.report_problem_rounded,
                color: Colors.redAccent,
              ),
              AppStatCard(
                title: l10n.localUsers,
                value: '${usersAsync.asData?.value.length ?? 0}',
                icon: Icons.people_alt_rounded,
                color: Colors.blueAccent,
              ),
              AppStatCard(
                title: l10n.sheltersTracked,
                value: '${sheltersAsync.asData?.value.length ?? 0}',
                icon: Icons.home_work_rounded,
                color: Colors.greenAccent,
              ),
              AppStatCard(
                title: l10n.alertsIssued,
                value: '${alertsAsync.asData?.value.length ?? 0}',
                icon: Icons.campaign_rounded,
                color: Colors.orangeAccent,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Quick Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _QuickActionChip(
                onPressed: () => context.go('/users'),
                icon: Icons.manage_accounts_rounded,
                label: l10n.manageUsers,
                color: Colors.blue,
              ),
              _QuickActionChip(
                onPressed: () => context.go('/incidents/new'),
                icon: Icons.add_alert_rounded,
                label: l10n.createIncident,
                color: Colors.red,
              ),
              _QuickActionChip(
                onPressed: () => context.go('/shelters/new'),
                icon: Icons.add_home_work_rounded,
                label: l10n.addShelter,
                color: Colors.green,
              ),
              _QuickActionChip(
                onPressed: () => context.go('/alerts/new'),
                icon: Icons.add_comment_rounded,
                label: l10n.publishAlert,
                color: Colors.orange,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.recentActivity,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: -0.5,
                    ),
              ),
              TextButton(
                onPressed: () => context.go('/history'),
                child: const Text('View all'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          historyAsync.when(
            data: (history) {
              final topHistory = history.take(5).toList();
              if (topHistory.isEmpty) {
                return Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Theme.of(context).dividerColor,
                      width: 0.8,
                    ),
                  ),
                  child: Text(
                    'No recent activity recorded.',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                );
              }
              return Column(
                children: topHistory
                    .map(
                      (item) => Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Theme.of(context).cardColor,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(
                            color: Theme.of(context).dividerColor,
                            width: 0.8,
                          ),
                        ),
                        child: ListTile(
                          title: Text(
                            item.title,
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          subtitle: Text(
                            item.description,
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          trailing: Text(
                            AppDateUtils.relative(item.timestamp),
                            style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.6),
                            ),
                          ),
                        ),
                      ),
                    )
                    .toList(),
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) => Text('Error loading history: $err'),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _QuickActionChip extends StatelessWidget {
  const _QuickActionChip({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: theme.dividerColor, width: 0.8),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 18, color: color),
            ),
            const SizedBox(width: 12),
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: theme.colorScheme.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ResponsiveStatGrid extends StatelessWidget {
  const _ResponsiveStatGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossAxisCount = constraints.maxWidth > 600 ? 2 : 1;
        return GridView.count(
          crossAxisCount: crossAxisCount,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 16,
          crossAxisSpacing: 16,
          childAspectRatio: crossAxisCount == 2 ? 1.8 : 2.2,
          children: children,
        );
      },
    );
  }
}
