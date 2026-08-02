import 'package:cached_network_image/cached_network_image.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/core/widgets/app_badge.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_search_bar.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:go_router/go_router.dart';

class SheltersListPage extends ConsumerWidget {
  const SheltersListPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final sheltersAsync = ref.watch(filteredSheltersProvider);
    final user = ref.watch(currentUserProvider);
    final canManage =
        user != null &&
        (user.role == UserRole.admin || user.role == UserRole.coordinator);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Shelters and safe zones',
          subtitle: 'Dhaka-themed demo shelter capacity and support tracking.',
          action: canManage
              ? FilledButton.icon(
                  onPressed: () => context.go('/shelters/new'),
                  icon: const Icon(Icons.add_rounded),
                  label: const Text('Add shelter'),
                )
              : null,
        ),
        const SizedBox(height: 16),
        AppSearchBar(
          hintText: 'Search by shelter name or neighborhood',
          onChanged: (value) =>
              ref.read(sheltersSearchQueryProvider.notifier).state = value,
        ),
        const SizedBox(height: 16),
        Expanded(
          child: sheltersAsync.when(
            data: (shelters) {
              if (shelters.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.home_work_rounded,
                  title: 'No shelters found',
                  message: 'There are no shelters matching the current search.',
                );
              }
              return ListView.separated(
                itemCount: shelters.length,
                padding: const EdgeInsets.only(bottom: 24),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final shelter = shelters[index];
                  final theme = Theme.of(context);
                  return Container(
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.dividerColor, width: 0.8),
                    ),
                    child: InkWell(
                      onTap: () => context.go('/shelters/${shelter.id}'),
                      borderRadius: BorderRadius.circular(20),
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(14),
                              child: CachedNetworkImage(
                                imageUrl: 'https://images.unsplash.com/photo-1518780664697-55e3ad937233?q=80&w=200',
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
                                    shelter.name,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '${shelter.neighborhood} • ${shelter.address}',
                                    style: theme.textTheme.bodySmall,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 8),
                                  Row(
                                    children: [
                                      AppBadge(
                                        label: shelter.status.label.toUpperCase(),
                                        backgroundColor: _getStatusColor(shelter.status).withValues(alpha: 0.1),
                                      ),
                                      const SizedBox(width: 8),
                                      AppBadge(
                                        label: '${shelter.occupancy}/${shelter.capacity}',
                                        icon: Icons.people_outline_rounded,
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
              child: SpinKitFadingCircle(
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

  Color _getStatusColor(ShelterStatus status) {
    return switch (status) {
      ShelterStatus.open => Colors.green,
      ShelterStatus.full => Colors.red,
      ShelterStatus.closed => Colors.grey,
      ShelterStatus.maintenance => Colors.orange,
    };
  }
}
