import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/responder_assignment.dart';
import 'package:aidbridge/core/utils/date_utils.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/responders/providers/responders_provider.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ResponderDetailPage extends ConsumerWidget {
  const ResponderDetailPage({super.key, required this.responderId});

  final String responderId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final usersAsync = ref.watch(usersControllerProvider);
    final assignmentsAsync = ref.watch(
      responderAssignmentsProvider(responderId),
    );
    final currentUser = ref.watch(currentUserProvider);
    final session = ref.watch(sessionProvider);

    return usersAsync.when(
      data: (users) {
        final responder = users.where((u) => u.id == responderId).firstOrNull;
        if (responder == null) {
          return const AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Responder not found',
            message: 'This responder entry could not be found in the system.',
          );
        }

        final canUpdateSelf =
            session != null &&
            currentUser != null &&
            (currentUser.id == responder.id ||
                currentUser.role == UserRole.admin ||
                currentUser.role == UserRole.coordinator);

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppSectionHeader(
                title: responder.fullName,
                subtitle:
                    '${responder.neighborhood} • ${responder.phoneNumber}',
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
                      Row(
                        children: [
                          AppBadge(
                            label: responder.role.label.toUpperCase(),
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                          const SizedBox(width: 8),
                          AppBadge(
                            label: responder.responderStatus.label.toUpperCase(),
                            backgroundColor: _getStatusColor(responder.responderStatus).withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                      if (responder.notes.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        Text(
                          'About Responder',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          responder.notes,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                height: 1.6,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                      if (canUpdateSelf) ...[
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 20),
                        Text(
                          'Update Status',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 16),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: ResponderStatus.values
                              .map(
                                (status) => FilterChip(
                                  label: Text(status.label),
                                  selected: status == responder.responderStatus,
                                  onSelected: (_) async {
                                    await ref.read(respondersControllerProvider.notifier).updateStatus(
                                          responder.id,
                                          status: status,
                                          actorUserId: session.userId,
                                          actorName: session.userName,
                                        );
                                  },
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                                  selectedColor: _getStatusColor(status).withValues(alpha: 0.1),
                                  checkmarkColor: _getStatusColor(status),
                                  side: BorderSide(
                                    color: status == responder.responderStatus
                                        ? _getStatusColor(status).withValues(alpha: 0.5)
                                        : Theme.of(context).dividerColor,
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),
              assignmentsAsync.when(
                data: (assignments) {
                  if (assignments.isEmpty) {
                    return const SizedBox.shrink();
                  }
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 8.0),
                        child: Text(
                          'Assignments (${assignments.length})',
                          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ...assignments.map(
                        (assignment) => Container(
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
                              child: Icon(
                                Icons.assignment_turned_in_rounded,
                                size: 20,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                            title: Text(
                              'Incident: ${assignment.incidentId.substring(0, 8).toUpperCase()}',
                              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w800,
                                  ),
                            ),
                            subtitle: Padding(
                              padding: const EdgeInsets.only(top: 8.0),
                              child: Text(
                                '${assignment.status.label} • ${assignment.note}\nUpdated ${AppDateUtils.relative(assignment.updatedAt)}',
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
                error: (err, stack) => Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Text(
                    'Error loading assignments: $err',
                    style: const TextStyle(color: Colors.red),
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

  Color _getStatusColor(ResponderStatus status) {
    return switch (status) {
      ResponderStatus.available => Colors.green,
      ResponderStatus.busy => Colors.orange,
      ResponderStatus.enRoute => Colors.blue,
      ResponderStatus.offline => Colors.grey,
    };
  }
}
