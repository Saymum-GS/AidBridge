import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/responders/providers/responders_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class RespondersListPage extends ConsumerWidget {
  const RespondersListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final respondersAsync = ref.watch(respondersControllerProvider);
    final currentUser = ref.watch(currentUserProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Responders and teams',
          subtitle: 'Availability, assignments, and field readiness.',
          action:
              currentUser != null &&
                  (currentUser.role == UserRole.admin ||
                      currentUser.role == UserRole.coordinator)
              ? FilledButton.icon(
                  onPressed: () => context.go('/incidents'),
                  icon: const Icon(Icons.assignment_rounded),
                  label: const Text('Assign from incidents'),
                )
              : null,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: respondersAsync.when(
            data: (responders) {
              if (responders.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.groups_rounded,
                  title: 'No responders found',
                  message: 'Add or promote a responder from the users page.',
                );
              }
              return ListView.separated(
                itemCount: responders.length,
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final responder = responders[index];
                  return _ResponderCard(responder: responder);
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) =>
                Center(child: Text('Error loading responders: $err')),
          ),
        ),
      ],
    );
  }
}

class _ResponderCard extends ConsumerWidget {
  const _ResponderCard({required this.responder});
  final AppUser responder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final assignmentsAsync = ref.watch(
      responderAssignmentsProvider(responder.id),
    );

    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).cardColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
      ),
      child: InkWell(
        onTap: () => context.go('/responders/${responder.id}'),
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getStatusColor(responder.responderStatus).withValues(alpha: 0.1),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  Icons.person_pin_rounded,
                  color: _getStatusColor(responder.responderStatus),
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      responder.fullName,
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${responder.neighborhood} • ${responder.phoneNumber}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        AppBadge(
                          label: responder.responderStatus.label.toUpperCase(),
                          backgroundColor: _getStatusColor(responder.responderStatus).withValues(alpha: 0.1),
                        ),
                        assignmentsAsync.when(
                          data: (assignments) => AppBadge(
                            label: '${assignments.length} ASSIGNMENTS',
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                          loading: () => const AppBadge(
                            label: '...',
                            backgroundColor: Colors.transparent,
                          ),
                          error: (_, __) => const AppBadge(
                            label: 'ERROR',
                            backgroundColor: Colors.transparent,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Icon(
                Icons.chevron_right_rounded,
                size: 20,
                color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ],
          ),
        ),
      ),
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
