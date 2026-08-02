import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/core/utils/validators.dart';
import 'package:aidbridge/features/alerts/providers/alerts_provider.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class AlertFormPage extends ConsumerStatefulWidget {
  const AlertFormPage({super.key, this.alertId});

  final String? alertId;

  @override
  ConsumerState<AlertFormPage> createState() => _AlertFormPageState();
}

class _AlertFormPageState extends ConsumerState<AlertFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _messageController = TextEditingController();
  final _areaController = TextEditingController(text: 'Dhaka');
  AlertSeverity _severity = AlertSeverity.watch;
  AlertAudience _audience = AlertAudience.all;
  bool _isActive = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.alertId != null) {
      _loadAlert();
    }
  }

  Future<void> _loadAlert() async {
    final alert = await ref
        .read(alertsRepositoryProvider)
        .getById(widget.alertId!);
    if (alert != null && mounted) {
      setState(() {
        _titleController.text = alert.title;
        _messageController.text = alert.message;
        _areaController.text = alert.areaFocus;
        _severity = alert.severity;
        _audience = alert.audience;
        _isActive = alert.isActive;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _messageController.dispose();
    _areaController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate() || _isSaving) {
      return;
    }
    final session = ref.read(sessionProvider);
    if (session == null) {
      return;
    }
    setState(() => _isSaving = true);

    final existing = widget.alertId == null
        ? null
        : await ref.read(alertsRepositoryProvider).getById(widget.alertId!);

    final alert = AlertItem(
      id: existing?.id ?? IdGenerator.generate(prefix: 'alert'),
      title: _titleController.text.trim(),
      message: _messageController.text.trim(),
      severity: _severity,
      audience: _audience,
      areaFocus: _areaController.text.trim(),
      createdByUserId: existing?.createdByUserId ?? session.userId,
      createdAt: existing?.createdAt ?? DateTime.now(),
      isActive: _isActive,
      isDemoData: existing?.isDemoData ?? false,
    );
    await ref
        .read(alertsControllerProvider.notifier)
        .saveAlert(
          alert,
          actorUserId: session.userId,
          actorName: session.userName,
        );
    if (mounted) {
      context.go('/alerts/${alert.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          widget.alertId == null ? 'Broadcast Alert' : 'Edit Broadcast',
        ),
        centerTitle: false,
        elevation: 0,
        scrolledUnderElevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 800),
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
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Public Notification Details',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Alert Heading',
                          prefixIcon: Icon(Icons.campaign_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Title'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _messageController,
                        minLines: 4,
                        maxLines: 8,
                        decoration: const InputDecoration(
                          labelText: 'Main Message',
                          alignLabelWithHint: true,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 100),
                            child: Icon(Icons.description_rounded, size: 20),
                          ),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Message'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _areaController,
                        decoration: const InputDecoration(
                          labelText: 'Impacted Area',
                          prefixIcon: Icon(Icons.location_on_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Area focus'),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Classification',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 16),
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final isWide = constraints.maxWidth > 500;
                          return isWide
                              ? Row(
                                  children: [
                                    Expanded(child: _buildSeverityDropdown()),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildAudienceDropdown()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildSeverityDropdown(),
                                    const SizedBox(height: 16),
                                    _buildAudienceDropdown(),
                                  ],
                                );
                        },
                      ),
                      const SizedBox(height: 32),
                      Container(
                        decoration: BoxDecoration(
                          color: Theme.of(context).colorScheme.surfaceVariant.withValues(alpha: 0.3),
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: Theme.of(context).dividerColor, width: 0.8),
                        ),
                        child: SwitchListTile(
                          contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          value: _isActive,
                          onChanged: (value) => setState(() => _isActive = value),
                          title: Text(
                            'Publish Immediately',
                            style: Theme.of(context).textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.w800,
                                ),
                          ),
                          subtitle: Text(
                            'Inactive alerts are archived and not shown in public feeds.',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                          activeColor: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 48),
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
                              : const Icon(Icons.send_rounded),
                          label: Text(
                            _isSaving ? 'Broadcasting...' : 'Broadcast Alert',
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
        ),
      ),
    );
  }

  Widget _buildSeverityDropdown() {
    return DropdownButtonFormField<AlertSeverity>(
      value: _severity,
      decoration: const InputDecoration(
        labelText: 'Severity Level',
        prefixIcon: Icon(Icons.warning_amber_rounded, size: 20),
      ),
      items: AlertSeverity.values
          .map(
            (item) => DropdownMenuItem(value: item, child: Text(item.label)),
          )
          .toList(),
      onChanged: (value) => setState(() => _severity = value!),
    );
  }

  Widget _buildAudienceDropdown() {
    return DropdownButtonFormField<AlertAudience>(
      value: _audience,
      decoration: const InputDecoration(
        labelText: 'Target Audience',
        prefixIcon: Icon(Icons.people_rounded, size: 20),
      ),
      items: AlertAudience.values
          .map(
            (item) => DropdownMenuItem(value: item, child: Text(item.label)),
          )
          .toList(),
      onChanged: (value) => setState(() => _audience = value!),
    );
  }
}
