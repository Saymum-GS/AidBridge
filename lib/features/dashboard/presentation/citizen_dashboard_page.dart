import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/core/widgets/app_stat_card.dart';
import 'package:aidbridge/features/alerts/providers/alerts_provider.dart';
import 'package:aidbridge/features/checklist/providers/checklist_provider.dart';
import 'package:aidbridge/features/contacts/providers/contacts_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CitizenDashboardPage extends ConsumerWidget {
  const CitizenDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentsAsync = ref.watch(incidentsControllerProvider);
    final alertsAsync = ref.watch(alertsControllerProvider);
    final contactsAsync = ref.watch(contactsControllerProvider);
    final checklistAsync = ref.watch(checklistControllerProvider);

    final checklistDone =
        checklistAsync.asData?.value.where((item) => item.isCompleted).length ??
        0;
    final checklistTotal = checklistAsync.asData?.value.length ?? 0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSectionHeader(
            title: 'Citizen dashboard',
            subtitle:
                'Report incidents, stay updated, and keep your local preparedness info ready.',
          ),
          const SizedBox(height: 20),
          _ResponsiveStatGrid(
            children: [
              AppStatCard(
                title: 'Alerts in feed',
                value: '${alertsAsync.asData?.value.length ?? 0}',
                icon: Icons.campaign_rounded,
                color: Colors.orangeAccent,
              ),
              AppStatCard(
                title: 'Saved contacts',
                value: '${contactsAsync.asData?.value.length ?? 0}',
                icon: Icons.contact_phone_rounded,
                color: Colors.blueAccent,
              ),
              AppStatCard(
                title: 'Checklist progress',
                value: '$checklistDone/$checklistTotal',
                icon: Icons.check_circle_outline_rounded,
                color: Colors.greenAccent,
              ),
              AppStatCard(
                title: 'Incidents visible',
                value: '${incidentsAsync.asData?.value.length ?? 0}',
                icon: Icons.report_problem_rounded,
                color: Colors.redAccent,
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
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 12) / 2;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _DashboardActionCard(
                    onPressed: () => context.go('/incidents/new'),
                    icon: Icons.report_problem_rounded,
                    label: 'Report Incident',
                    color: Colors.red,
                    width: width,
                  ),
                  _DashboardActionCard(
                    onPressed: () => context.go('/sos'),
                    icon: Icons.sos_rounded,
                    label: 'Trigger SOS',
                    color: Colors.red,
                    isPrimary: true,
                    width: width,
                  ),
                  _DashboardActionCard(
                    onPressed: () => context.go('/shelters'),
                    icon: Icons.home_work_rounded,
                    label: 'Find Shelter',
                    color: Colors.green,
                    width: width,
                  ),
                  _DashboardActionCard(
                    onPressed: () => context.go('/contacts'),
                    icon: Icons.contact_phone_rounded,
                    label: 'Emergency Contacts',
                    color: Colors.blue,
                    width: width,
                  ),
                ],
              );
            },
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _DashboardActionCard extends StatelessWidget {
  const _DashboardActionCard({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
    required this.width,
    this.isPrimary = false,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color color;
  final double width;
  final bool isPrimary;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        decoration: BoxDecoration(
          color: isPrimary ? color : theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: isPrimary ? color : theme.dividerColor),
          boxShadow: isPrimary
              ? [
                  BoxShadow(
                    color: color.withValues(alpha: 0.25),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ]
              : null,
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: isPrimary ? Colors.white.withValues(alpha: 0.2) : color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: isPrimary ? Colors.white : color),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
              style: theme.textTheme.labelLarge?.copyWith(
                color: isPrimary ? Colors.white : theme.colorScheme.onSurface,
                fontWeight: FontWeight.w700,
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
