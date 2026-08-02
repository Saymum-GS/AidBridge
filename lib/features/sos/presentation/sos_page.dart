import 'package:aidbridge/app/constants/bangladesh_constants.dart';
import 'package:aidbridge/core/widgets/app_confirm_dialog.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/sos/providers/sos_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SosPage extends ConsumerStatefulWidget {
  const SosPage({super.key});

  @override
  ConsumerState<SosPage> createState() => _SosPageState();
}

class _SosPageState extends ConsumerState<SosPage> {
  final _locationController = TextEditingController(
    text: 'Near local road / landmark',
  );
  final _descriptionController = TextEditingController(
    text:
        'Immediate help needed. This is a demo SOS for classroom presentation.',
  );
  String _neighborhood = BangladeshConstants.neighborhoods.first;

  @override
  void dispose() {
    _locationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _triggerSos() async {
    final confirmed = await AppConfirmDialog.show(
      context,
      title: 'Trigger SOS?',
      message: 'This will create a linked critical incident in local storage.',
      confirmLabel: 'Trigger SOS',
    );
    if (!confirmed) {
      return;
    }
    await ref
        .read(sosControllerProvider.notifier)
        .triggerSos(
          location: _locationController.text.trim(),
          neighborhood: _neighborhood,
          description: _descriptionController.text.trim(),
        );
    if (!mounted) {
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'SOS recorded locally and linked to a critical incident.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(currentUserProvider);
    final isLoading = ref.watch(sosControllerProvider);
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Emergency SOS',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w900,
                  letterSpacing: -1,
                ),
          ),
          const SizedBox(height: 8),
          Text(
            'Use this for urgent escalation. AidBridge will create a critical incident entry synced to the cloud.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
          ),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(24),
              border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
            ),
            child: Column(
              children: [
                Container(
                  width: 80,
                  height: 80,
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.error.withValues(alpha: 0.1),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.sos_rounded,
                    size: 40,
                    color: Theme.of(context).colorScheme.error,
                  ),
                ),
                const SizedBox(height: 24),
                Text(
                  user?.fullName ?? 'Unknown User',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w800,
                      ),
                ),
                const SizedBox(height: 32),
                TextField(
                  controller: _locationController,
                  decoration: const InputDecoration(
                    labelText: 'Current location',
                    prefixIcon: Icon(Icons.location_on_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 16),
                DropdownButtonFormField<String>(
                  value: _neighborhood,
                  decoration: const InputDecoration(
                    labelText: 'Neighborhood',
                    prefixIcon: Icon(Icons.map_outlined, size: 20),
                  ),
                  items: BangladeshConstants.neighborhoods
                      .map(
                        (item) => DropdownMenuItem(value: item, child: Text(item)),
                      )
                      .toList(),
                  onChanged: (value) => setState(() => _neighborhood = value!),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _descriptionController,
                  minLines: 3,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Situation summary',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 32),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.error,
                      foregroundColor: Theme.of(context).colorScheme.onError,
                      padding: const EdgeInsets.symmetric(vertical: 18),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    onPressed: isLoading ? null : _triggerSos,
                    icon: const Icon(Icons.notification_important_rounded),
                    label: Text(
                      isLoading ? 'Sending...' : 'Trigger SOS',
                      style: const TextStyle(fontWeight: FontWeight.w800, letterSpacing: 0.5),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
