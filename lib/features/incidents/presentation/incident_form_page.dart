import 'package:aidbridge/app/constants/bangladesh_constants.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/core/utils/validators.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class IncidentFormPage extends ConsumerStatefulWidget {
  const IncidentFormPage({super.key, this.incidentId});

  final String? incidentId;

  @override
  ConsumerState<IncidentFormPage> createState() => _IncidentFormPageState();
}

class _IncidentFormPageState extends ConsumerState<IncidentFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();
  final _contactPhoneController = TextEditingController();
  final _affectedPeopleController = TextEditingController(text: '1');
  String _neighborhood = BangladeshConstants.neighborhoods.first;
  IncidentCategory _category = IncidentCategory.flood;
  IncidentStatus _status = IncidentStatus.reported;
  IncidentPriority _priority = IncidentPriority.medium;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.incidentId != null) {
      _loadIncident();
    }
  }

  Future<void> _loadIncident() async {
    final incident = await ref
        .read(incidentsRepositoryProvider)
        .getById(widget.incidentId!);
    if (incident != null && mounted) {
      setState(() {
        _titleController.text = incident.title;
        _descriptionController.text = incident.description;
        _locationController.text = incident.location;
        _contactPhoneController.text = incident.contactPhone;
        _affectedPeopleController.text = incident.affectedPeople.toString();
        _neighborhood = incident.neighborhood;
        _category = incident.category;
        _status = incident.status;
        _priority = incident.priority;
      });
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _locationController.dispose();
    _contactPhoneController.dispose();
    _affectedPeopleController.dispose();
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

    final existing = widget.incidentId == null
        ? null
        : await ref
              .read(incidentsRepositoryProvider)
              .getById(widget.incidentId!);

    final incident = Incident(
      id: existing?.id ?? IdGenerator.generate(prefix: 'inc'),
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      location: _locationController.text.trim(),
      neighborhood: _neighborhood,
      category: _category,
      status: _status,
      priority: _priority,
      reportedByUserId: existing?.reportedByUserId ?? session.userId,
      assignedResponderId: existing?.assignedResponderId ?? '',
      createdAt: existing?.createdAt ?? DateTime.now(),
      updatedAt: DateTime.now(),
      affectedPeople: int.tryParse(_affectedPeopleController.text.trim()) ?? 1,
      contactPhone: _contactPhoneController.text.trim(),
      isSosLinked: existing?.isSosLinked ?? false,
      tags: existing?.tags ?? const [],
    );
    await ref
        .read(incidentsControllerProvider.notifier)
        .saveIncident(
          incident,
          actorUserId: session.userId,
          actorName: session.userName,
        );
    if (mounted) {
      context.go('/incidents/${incident.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          widget.incidentId == null ? 'Report New Incident' : 'Edit Incident Report',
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
                        'Incident Details',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _titleController,
                        decoration: const InputDecoration(
                          labelText: 'Short Description / Title',
                          prefixIcon: Icon(Icons.title_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Title'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descriptionController,
                        minLines: 4,
                        maxLines: 8,
                        decoration: const InputDecoration(
                          labelText: 'Full Incident Details',
                          alignLabelWithHint: true,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 100),
                            child: Icon(Icons.description_rounded, size: 20),
                          ),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Description'),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Location Information',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _locationController,
                        decoration: const InputDecoration(
                          labelText: 'Specific Address / Landmark',
                          prefixIcon: Icon(Icons.location_on_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Location'),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _neighborhood,
                        decoration: const InputDecoration(
                          labelText: 'Area Neighborhood',
                          prefixIcon: Icon(Icons.map_rounded, size: 20),
                        ),
                        items: BangladeshConstants.neighborhoods
                            .map(
                              (item) => DropdownMenuItem(value: item, child: Text(item)),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _neighborhood = value!),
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
                                    Expanded(child: _buildCategoryDropdown()),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildPriorityDropdown()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildCategoryDropdown(),
                                    const SizedBox(height: 16),
                                    _buildPriorityDropdown(),
                                  ],
                                );
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<IncidentStatus>(
                        value: _status,
                        decoration: const InputDecoration(
                          labelText: 'Current Status',
                          prefixIcon: Icon(Icons.info_rounded, size: 20),
                        ),
                        items: IncidentStatus.values
                            .map(
                              (item) => DropdownMenuItem(value: item, child: Text(item.label)),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _status = value!),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Contact & Impact',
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
                                    Expanded(child: _buildPhoneField()),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildAffectedField()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildPhoneField(),
                                    const SizedBox(height: 16),
                                    _buildAffectedField(),
                                  ],
                                );
                        },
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
                            _isSaving ? 'Submitting Report...' : 'Submit Incident Report',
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

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<IncidentCategory>(
      value: _category,
      decoration: const InputDecoration(
        labelText: 'Category',
        prefixIcon: Icon(Icons.category_rounded, size: 20),
      ),
      items: IncidentCategory.values
          .map(
            (item) => DropdownMenuItem(value: item, child: Text(item.label)),
          )
          .toList(),
      onChanged: (value) => setState(() => _category = value!),
    );
  }

  Widget _buildPriorityDropdown() {
    return DropdownButtonFormField<IncidentPriority>(
      value: _priority,
      decoration: const InputDecoration(
        labelText: 'Priority',
        prefixIcon: Icon(Icons.priority_high_rounded, size: 20),
      ),
      items: IncidentPriority.values
          .map(
            (item) => DropdownMenuItem(value: item, child: Text(item.label)),
          )
          .toList(),
      onChanged: (value) => setState(() => _priority = value!),
    );
  }

  Widget _buildPhoneField() {
    return TextFormField(
      controller: _contactPhoneController,
      decoration: const InputDecoration(
        labelText: 'Reporter Phone',
        prefixIcon: Icon(Icons.phone_rounded, size: 20),
      ),
      validator: Validators.bangladeshPhone,
    );
  }

  Widget _buildAffectedField() {
    return TextFormField(
      controller: _affectedPeopleController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'People Affected',
        prefixIcon: Icon(Icons.people_rounded, size: 20),
      ),
    );
  }
}
