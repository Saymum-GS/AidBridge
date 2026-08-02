import 'package:aidbridge/app/constants/app_constants.dart';
import 'package:aidbridge/core/services/local_bootstrap_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';

class OnboardingPage extends StatefulWidget {
  const OnboardingPage({super.key});

  @override
  State<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends State<OnboardingPage> {
  final PageController _controller = PageController();
  int _index = 0;

  final _items = const [
    _OnboardingItem(
      title: 'Raise support requests clearly',
      subtitle:
          'Create incident reports for flooding, fire risk, medical access, and other urgent community needs without fighting a noisy layout.',
      icon: Icons.report_problem_rounded,
      accent: 'Community reporting',
    ),
    _OnboardingItem(
      title: 'Coordinate shelters and field teams',
      subtitle:
          'Track available shelter space, route assignments, and role-based workflows from the same AidBridge workspace.',
      icon: Icons.groups_rounded,
      accent: 'Operational flow',
    ),
    _OnboardingItem(
      title: 'Keep readiness within reach',
      subtitle:
          'Use alerts, SOS, emergency contacts, and a personal checklist built around Bangladesh-focused emergency preparation.',
      icon: Icons.health_and_safety_rounded,
      accent: 'Everyday preparedness',
    ),
  ];

  Future<void> _finish() async {
    await LocalBootstrapService.preferences.setBool(
      AppConstants.onboardingSeenKey,
      true,
    );
    if (!mounted) {
      return;
    }
    context.go('/login');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [scheme.surfaceContainerLow, theme.scaffoldBackgroundColor],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -120,
              right: -50,
              child: Container(
                width: 260,
                height: 260,
                decoration: BoxDecoration(
                  color: scheme.secondaryContainer.withValues(alpha: 0.52),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              bottom: -140,
              left: -70,
              child: Container(
                width: 280,
                height: 280,
                decoration: BoxDecoration(
                  color: scheme.primaryContainer.withValues(alpha: 0.6),
                  shape: BoxShape.circle,
                ),
              ),
            ),
            SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.82),
                            borderRadius: BorderRadius.circular(999),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Text(
                            AppConstants.appName,
                            style: theme.textTheme.labelLarge?.copyWith(
                              color: scheme.primary,
                            ),
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: _finish,
                          child: const Text('Skip'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: Center(
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 860),
                          child: Card(
                            child: Padding(
                              padding: const EdgeInsets.all(24),
                              child: Column(
                                children: [
                                  Expanded(
                                    child: PageView.builder(
                                      controller: _controller,
                                      itemCount: _items.length,
                                      onPageChanged: (value) =>
                                          setState(() => _index = value),
                                      itemBuilder: (context, index) {
                                        final slide = _items[index];
                                        return Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Container(
                                                  width: 92,
                                                  height: 92,
                                                  decoration: BoxDecoration(
                                                    color:
                                                        scheme.primaryContainer,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          30,
                                                        ),
                                                  ),
                                                  child: Icon(
                                                    slide.icon,
                                                    size: 44,
                                                    color: scheme.primary,
                                                  ),
                                                )
                                                .animate()
                                                .fadeIn(duration: 450.ms)
                                                .scale(
                                                  begin: const Offset(
                                                    0.94,
                                                    0.94,
                                                  ),
                                                  end: const Offset(1, 1),
                                                ),
                                            const SizedBox(height: 24),
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 12,
                                                    vertical: 8,
                                                  ),
                                              decoration: BoxDecoration(
                                                color:
                                                    scheme.secondaryContainer,
                                                borderRadius:
                                                    BorderRadius.circular(999),
                                              ),
                                              child: Text(
                                                slide.accent,
                                                style: theme
                                                    .textTheme
                                                    .labelMedium
                                                    ?.copyWith(
                                                      color: scheme.secondary,
                                                    ),
                                              ),
                                            ),
                                            const SizedBox(height: 18),
                                            Text(
                                              slide.title,
                                              textAlign: TextAlign.center,
                                              style: theme
                                                  .textTheme
                                                  .headlineMedium,
                                            ),
                                            const SizedBox(height: 14),
                                            ConstrainedBox(
                                              constraints: const BoxConstraints(
                                                maxWidth: 560,
                                              ),
                                              child: Text(
                                                slide.subtitle,
                                                textAlign: TextAlign.center,
                                                style:
                                                    theme.textTheme.bodyLarge,
                                              ),
                                            ),
                                          ],
                                        );
                                      },
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: List.generate(
                                      _items.length,
                                      (index) => AnimatedContainer(
                                        duration: const Duration(
                                          milliseconds: 220,
                                        ),
                                        margin: const EdgeInsets.symmetric(
                                          horizontal: 4,
                                        ),
                                        width: _index == index ? 28 : 10,
                                        height: 10,
                                        decoration: BoxDecoration(
                                          color: _index == index
                                              ? scheme.primary
                                              : scheme.outlineVariant,
                                          borderRadius: BorderRadius.circular(
                                            999,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  SizedBox(
                                    width: double.infinity,
                                    child: FilledButton(
                                      onPressed: _index == _items.length - 1
                                          ? _finish
                                          : () => _controller.nextPage(
                                              duration: const Duration(
                                                milliseconds: 280,
                                              ),
                                              curve: Curves.easeOut,
                                            ),
                                      child: Text(
                                        _index == _items.length - 1
                                            ? 'Continue to sign in'
                                            : 'Next',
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
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingItem {
  const _OnboardingItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.accent,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final String accent;
}
