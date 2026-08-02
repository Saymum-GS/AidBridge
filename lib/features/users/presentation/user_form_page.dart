import 'package:aidbridge/app/constants/bangladesh_constants.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/core/utils/validators.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/auth/providers/auth_provider.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class UserFormPage extends ConsumerStatefulWidget {
  const UserFormPage({super.key, this.userId});

  final String? userId;

  @override
  ConsumerState<UserFormPage> createState() => _UserFormPageState();
}

class _UserFormPageState extends ConsumerState<UserFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _notesController = TextEditingController();
  String _neighborhood = BangladeshConstants.neighborhoods.first;
  UserRole _role = UserRole.citizen;
  ResponderStatus _responderStatus = ResponderStatus.available;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    if (widget.userId != null) {
      _loadUser();
    }
  }

  Future<void> _loadUser() async {
    final user = await ref
        .read(usersRepositoryProvider)
        .getById(widget.userId!);
    if (user != null && mounted) {
      setState(() {
        _nameController.text = user.fullName;
        _emailController.text = user.email;
        _phoneController.text = user.phoneNumber;
        _notesController.text = user.notes;
        _neighborhood = user.neighborhood;
        _role = user.role;
        _responderStatus = user.responderStatus;
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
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

    final existing = widget.userId == null
        ? null
        : await ref.read(usersRepositoryProvider).getById(widget.userId!);

    final passwordHash =
        existing?.passwordHash ??
        ref
            .read(authLocalRepositoryProvider)
            .hashPasswordForTesting(
              _passwordController.text.trim().isEmpty
                  ? 'demo123'
                  : _passwordController.text.trim(),
              _emailController.text.trim().toLowerCase(),
            );
    final user = AppUser(
      id: existing?.id ?? IdGenerator.generate(prefix: 'user'),
      fullName: _nameController.text.trim(),
      email: _emailController.text.trim().toLowerCase(),
      passwordHash: passwordHash,
      phoneNumber: _phoneController.text.trim(),
      role: _role,
      responderStatus: _responderStatus,
      neighborhood: _neighborhood,
      notes: _notesController.text.trim(),
      isActive: true,
      isDemoAccount: existing?.isDemoAccount ?? false,
      createdAt: existing?.createdAt ?? DateTime.now(),
      lastSeenAt: existing?.lastSeenAt ?? DateTime.now(),
    );
    await ref
        .read(usersControllerProvider.notifier)
        .saveUser(
          user,
          actorUserId: session.userId,
          actorName: session.userName,
        );
    if (mounted) {
      context.go('/users');
    }
  }

  @override
  Widget build(BuildContext context) {
    final editing = widget.userId != null;
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(editing ? 'Edit User' : 'New User Profile'),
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
                        'Personal Information',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w900,
                              letterSpacing: -0.5,
                            ),
                      ),
                      const SizedBox(height: 32),
                      TextFormField(
                        controller: _nameController,
                        decoration: const InputDecoration(
                          labelText: 'Full Name',
                          prefixIcon: Icon(Icons.person_rounded, size: 20),
                        ),
                        validator: (value) => Validators.requiredField(value, 'Full name'),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _emailController,
                        decoration: const InputDecoration(
                          labelText: 'Email Address',
                          prefixIcon: Icon(Icons.email_rounded, size: 20),
                        ),
                        validator: Validators.email,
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
                      if (!editing) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                            prefixIcon: Icon(Icons.lock_rounded, size: 20),
                            helperText: 'Default: demo123',
                          ),
                          validator: Validators.password,
                        ),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        'Role & Location',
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
                                    Expanded(child: _buildRoleDropdown()),
                                    const SizedBox(width: 16),
                                    Expanded(child: _buildNeighborhoodDropdown()),
                                  ],
                                )
                              : Column(
                                  children: [
                                    _buildRoleDropdown(),
                                    const SizedBox(height: 16),
                                    _buildNeighborhoodDropdown(),
                                  ],
                                );
                        },
                      ),
                      if (_role == UserRole.responder) ...[
                        const SizedBox(height: 16),
                        DropdownButtonFormField<ResponderStatus>(
                          value: _responderStatus,
                          decoration: const InputDecoration(
                            labelText: 'Responder Status',
                            prefixIcon: Icon(Icons.info_rounded, size: 20),
                          ),
                          items: ResponderStatus.values
                              .map(
                                (item) => DropdownMenuItem(value: item, child: Text(item.label)),
                              )
                              .toList(),
                          onChanged: (value) => setState(() => _responderStatus = value!),
                        ),
                      ],
                      const SizedBox(height: 32),
                      Text(
                        'Administrative Notes',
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
                          labelText: 'Internal Notes',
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
                            _isSaving ? 'Saving...' : 'Save User Profile',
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

  Widget _buildRoleDropdown() {
    return DropdownButtonFormField<UserRole>(
      value: _role,
      decoration: const InputDecoration(
        labelText: 'User Role',
        prefixIcon: Icon(Icons.badge_rounded, size: 20),
      ),
      items: UserRole.values
          .map(
            (item) => DropdownMenuItem(value: item, child: Text(item.label)),
          )
          .toList(),
      onChanged: (value) => setState(() => _role = value!),
    );
  }

  Widget _buildNeighborhoodDropdown() {
    return DropdownButtonFormField<String>(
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
    );
  }
}
