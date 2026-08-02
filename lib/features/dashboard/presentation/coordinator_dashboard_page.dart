import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/core/widgets/app_stat_card.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:aidbridge/features/responders/providers/responders_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class CoordinatorDashboardPage extends ConsumerWidget {
  const CoordinatorDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentsAsync = ref.watch(incidentsControllerProvider);
    final respondersAsync = ref.watch(respondersControllerProvider);
    final sheltersAsync = ref.watch(sheltersControllerProvider);

    final openIncidents =
        incidentsAsync.asData?.value
            .where((item) => item.status != IncidentStatus.closed)
            .length ??
        0;
    final criticalIncidents =
        incidentsAsync.asData?.value
            .where((item) => item.priority == IncidentPriority.critical)
            .length ??
        0;
    final availableResponders =
        respondersAsync.asData?.value
            .where((item) => item.responderStatus == ResponderStatus.available)
            .length ??
        0;
    final occupiedShelterBeds =
        sheltersAsync.asData?.value.fold<int>(
          0,
          (sum, shelter) => sum + shelter.occupancy,
        ) ??
        0;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const AppSectionHeader(
            title: 'Coordinator dashboard',
            subtitle:
                'Dispatch responders and keep Dhaka-area incidents moving.',
          ),
          const SizedBox(height: 20),
          _ResponsiveStatGrid(
            children: [
              AppStatCard(
                title: 'Open Incidents',
                value: '$openIncidents',
                icon: Icons.assignment_late_rounded,
                color: Colors.redAccent,
              ),
              AppStatCard(
                title: 'Available Responders',
                value: '$availableResponders',
                icon: Icons.support_agent_rounded,
                color: Colors.blueAccent,
              ),
              AppStatCard(
                title: 'Shelter Occupancy',
                value: '$occupiedShelterBeds',
                icon: Icons.bed_rounded,
                color: Colors.greenAccent,
                caption: 'Total beds occupied',
              ),
              AppStatCard(
                title: 'Critical Incidents',
                value: '$criticalIncidents',
                icon: Icons.priority_high_rounded,
                color: Colors.deepOrangeAccent,
              ),
            ],
          ),
          const SizedBox(height: 32),
          Text(
            'Coordination Actions',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 16),
          LayoutBuilder(
            builder: (context, constraints) {
              final width = (constraints.maxWidth - 24) / 3;
              return Wrap(
                spacing: 12,
                runSpacing: 12,
                children: [
                  _CoordinatorActionCard(
                    onPressed: () => context.go('/responders'),
                    icon: Icons.route_rounded,
                    label: 'Dispatch Team',
                    color: Colors.blue,
                    width: width,
                  ),
                  _CoordinatorActionCard(
                    onPressed: () => context.go('/incidents'),
                    icon: Icons.view_list_rounded,
                    label: 'Incident Board',
                    color: Colors.red,
                    width: width,
                  ),
                  _CoordinatorActionCard(
                    onPressed: () => context.go('/shelters'),
                    icon: Icons.home_work_rounded,
                    label: 'Shelter Tracking',
                    color: Colors.green,
                    width: width,
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

class _CoordinatorActionCard extends StatelessWidget {
  const _CoordinatorActionCard({
    required this.onPressed,
    required this.icon,
    required this.label,
    required this.color,
    required this.width,
  });

  final VoidCallback onPressed;
  final IconData icon;
  final String label;
  final Color color;
  final double width;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 12),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: theme.dividerColor, width: 0.8),
        ),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: 24, color: color),
            ),
            const SizedBox(height: 12),
            Text(
              label,
              textAlign: TextAlign.center,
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
