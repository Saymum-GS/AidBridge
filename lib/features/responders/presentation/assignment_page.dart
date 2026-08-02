import 'package:aidbridge/core/models/responder_assignment.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/core/widgets/app_empty_state.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/responders/providers/responders_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AssignmentPage extends ConsumerStatefulWidget {
  const AssignmentPage({super.key, required this.incidentId});

  final String incidentId;

  @override
  ConsumerState<AssignmentPage> createState() => _AssignmentPageState();
}

class _AssignmentPageState extends ConsumerState<AssignmentPage> {
  String? _selectedResponderId;
  AssignmentStatus _status = AssignmentStatus.assigned;
  final _noteController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final session = ref.read(sessionProvider);
    if (_selectedResponderId == null || session == null || _isSaving) {
      return;
    }
    setState(() => _isSaving = true);
    final assignment = ResponderAssignment(
      id: IdGenerator.generate(prefix: 'assign'),
      incidentId: widget.incidentId,
      responderUserId: _selectedResponderId!,
      coordinatorUserId: session.userId,
      status: _status,
      note: _noteController.text.trim().isEmpty
          ? 'No extra note provided.'
          : _noteController.text.trim(),
      assignedAt: DateTime.now(),
      updatedAt: DateTime.now(),
    );
    await ref
        .read(respondersControllerProvider.notifier)
        .assignIncident(assignment: assignment, actorName: session.userName);
    if (mounted) {
      context.go('/incidents/${widget.incidentId}');
    }
  }

  @override
  Widget build(BuildContext context) {
    final respondersAsync = ref.watch(respondersControllerProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Assign Incident')),
      body: respondersAsync.when(
        data: (responders) {
          if (responders.isEmpty) {
            return const AppEmptyState(
              icon: Icons.groups_rounded,
              title: 'No responders available',
              message:
                  'Create responder accounts first so incidents can be assigned.',
            );
          }

          _selectedResponderId ??= responders.first.id;

          return Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 640),
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Container(
                  decoration: BoxDecoration(
                    color: Theme.of(context).cardColor,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(32),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Dispatch Details',
                          style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.5,
                              ),
                        ),
                        const SizedBox(height: 32),
                        DropdownButtonFormField<String>(
                          value: _selectedResponderId,
                          decoration: const InputDecoration(
                            labelText: 'Responder',
                            prefixIcon: Icon(Icons.person_pin_rounded, size: 20),
                          ),
                          items: responders
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item.id,
                                  child: Text(
                                    '${item.fullName} • ${item.neighborhood}',
                                  ),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _selectedResponderId = value),
                        ),
                        const SizedBox(height: 20),
                        DropdownButtonFormField<AssignmentStatus>(
                          value: _status,
                          decoration: const InputDecoration(
                            labelText: 'Initial Assignment Status',
                            prefixIcon: Icon(Icons.pending_actions_rounded, size: 20),
                          ),
                          items: AssignmentStatus.values
                              .map(
                                (item) => DropdownMenuItem(
                                  value: item,
                                  child: Text(item.label),
                                ),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _status = value!),
                        ),
                        const SizedBox(height: 20),
                        TextField(
                          controller: _noteController,
                          minLines: 3,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Dispatch Note',
                            alignLabelWithHint: true,
                            prefixIcon: Padding(
                              padding: EdgeInsets.only(bottom: 60),
                              child: Icon(Icons.note_alt_rounded, size: 20),
                            ),
                          ),
                        ),
                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(16),
                              ),
                            ),
                            onPressed: _isSaving ? null : _save,
                            icon: _isSaving
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : const Icon(Icons.save_rounded),
                            label: Text(
                              _isSaving ? 'Dispatching...' : 'Confirm Dispatch',
                              style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, stack) =>
            Center(child: Text('Error loading responders: $err')),
      ),
    );
  }
}
