import 'package:aidbridge/core/widgets/app_confirm_dialog.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/core/widgets/app_section_header.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/contacts/presentation/contact_form_sheet.dart';
import 'package:aidbridge/features/contacts/providers/contacts_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ContactsPage extends ConsumerWidget {
  const ContactsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final contactsAsync = ref.watch(contactsControllerProvider);
    final session = ref.watch(sessionProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppSectionHeader(
          title: 'Emergency contacts',
          subtitle:
              'Keep personal and hotline contacts saved securely in the cloud.',
          action: FilledButton.icon(
            onPressed: () async {
              if (session == null) {
                return;
              }
              final result = await showModalBottomSheet(
                context: context,
                isScrollControlled: true,
                builder: (_) => ContactFormSheet(ownerUserId: session.userId),
              );
              if (result != null) {
                await ref
                    .read(contactsControllerProvider.notifier)
                    .saveContact(
                      result,
                      actorUserId: session.userId,
                      actorName: session.userName,
                    );
              }
            },
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add contact'),
          ),
        ),
        const SizedBox(height: 16),
        Expanded(
          child: contactsAsync.when(
            data: (contacts) {
              if (contacts.isEmpty) {
                return const AppEmptyState(
                  icon: Icons.contact_phone_rounded,
                  title: 'No contacts saved',
                  message:
                      'Add a hotline or trusted contact for quick access during emergencies.',
                );
              }
              return ListView.separated(
                itemCount: contacts.length,
                padding: const EdgeInsets.only(bottom: 24),
                separatorBuilder: (_, __) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final contact = contacts[index];
                  final theme = Theme.of(context);
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: theme.dividerColor, width: 0.8),
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.secondary.withValues(alpha: 0.1),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            contact.isPrimary ? Icons.star_rounded : Icons.person_rounded,
                            size: 24,
                            color: theme.colorScheme.secondary,
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                contact.name,
                                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                '${contact.relation} • ${contact.phoneNumber}',
                                style: theme.textTheme.bodySmall,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              if (contact.notes.isNotEmpty) ...[
                                const SizedBox(height: 4),
                                Text(
                                  contact.notes,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    fontStyle: FontStyle.italic,
                                    color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ],
                          ),
                        ),
                        if (session != null) ...[
                          IconButton(
                            onPressed: () async {
                              final result = await showModalBottomSheet(
                                context: context,
                                isScrollControlled: true,
                                builder: (_) => ContactFormSheet(
                                  existing: contact,
                                  ownerUserId: session.userId,
                                ),
                              );
                              if (result != null) {
                                await ref
                                    .read(contactsControllerProvider.notifier)
                                    .saveContact(
                                      result,
                                      actorUserId: session.userId,
                                      actorName: session.userName,
                                    );
                              }
                            },
                            icon: const Icon(Icons.edit_outlined, size: 20),
                            tooltip: 'Edit',
                          ),
                          IconButton(
                            onPressed: () async {
                              final confirmed = await AppConfirmDialog.show(
                                context,
                                title: 'Delete contact?',
                                message: 'This removes the contact from your account.',
                              );
                              if (!confirmed) return;
                              await ref.read(contactsControllerProvider.notifier).deleteContact(
                                    contact,
                                    actorUserId: session.userId,
                                    actorName: session.userName,
                                  );
                            },
                            icon: const Icon(Icons.delete_outline_rounded, size: 20),
                            color: theme.colorScheme.error,
                            tooltip: 'Delete',
                          ),
                        ],
                      ],
                    ),
                  );
                },
              );
            },
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, stack) =>
                Center(child: Text('Error loading contacts: $err')),
          ),
        ),
      ],
    );
  }
}
