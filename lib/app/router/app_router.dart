import 'package:aidbridge/app/router/route_guards.dart';
import 'package:aidbridge/core/widgets/app_shell.dart';
import 'package:aidbridge/features/alerts/presentation/alert_detail_page.dart';
import 'package:aidbridge/features/alerts/presentation/alert_form_page.dart';
import 'package:aidbridge/features/alerts/presentation/alerts_list_page.dart';
import 'package:aidbridge/features/auth/presentation/access_denied_page.dart';
import 'package:aidbridge/features/auth/presentation/login_page.dart';
import 'package:aidbridge/features/auth/presentation/signup_page.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/checklist/presentation/checklist_page.dart';
import 'package:aidbridge/features/contacts/presentation/contacts_page.dart';
import 'package:aidbridge/features/dashboard/presentation/dashboard_router_page.dart';
import 'package:aidbridge/features/history/presentation/history_page.dart';
import 'package:aidbridge/features/incidents/presentation/incident_detail_page.dart';
import 'package:aidbridge/features/incidents/presentation/incident_form_page.dart';
import 'package:aidbridge/features/incidents/presentation/incidents_list_page.dart';
import 'package:aidbridge/features/profile/presentation/about_page.dart';
import 'package:aidbridge/features/profile/presentation/profile_page.dart';
import 'package:aidbridge/features/profile/presentation/settings_page.dart';
import 'package:aidbridge/features/responders/presentation/assignment_page.dart';
import 'package:aidbridge/features/responders/presentation/responder_detail_page.dart';
import 'package:aidbridge/features/responders/presentation/responders_list_page.dart';
import 'package:aidbridge/features/shelters/presentation/shelter_detail_page.dart';
import 'package:aidbridge/features/shelters/presentation/shelter_form_page.dart';
import 'package:aidbridge/features/shelters/presentation/shelters_list_page.dart';
import 'package:aidbridge/features/sos/presentation/sos_page.dart';
import 'package:aidbridge/features/users/presentation/user_form_page.dart';
import 'package:aidbridge/features/users/presentation/users_list_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

final _rootNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final session = ref.watch(sessionProvider);
  final currentUser = ref.watch(currentUserProvider);
  const publicRoutes = {
    '/login',
    '/signup',
    '/access-denied',
  };

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: '/login',
    redirect: (context, state) {
      final location = state.matchedLocation;
      final isPublic = publicRoutes.contains(location);
      if (session == null && !isPublic) {
        return '/login';
      }
      if (session != null && (location == '/login' || location == '/signup')) {
        return '/dashboard';
      }
      if (session != null && currentUser != null && !isPublic) {
        if (!roleCanAccessPath(currentUser.role, location)) {
          return '/access-denied';
        }
      }
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (_, __) => const LoginPage()),
      GoRoute(path: '/signup', builder: (_, __) => const SignupPage()),
      GoRoute(
        path: '/access-denied',
        builder: (_, __) => const AccessDeniedPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => AppShell(
          role: currentUser?.role,
          currentPath: state.matchedLocation,
          child: child,
        ),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (_, __) => const DashboardRouterPage(),
          ),
          GoRoute(
            path: '/incidents',
            builder: (_, __) => const IncidentsListPage(),
          ),
          GoRoute(
            path: '/incidents/:incidentId',
            builder: (_, state) => IncidentDetailPage(
              incidentId: state.pathParameters['incidentId']!,
            ),
          ),
          GoRoute(
            path: '/shelters',
            builder: (_, __) => const SheltersListPage(),
          ),
          GoRoute(
            path: '/shelters/:shelterId',
            builder: (_, state) => ShelterDetailPage(
              shelterId: state.pathParameters['shelterId']!,
            ),
          ),
          GoRoute(path: '/alerts', builder: (_, __) => const AlertsListPage()),
          GoRoute(
            path: '/alerts/:alertId',
            builder: (_, state) =>
                AlertDetailPage(alertId: state.pathParameters['alertId']!),
          ),
          GoRoute(
            path: '/responders',
            builder: (_, __) => const RespondersListPage(),
          ),
          GoRoute(
            path: '/responders/:responderId',
            builder: (_, state) => ResponderDetailPage(
              responderId: state.pathParameters['responderId']!,
            ),
          ),
          GoRoute(path: '/sos', builder: (_, __) => const SosPage()),
          GoRoute(path: '/contacts', builder: (_, __) => const ContactsPage()),
          GoRoute(
            path: '/checklist',
            builder: (_, __) => const ChecklistPage(),
          ),
          GoRoute(path: '/history', builder: (_, __) => const HistoryPage()),
          GoRoute(path: '/profile', builder: (_, __) => const ProfilePage()),
          GoRoute(path: '/users', builder: (_, __) => const UsersListPage()),
        ],
      ),
      GoRoute(
        path: '/incidents/new',
        builder: (_, __) => const IncidentFormPage(),
      ),
      GoRoute(
        path: '/incidents/:incidentId/edit',
        builder: (_, state) =>
            IncidentFormPage(incidentId: state.pathParameters['incidentId']),
      ),
      GoRoute(
        path: '/shelters/new',
        builder: (_, __) => const ShelterFormPage(),
      ),
      GoRoute(
        path: '/shelters/:shelterId/edit',
        builder: (_, state) =>
            ShelterFormPage(shelterId: state.pathParameters['shelterId']),
      ),
      GoRoute(path: '/alerts/new', builder: (_, __) => const AlertFormPage()),
      GoRoute(
        path: '/alerts/:alertId/edit',
        builder: (_, state) =>
            AlertFormPage(alertId: state.pathParameters['alertId']),
      ),
      GoRoute(
        path: '/responders/assign/:incidentId',
        builder: (_, state) =>
            AssignmentPage(incidentId: state.pathParameters['incidentId']!),
      ),
      GoRoute(path: '/users/new', builder: (_, __) => const UserFormPage()),
      GoRoute(
        path: '/users/:userId/edit',
        builder: (_, state) =>
            UserFormPage(userId: state.pathParameters['userId']),
      ),
      GoRoute(
        path: '/profile/settings',
        builder: (_, __) => const SettingsPage(),
      ),
      GoRoute(path: '/profile/about', builder: (_, __) => const AboutPage()),
    ],
  );
});
