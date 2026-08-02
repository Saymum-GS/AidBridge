import 'package:aidbridge/app/constants/bangladesh_constants.dart';
import 'package:aidbridge/core/utils/validators.dart';
import 'package:aidbridge/features/auth/presentation/widgets/auth_stage.dart';
import 'package:aidbridge/features/auth/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class SignupPage extends ConsumerStatefulWidget {
  const SignupPage({super.key});

  @override
  ConsumerState<SignupPage> createState() => _SignupPageState();
}

class _SignupPageState extends ConsumerState<SignupPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  String _neighborhood = BangladeshConstants.neighborhoods.first;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final success = await ref
        .read(authControllerProvider.notifier)
        .signupCitizen(
          fullName: _nameController.text,
          email: _emailController.text,
          password: _passwordController.text,
          phoneNumber: _phoneController.text,
          neighborhood: _neighborhood,
        );
    if (!mounted || !success) {
      return;
    }
    context.go('/dashboard');
  }

  @override
  Widget build(BuildContext context) {
    final authState = ref.watch(authControllerProvider);

    return AuthStage(
      eyebrow: 'Citizen account',
      title: 'Set up a personal AidBridge profile.',
      subtitle:
          'Create an account to report incidents, save trusted contacts, and keep your preparedness essentials available from the same calm workspace.',
      highlights: const [
        AuthHighlight(
          icon: Icons.person_add_alt_rounded,
          title: 'Fast citizen onboarding',
          detail:
              'Sign-up keeps the same validation and route flow while making the form easier to scan on mobile.',
        ),
        AuthHighlight(
          icon: Icons.sync_rounded,
          title: 'Prepared starter data',
          detail:
              'AidBridge creates your basic emergency contact and checklist items as soon as the account is ready.',
        ),
        AuthHighlight(
          icon: Icons.place_rounded,
          title: 'Bangladesh context',
          detail:
              'Neighborhood-aware setup keeps incident reporting and shelter routing closer to the communities you actually use.',
        ),
      ],
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Create your account',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              'Your profile is stored in AidBridge and immediately prepared for citizen reporting and emergency readiness.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Full name',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
              validator: (value) =>
                  Validators.requiredField(value, 'Full name'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: Validators.email,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _phoneController,
              decoration: const InputDecoration(
                labelText: 'Phone number',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: Validators.bangladeshPhone,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<String>(
              value: _neighborhood,
              decoration: const InputDecoration(
                labelText: 'Neighborhood',
                prefixIcon: Icon(Icons.location_on_outlined),
              ),
              items: BangladeshConstants.neighborhoods
                  .map(
                    (item) => DropdownMenuItem(value: item, child: Text(item)),
                  )
                  .toList(),
              onChanged: (value) => setState(() => _neighborhood = value!),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
              validator: Validators.password,
            ),
            if (authState.errorMessage != null) ...[
              const SizedBox(height: 12),
              Text(
                authState.errorMessage!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ],
            const SizedBox(height: 20),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: authState.isLoading ? null : _submit,
                icon: const Icon(Icons.person_add_alt_1_rounded),
                label: Text(
                  authState.isLoading
                      ? 'Creating account...'
                      : 'Create account',
                ),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go('/login'),
              child: const Text('Back to sign in'),
            ),
          ],
        ),
      ),
    );
  }
}
