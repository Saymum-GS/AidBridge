import 'package:cached_network_image/cached_network_image.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_search_bar.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';

class IncidentsListPage extends ConsumerWidget {
  const IncidentsListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final incidentsAsync = ref.watch(filteredIncidentsProvider);
    final user = ref.watch(currentUserProvider);
    final canCreate = user != null && user.role != UserRole.responder;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Emergency Board',
          subtitle: 'Real-time incident tracking and response coordination.',
          action: canCreate
              ? FilledButton.icon(
                  onPressed: () => context.go('/incidents/new'),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Report Incident'),
                )
              : null,
        ),
        const SizedBox(height: 16),
        AppSearchBar(
          hintText: 'Search by title, area, or category',
          onChanged: (value) =>
              ref.read(incidentsSearchQueryProvider.notifier).state = value,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: incidentsAsync.when(
            data: (incidents) {
              if (incidents.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.report_problem_rounded,
                  title: 'No incidents found',
                  message: 'The registry for current incidents is empty.',
                );
              }
              return ListView.separated(
                itemCount: incidents.length,
                padding: const EdgeInsets.only(bottom: 24),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final incident = incidents[index];
                  final theme = Theme.of(context);
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.dividerColor, width: 0.8),
                    ),
                    child: InkWell(
                      onTap: () => context.go('/incidents/${incident.id}'),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: CachedNetworkImage(
                                imageUrl: _getIncidentImage(incident.category),
                                width: 72,
                                height: 72,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 72,
                                  height: 72,
                                  color: theme.colorScheme.surfaceContainerHighest,
                                  child: const Center(
                                    child: CircularProgressIndicator(strokeWidth: 2),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    incident.title,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${incident.neighborhood} • ${incident.location}',
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      AppBadge(
                                        label: incident.status.label.toUpperCase(),
                                        backgroundColor: _getStatusColor(incident.status).withValues(alpha: 0.1),
                                      ),
                                      const SizedBox(width: 8),
                                      AppBadge(
                                        label: incident.priority.label.toUpperCase(),
                                        backgroundColor: _getPriorityColor(incident.priority).withValues(alpha: 0.1),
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
              child: SpinKitPulse(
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

  String _getIncidentImage(IncidentCategory category) {
    return switch (category) {
      IncidentCategory.flood =>
        'https://images.unsplash.com/photo-1547683908-21aa538c716b?q=80&w=200',
      IncidentCategory.fire =>
        'https://images.unsplash.com/photo-1541675154750-0444c7d51e8e?q=80&w=200',
      IncidentCategory.medical =>
        'https://images.unsplash.com/photo-1516574187841-cb9cc2ca948b?q=80&w=200',
      IncidentCategory.earthquake =>
        'https://images.unsplash.com/photo-1585914641050-fa9d66ca35cf?q=80&w=200',
      IncidentCategory.storm =>
        'https://images.unsplash.com/photo-1527482797697-8795b05a13fe?q=80&w=200',
      IncidentCategory.landslide =>
        'https://images.unsplash.com/photo-1541185933-ef5da8993c2b?q=80&w=200',
      IncidentCategory.infrastructure =>
        'https://images.unsplash.com/photo-1486406146926-c627a92ad1ab?q=80&w=200',
      IncidentCategory.other =>
        'https://images.unsplash.com/photo-1583275484600-34162b2ac14e?q=80&w=200',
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
