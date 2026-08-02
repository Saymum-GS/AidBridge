import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/features/auth/providers/session_provider.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/incidents/providers/incidents_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SosController extends Notifier<bool> {
  @override
  bool build() => false;

  Future<void> triggerSos({
    required String location,
    required String neighborhood,
    required String description,
  }) async {
    final session = ref.read(sessionProvider);
    final user = ref.read(currentUserProvider);
    if (session == null || user == null) {
      return;
    }
    state = true;
    final incident = Incident(
      id: IdGenerator.generate(prefix: 'inc'),
      title: 'SOS from ${user.fullName}',
      description: description,
      location: location,
      neighborhood: neighborhood,
      category: IncidentCategory.medical,
      status: IncidentStatus.reported,
      priority: IncidentPriority.critical,
      reportedByUserId: user.id,
      assignedResponderId: '',
      createdAt: DateTime.now(),
      updatedAt: DateTime.now(),
      affectedPeople: 1,
      contactPhone: user.phoneNumber,
      isSosLinked: true,
      tags: const ['SOS', 'Citizen'],
    );
    await ref
        .read(incidentsRepositoryProvider)
        .upsert(
          incident,
          actorUserId: session.userId,
          actorName: session.userName,
        );
    await ref
        .read(historyRepositoryProvider)
        .logSimple(
          entityId: incident.id,
          entityType: 'sos',
          title: 'Citizen SOS triggered',
          description:
              'An SOS incident was created from the citizen dashboard.',
          actorUserId: session.userId,
          actorName: session.userName,
          activityType: ActivityType.sos,
          locationLabel: neighborhood,
          importance: 'critical',
        );
    state = false;
  }
}

final sosControllerProvider = NotifierProvider<SosController, bool>(
  SosController.new,
);
