import 'package:cached_network_image/cached_network_image.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/core/utils/date_utils.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_confirm_dialog.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ShelterDetailPage extends ConsumerWidget {
  const ShelterDetailPage({super.key, required this.shelterId});

  final String shelterId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheltersAsync = ref.watch(sheltersControllerProvider);
    final user = ref.watch(currentUserProvider);
    final session = ref.watch(sessionProvider);

    return sheltersAsync.when(
      data: (shelters) {
        final shelter = shelters.where((s) => s.id == shelterId).firstOrNull;
        if (shelter == null) {
          return const AppEmptyState(
            icon: Icons.error_outline_rounded,
            title: 'Shelter not found',
            message: 'This shelter information could not be retrieved.',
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
                title: shelter.name,
                subtitle: shelter.address,
                action: canManage
                    ? Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () =>
                                context.go('/shelters/${shelter.id}/edit'),
                            icon: const Icon(Icons.edit_rounded),
                            label: const Text('Edit'),
                          ),
                          if (session != null)
                            IconButton(
                              onPressed: () async {
                                final confirmed = await AppConfirmDialog.show(
                                  context,
                                  title: 'Delete Shelter?',
                                  message:
                                      'This will remove the shelter from the cloud directory.',
                                );
                                if (!confirmed) {
                                  return;
                                }
                                await ref
                                    .read(sheltersControllerProvider.notifier)
                                    .deleteShelter(
                                      shelter,
                                      actorUserId: session.userId,
                                      actorName: session.userName,
                                    );
                                if (context.mounted) {
                                  context.go('/shelters');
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
              ClipRRect(
                borderRadius: BorderRadius.circular(24),
                child: CachedNetworkImage(
                  imageUrl:
                      'https://images.unsplash.com/photo-1518780664697-55e3ad937233?q=80&w=800',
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
                      Icons.house_rounded,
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
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          AppBadge(
                            label: shelter.status.label.toUpperCase(),
                            backgroundColor: _getStatusColor(shelter.status).withValues(alpha: 0.1),
                          ),
                          const SizedBox(width: 8),
                          AppBadge(
                            label: '${shelter.occupancy}/${shelter.capacity} OCCUPIED',
                            backgroundColor: Theme.of(context).colorScheme.primary.withValues(alpha: 0.1),
                          ),
                        ],
                      ),
                      const SizedBox(height: 24),
                      _ShelterDetailItem(
                        icon: Icons.person_rounded,
                        label: 'Contact Person',
                        value: shelter.contactPerson,
                      ),
                      const SizedBox(height: 16),
                      _ShelterDetailItem(
                        icon: Icons.phone_rounded,
                        label: 'Phone Number',
                        value: shelter.phoneNumber,
                      ),
                      const SizedBox(height: 16),
                      _ShelterDetailItem(
                        icon: Icons.event_seat_rounded,
                        label: 'Available Slots',
                        value: '${shelter.availableSlots} remaining',
                      ),
                      if (shelter.notes.isNotEmpty) ...[
                        const SizedBox(height: 24),
                        const Divider(),
                        const SizedBox(height: 16),
                        Text(
                          'Additional Notes',
                          style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                              ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          shelter.notes,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                height: 1.6,
                                color: Theme.of(context).colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                      const SizedBox(height: 24),
                      Text(
                        'Last Updated: ${AppDateUtils.formatDateTime(shelter.updatedAt)}',
                        style: Theme.of(context).textTheme.labelSmall?.copyWith(
                              color: Theme.of(context).colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
                            ),
                      ),
                    ],
                  ),
                ),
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

  Color _getStatusColor(ShelterStatus status) {
    return switch (status) {
      ShelterStatus.open => Colors.green,
      ShelterStatus.full => Colors.red,
      ShelterStatus.closed => Colors.grey,
      ShelterStatus.maintenance => Colors.orange,
    };
  }
}

class _ShelterDetailItem extends StatelessWidget {
  const _ShelterDetailItem({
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
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primaryContainer.withAlpha(50),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(
            icon,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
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
