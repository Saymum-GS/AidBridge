import 'package:aidbridge/app/constants/app_constants.dart';
import 'package:aidbridge/features/auth/presentation/widgets/auth_stage.dart';
import 'package:aidbridge/features/auth/providers/auth_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

class LoginPage extends ConsumerStatefulWidget {
  const LoginPage({super.key});

  @override
  ConsumerState<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }
    final success = await ref
        .read(authControllerProvider.notifier)
        .login(
          email: _emailController.text,
          password: _passwordController.text,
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
      eyebrow: 'AidBridge access',
      title: 'Community response with a steadier interface.',
      subtitle:
          'Review alerts, shelters, incident queues, and field handoffs from a calmer workspace designed for Bangladesh-focused coordination.',
      highlights: const [
        AuthHighlight(
          icon: Icons.campaign_rounded,
          title: 'Trusted alerts',
          detail:
              'Share timely warnings and guidance without losing the signal in visual noise.',
        ),
        AuthHighlight(
          icon: Icons.home_work_rounded,
          title: 'Shelter routing',
          detail:
              'Track open capacity, intake pressure, and safer routes for families who need support.',
        ),
        AuthHighlight(
          icon: Icons.groups_rounded,
          title: 'Responder flow',
          detail:
              'Move assignments between admin, coordinator, responder, and citizen roles with the same logic already in place.',
        ),
      ],
      form: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Welcome back',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 10),
            Text(
              'Sign in with your AidBridge account to continue.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 24),
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                labelText: 'Email',
                prefixIcon: Icon(Icons.mail_outline_rounded),
              ),
              validator: (value) => value == null || value.trim().isEmpty
                  ? 'Email is required.'
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: const InputDecoration(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline_rounded),
              ),
              validator: (value) => value == null || value.length < 6
                  ? 'Enter a valid password.'
                  : null,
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
                icon: const Icon(Icons.arrow_forward_rounded),
                label: Text(authState.isLoading ? 'Signing in...' : 'Sign in'),
              ),
            ),
            const SizedBox(height: 10),
            TextButton(
              onPressed: () => context.go('/signup'),
              child: const Text('Create a citizen account'),
            ),
          ],
        ),
      ),
    );
  }
}
