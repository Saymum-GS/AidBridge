import 'package:cached_network_image/cached_network_image.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/utils/date_utils.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_confirm_dialog.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class IncidentDetailPage extends ConsumerWidget {
  const IncidentDetailPage({super.key, required this.incidentId});

  final String incidentId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentsAsync = ref.watch(incidentsControllerProvider);
    final user = ref.watch(currentUserProvider);
    final session = ref.watch(sessionProvider);
    final historyAsync = ref.watch(entityHistoryProvider(incidentId));

    return incidentsAsync.when(
      data: (incidents) {
        final incident = incidents.where((i) => i.id == incidentId).firstOrNull;
        if (incident == null) {
          return const AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Incident not found',
            message:
                'This incident could not be retrieved from the cloud directory.',
          );
        }

        final canEdit =
            user != null &&
            (user.role == UserRole.admin ||
                user.role == UserRole.coordinator ||
                (user.role == UserRole.citizen &&
                    incident.reportedByUserId == user.id));
        final canDelete =
            user != null &&
            (user.role == UserRole.admin || user.role == UserRole.coordinator);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(
                title: incident.title,
                subtitle: '${incident.neighborhood} • ${incident.location}',
                action: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    if (canEdit)
                      OutlinedButton.icon(
                        onPressed: () =>
                            context.go('/incidents/${incident.id}/edit'),
                        icon: const Icon(Icons.edit_rounded),
                        label: const Text('Edit'),
                      ),
                    if (user != null &&
                        (user.role == UserRole.admin ||
                            user.role == UserRole.coordinator))
                      FilledButton.tonalIcon(
                        onPressed: () =>
                            context.go('/responders/assign/${incident.id}'),
                        icon: const Icon(Icons.assignment_ind_rounded),
                        label: const Text('Assign'),
                      ),
                    if (canDelete && session != null)
                      IconButton(
                        onPressed: () async {
                          final confirmed = await AppConfirmDialog.show(
                            context,
                            title: 'Delete Incident?',
                            message:
                                'This will remove the incident from the cloud registry.',
                          );
                          if (!confirmed) {
                            return;
                          }
                          await ref
                              .read(incidentsControllerProvider.notifier)
                              .deleteIncident(
                                incident,
                                actorUserId: session.userId,
                                actorName: session.userName,
                              );
                          if (context.mounted) {
                            context.go('/incidents');
                          }
                        },
                        icon: const Icon(Icons.delete_outline_rounded),
                        color: Theme.of(context).colorScheme.error,
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl: _getIncidentImage(incident.category),
                  height: 250,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    height: 250,
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    child: const Center(child: CircularProgressIndicator()),
                  ),
                  errorWidget: (context, url, error) => Container(
                    height: 250,
                    color: Theme.of(context).colorScheme.surfaceVariant,
                    child: Icon(
                      Icons.image_not_supported_rounded,
                      size: 50,
                      color: Theme.of(context).colorScheme.outline,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Container(
                decoration: BoxDecoration(
                  color: Theme.of(context).cardColor,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              AppBadge(
                                label: incident.status.label.toUpperCase(),
                                backgroundColor: _getStatusColor(incident.status).withValues(alpha: 0.1),
                              ),
                              AppBadge(
                                label: incident.priority.label.toUpperCase(),
                                backgroundColor: _getPriorityColor(incident.priority).withValues(alpha: 0.1),
                              ),
                              AppBadge(
                                label: incident.category.label.toUpperCase(),
                                backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                              ),
                              if (incident.isSosLinked)
                                AppBadge(
                                  label: 'SOS LINKED',
                                  backgroundColor: Colors.red.withValues(alpha: 0.1),
                                ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          Text(
                            'Incident Description',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w900,
                                ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            incident.description,
                            style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                                  height: 1.6,
                                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                                ),
                          ),
                          const SizedBox(height: 24),
                          const Divider(),
                          const SizedBox(height: 16),
                          _DetailGridItem(
                            icon: Icons.calendar_today_rounded,
                            label: 'Reported',
                            value: AppDateUtils.formatDateTime(incident.createdAt),
                          ),
                          const SizedBox(height: 16),
                          _DetailGridItem(
                            icon: Icons.update_rounded,
                            label: 'Last Updated',
                            value: AppDateUtils.formatDateTime(incident.updatedAt),
                          ),
                          const SizedBox(height: 16),
                          _DetailGridItem(
                            icon: Icons.people_rounded,
                            label: 'Affected People',
                            value: '${incident.affectedPeople} reported',
                          ),
                          const SizedBox(height: 16),
                          _DetailGridItem(
                            icon: Icons.phone_rounded,
                            label: 'Contact Info',
                            value: incident.contactPhone,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
              historyAsync.when(
                data: (history) {
                  if (history.isEmpty) return const SizedBox.shrink();
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          'Activity Timeline',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...history.map(
                        (item) => Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          decoration: BoxDecoration(
                            color: Theme.of(context).cardColor,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.all(16),
                            leading: Container(
                              width: 44,
                              height: 44,
                              decoration: BoxDecoration(
                                color: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.history_rounded,
                                size: 20,
                                color: Color(0xFF0D47A1), // Deep Blue for timeline
                              ),
                            ),
                            title: Text(
                              item.title,
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 4.0),
                              child: Text(
                                '${item.description}\n${AppDateUtils.relative(item.timestamp)}',
                                style: Theme.of(context).textTheme.bodySmall,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  );
                },
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (err, stack) => const SizedBox.shrink(),
              ),
              const SizedBox(height: 24),
            ],
          ),
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (err, stack) => Center(child: Text('Error: $err')),
    );
  }

  String _getIncidentImage(IncidentCategory category) {
    return switch (category) {
      IncidentCategory.flood =>
        'https://images.unsplash.com/photo-1547683908-21aa538c716b?q=80&w=800',
      IncidentCategory.fire =>
        'https://images.unsplash.com/photo-1541675154750-0444c7d51e8e?q=80&w=800',
      IncidentCategory.medical =>
        'https://images.unsplash.com/photo-1516574187841-cb9cc2ca948b?q=80&w=800',
      IncidentCategory.earthquake =>
        'https://images.unsplash.com/photo-1585914641050-fa9d66ca35cf?q=80&w=800',
      IncidentCategory.storm =>
        'https://images.unsplash.com/photo-1527482797697-8795b05a13fe?q=80&w=800',
      IncidentCategory.landslide =>
        'https://images.unsplash.com/photo-1541185933-ef5da8993c2b?q=80&w=800',
      IncidentCategory.infrastructure =>
        'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=800',
      IncidentCategory.other =>
        'https://images.unsplash.com/photo-1583275484600-34162b2ac14e?q=80&w=800',
    };
  }

  Color _getStatusColor(IncidentStatus status) {
    return switch (status) {
      IncidentStatus.reported => Colors.red,
      IncidentStatus.verified => Colors.orange,
      IncidentStatus.dispatched => Colors.blue,
      IncidentStatus.inProgress => Colors.purple,
      IncidentStatus.resolved => Colors.green,
      IncidentStatus.closed => Colors.grey,
    };
  }

  Color _getPriorityColor(IncidentPriority priority) {
    return switch (priority) {
      IncidentPriority.low => Colors.blue,
      IncidentPriority.medium => Colors.orange,
      IncidentPriority.high => Colors.deepOrange,
      IncidentPriority.critical => Colors.red,
    };
  }
}

class _DetailGridItem extends StatelessWidget {
  const _DetailGridItem({
    required this.icon,
    required this.label,
    required this.value,
  });
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(
          icon,
          size: 20,
          color: Theme.of(context).colorScheme.primary.withAlpha(150),
        ),
        const SizedBox(width: 16),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: Theme.of(context).textTheme.bodySmall),
            Text(
              value,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ],
    );
  }
}
