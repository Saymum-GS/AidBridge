import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ResponderDashboardPage extends ConsumerWidget {
  const ResponderDashboardPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final user = ref.watch(currentUserProvider);
    final incidentsAsync = ref.watch(incidentsControllerProvider);
    final sheltersAsync = ref.watch(sheltersControllerProvider);

    final assignedIncidents = user == null
        ? const []
        : (incidentsAsync.asData?.value ?? [])
              .where((item) => item.assignedResponderId == user.id)
              .toList();

    final openShelters = (sheltersAsync.asData?.value ?? [])
        .where((item) => item.availableSlots > 0)
        .toList();
    final nearestOpenShelter = openShelters.isEmpty ? null : openShelters.first;

    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AppSectionHeader(
            title: 'Field Console',
            subtitle: 'Operational overview and task management.',
            action: FilledButton.icon(
              onPressed: () => context.go('/responders/${user?.id}'),
              icon: const Icon(Icons.badge_rounded),
              label: const Text('Service Profile'),
            ),
          ),
          const SizedBox(height: 20),
          _StatusCard(user: user, assignedCount: assignedIncidents.length),
          const SizedBox(height: 32),
          Text(
            'Ongoing Assignments',
            style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -0.5,
                ),
          ),
          const SizedBox(height: 16),
          if (assignedIncidents.isEmpty)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 48, horizontal: 24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: theme.dividerColor, width: 0.8),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.assignment_turned_in_rounded,
                    size: 48,
                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.2),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No active assignments at the moment.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            )
          else
            ...assignedIncidents.map(
              (incident) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: ListTile(
                  contentPadding: const EdgeInsets.all(16),
                  tileColor: theme.cardColor,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                    side: BorderSide(color: theme.dividerColor, width: 0.8),
                  ),
                  leading: Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.red.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(
                      Icons.emergency_rounded,
                      size: 22,
                      color: Colors.red,
                    ),
                  ),
                  title: Text(
                    incident.title,
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    '${incident.neighborhood} • ${incident.location}',
                    style: theme.textTheme.bodySmall,
                  ),
                  trailing: const Icon(Icons.chevron_right_rounded, size: 20),
                  onTap: () => context.go('/incidents/${incident.id}'),
                ),
              ),
            ),
          const SizedBox(height: 32),
          if (nearestOpenShelter != null) ...[
            Text(
              'Nearest Resource',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer.withValues(alpha: 0.05),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: theme.dividerColor,
                  width: 0.8,
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(16),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(
                    Icons.home_work_rounded,
                    size: 22,
                    color: theme.colorScheme.secondary,
                  ),
                ),
                title: Text(
                  'Open Shelter Available',
                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  '${nearestOpenShelter.name} • ${nearestOpenShelter.neighborhood}',
                  style: theme.textTheme.bodySmall,
                ),
                trailing: const Icon(Icons.map_rounded, size: 20),
                onTap: () {},
              ),
            ),
          ],
          const SizedBox(height: 48),
        ],
      ),
    );
  }
}

class _StatusCard extends StatelessWidget {
  const _StatusCard({required this.user, required this.assignedCount});
  final AppUser? user;
  final int assignedCount;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final statusColor = _getStatusColor(user?.responderStatus);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: theme.dividerColor, width: 0.8),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(
              Icons.person_pin_rounded,
              size: 32,
              color: statusColor,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.responderStatus.label ?? 'Offline',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.w900,
                    color: statusColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$assignedCount active assignments',
                  style: theme.textTheme.bodyMedium?.copyWith(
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

  Color _getStatusColor(ResponderStatus? status) {
    return switch (status) {
      ResponderStatus.available => Colors.green,
      ResponderStatus.busy => Colors.orange,
      ResponderStatus.enRoute => Colors.blue,
      ResponderStatus.offline || null => Colors.grey,
    };
  }
}
