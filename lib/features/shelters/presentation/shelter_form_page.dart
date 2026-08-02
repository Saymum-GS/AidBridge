import 'package:aidbridge/app/constants/bangladesh_constants.dart';
import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/core/utils/validators.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class ShelterFormPage extends ConsumerStatefulWidget {
  const ShelterFormPage({super.key, this.shelterId});

  final String? shelterId;

  @override
  ConsumerState<ShelterFormPage> createState() => _ShelterFormPageState();
}

class _ShelterFormPageState extends ConsumerState<ShelterFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _addressController = TextEditingController();
  final _contactController = TextEditingController();
  final _phoneController = TextEditingController();
  final _capacityController = TextEditingController(text: '50');
  final _occupancyController = TextEditingController(text: '0');
  final _notesController = TextEditingController();
  String _neighborhood = BangladeshConstants.neighborhoods.first;
  ShelterStatus _status = ShelterStatus.open;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.shelterId != null) {
      _loadShelter();
    }
  }

  Future<void> _loadShelter() async {
    final shelter = await ref
        .read(sheltersRepositoryProvider)
        .getById(widget.shelterId!);
    if (shelter != null && mounted) {
      setState(() {
        _nameController.text = shelter.name;
        _addressController.text = shelter.address;
        _contactController.text = shelter.contactPerson;
        _phoneController.text = shelter.phoneNumber;
        _capacityController.text = shelter.capacity.toString();
        _occupancyController.text = shelter.occupancy.toString();
        _notesController.text = shelter.notes;
        _neighborhood = shelter.neighborhood;
        _status = shelter.status;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _contactController.dispose();
    _phoneController.dispose();
    _capacityController.dispose();
    _occupancyController.dispose();
    _notesController.dispose();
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

    final existing = widget.shelterId == null
        ? null
        : await ref.read(sheltersRepositoryProvider).getById(widget.shelterId!);

    final shelter = Shelter(
      id: existing?.id ?? IdGenerator.generate(prefix: 'shelter'),
      name: _nameController.text.trim(),
      address: _addressController.text.trim(),
      neighborhood: _neighborhood,
      contactPerson: _contactController.text.trim(),
      phoneNumber: _phoneController.text.trim(),
      capacity: int.tryParse(_capacityController.text.trim()) ?? 50,
      occupancy: int.tryParse(_occupancyController.text.trim()) ?? 0,
      status: _status,
      notes: _notesController.text.trim(),
      isDemoData: existing?.isDemoData ?? false,
      updatedAt: DateTime.now(),
    );
    await ref
        .read(sheltersControllerProvider.notifier)
        .saveShelter(
          shelter,
          actorUserId: session.userId,
          actorName: session.userName,
        );
    if (mounted) {
      context.go('/shelters/${shelter.id}');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(widget.shelterId == null ? 'Add Shelter' : 'Edit Shelter'),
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
                        'Shelter Information',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Shelter Name',
                          prefixIcon: Icon(Icons.home_work_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Shelter name'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _addressController,
                        decoration: const InputDecoration(
                          labelText: 'Full Address',
                          prefixIcon: Icon(Icons.location_on_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Address'),
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        value: _neighborhood,
                        decoration: const InputDecoration(
                          labelText: 'Neighborhood',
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
                        'Contact Details',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _contactController,
                        decoration: const InputDecoration(
                          labelText: 'Contact Person',
                          prefixIcon: Icon(Icons.person_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Contact person'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _phoneController,
                        decoration: const InputDecoration(
                          labelText: 'Phone Number',
                          prefixIcon: Icon(Icons.phone_rounded, size: 20),
                        ),
                        validator: Validators.bangladeshPhone,
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Capacity & Status',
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
                                    Expanded(child: _buildCapacityField()),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildOccupancyField()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildCapacityField(),
                                    const SizedBox(height: 16),
                                    _buildOccupancyField(),
                                  ],
                                );
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<ShelterStatus>(
                        value: _status,
                        decoration: const InputDecoration(
                          labelText: 'Operational Status',
                          prefixIcon: Icon(Icons.info_rounded, size: 20),
                        ),
                        items: ShelterStatus.values
                            .map(
                              (item) => DropdownMenuItem(value: item, child: Text(item.label)),
                            )
                            .toList(),
                        onChanged: (value) => setState(() => _status = value!),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        'Additional Notes',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _notesController,
                        minLines: 3,
                        maxLines: 5,
                        decoration: const InputDecoration(
                          labelText: 'Notes & Special Instructions',
                          alignLabelWithHint: true,
                          prefixIcon: Padding(
                            padding: EdgeInsets.only(bottom: 60),
                            child: Icon(Icons.note_alt_rounded, size: 20),
                          ),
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
                              : const Icon(Icons.save_rounded),
                          label: Text(
                            _isSaving ? 'Saving...' : 'Save Shelter Data',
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

  Widget _buildCapacityField() {
    return TextFormField(
      controller: _capacityController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Max Capacity',
        prefixIcon: Icon(Icons.people_rounded, size: 20),
      ),
    );
  }

  Widget _buildOccupancyField() {
    return TextFormField(
      controller: _occupancyController,
      keyboardType: TextInputType.number,
      decoration: const InputDecoration(
        labelText: 'Current Occupancy',
        prefixIcon: Icon(Icons.person_add_rounded, size: 20),
      ),
    );
  }
}
