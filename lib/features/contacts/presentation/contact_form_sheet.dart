import 'package:aidbridge/core/models/emergency_contact.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/core/utils/validators.dart';
import 'package:flutter/material.dart';

class ContactFormSheet extends StatefulWidget {
  const ContactFormSheet({super.key, this.existing, required this.ownerUserId});

  final EmergencyContact? existing;
  final String ownerUserId;

  @override
  State<ContactFormSheet> createState() => _ContactFormSheetState();
}

class _ContactFormSheetState extends State<ContactFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _relationController;
  late final TextEditingController _phoneController;
  late final TextEditingController _notesController;
  bool _isPrimary = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.existing?.name ?? '');
    _relationController = TextEditingController(
      text: widget.existing?.relation ?? '',
    );
    _phoneController = TextEditingController(
      text: widget.existing?.phoneNumber ?? '',
    );
    _notesController = TextEditingController(
      text: widget.existing?.notes ?? '',
    );
    _isPrimary = widget.existing?.isPrimary ?? false;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _relationController.dispose();
    _phoneController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    Navigator.of(context).pop(
      EmergencyContact(
        id: widget.existing?.id ?? IdGenerator.generate(prefix: 'contact'),
        ownerUserId: widget.ownerUserId,
        name: _nameController.text.trim(),
        relation: _relationController.text.trim(),
        phoneNumber: _phoneController.text.trim(),
        notes: _notesController.text.trim(),
        isPrimary: _isPrimary,
        isSystemDefault: widget.existing?.isSystemDefault ?? false,
        createdAt: widget.existing?.createdAt ?? DateTime.now(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              widget.existing == null
                  ? 'Add emergency contact'
                  : 'Edit emergency contact',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Name'),
              validator: (value) => Validators.requiredField(value, 'Name'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _relationController,
              decoration: const InputDecoration(labelText: 'Relation'),
              validator: (value) => Validators.requiredField(value, 'Relation'),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(labelText: 'Phone number'),
              validator: (value) =>
                  Validators.bangladeshPhone(value, allowHotline: true),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: _notesController,
              decoration: const InputDecoration(labelText: 'Notes'),
            ),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              value: _isPrimary,
              onChanged: (value) => setState(() => _isPrimary = value),
              title: const Text('Mark as primary'),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: _submit,
              icon: const Icon(Icons.save_rounded),
              label: const Text('Save contact'),
            ),
          ],
        ),
      ),
    );
  }
}
