import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/dashboard/presentation/admin_dashboard_page.dart';
import 'package:aidbridge/features/dashboard/presentation/citizen_dashboard_page.dart';
import 'package:aidbridge/features/dashboard/presentation/coordinator_dashboard_page.dart';
import 'package:aidbridge/features/dashboard/presentation/responder_dashboard_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class DashboardRouterPage extends ConsumerWidget {
  const DashboardRouterPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(currentUserProvider);
    switch (user?.role ?? UserRole.citizen) {
      case UserRole.admin:
        return const AdminDashboardPage();
      case UserRole.coordinator:
        return const CoordinatorDashboardPage();
      case UserRole.responder:
        return const ResponderDashboardPage();
      case UserRole.citizen:
        return const CitizenDashboardPage();
    }
  }
}
