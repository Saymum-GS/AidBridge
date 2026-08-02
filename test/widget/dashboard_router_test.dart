import 'dart:async';

import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/alert_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/features/alerts/providers/alerts_provider.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/dashboard/presentation/dashboard_router_page.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:aidbridge/features/shelters/providers/shelters_provider.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:aidbridge/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _TestIncidentsController extends IncidentsController {
  _TestIncidentsController(this.items);

  final List<Incident> items;

  @override
  Stream<List<Incident>> build() => Stream.value(items);
}

class _TestUsersController extends UsersController {
  _TestUsersController(this.items);

  final List<AppUser> items;

  @override
  Stream<List<AppUser>> build() => Stream.value(items);
}

class _TestSheltersController extends SheltersController {
  _TestSheltersController(this.items);

  final List<Shelter> items;

  @override
  Stream<List<Shelter>> build() => Stream.value(items);
}

class _TestAlertsController extends AlertsController {
  _TestAlertsController(this.items);

  final List<AlertItem> items;

  @override
  Stream<List<AlertItem>> build() => Stream.value(items);
}

void main() {
  final adminUser = AppUser(
    id: 'admin',
    fullName: 'Bornita Rahman',
    email: 'bornita@aidbridge.local',
    passwordHash: '',
    phoneNumber: '+8801722001001',
    role: UserRole.admin,
    responderStatus: ResponderStatus.available,
    neighborhood: 'Dhanmondi',
    notes: '',
    isActive: true,
    isDemoAccount: true,
    createdAt: DateTime(2026, 4, 22),
    lastSeenAt: DateTime(2026, 4, 22),
  );

  testWidgets('dashboard router shows admin dashboard for admin role', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          currentUserProvider.overrideWith((ref) => adminUser),
          incidentsControllerProvider.overrideWith(
            () => _TestIncidentsController(const []),
          ),
          usersControllerProvider.overrideWith(
            () => _TestUsersController([adminUser]),
          ),
          sheltersControllerProvider.overrideWith(
            () => _TestSheltersController(const []),
          ),
          alertsControllerProvider.overrideWith(
            () => _TestAlertsController(const []),
          ),
          historyFeedProvider.overrideWith(
            (ref) => Stream.value(<ActivityLogItem>[]),
          ),
        ],
        child: const MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(body: DashboardRouterPage()),
        ),
      ),
    );

    await tester.pumpAndSettle();

    expect(find.text('Admin overview'), findsOneWidget);
  });
}
