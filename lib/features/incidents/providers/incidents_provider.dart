import 'package:aidbridge/core/models/incident.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/incidents/data/incidents_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final incidentsRepositoryProvider = Provider<IncidentsRepository>((ref) {
  return IncidentsRepository(ref.watch(historyRepositoryProvider));
});

final incidentsSearchQueryProvider = StateProvider<String>((ref) => '');
final incidentsStatusFilterProvider = StateProvider<IncidentStatus?>(
  (ref) => null,
);

class IncidentsController extends StreamNotifier<List<Incident>> {
  @override
  Stream<List<Incident>> build() {
    return ref.watch(incidentsRepositoryProvider).watchAll();
  }

  Future<void> saveIncident(
    Incident incident, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(incidentsRepositoryProvider)
        .upsert(incident, actorUserId: actorUserId, actorName: actorName);
  }

  Future<void> deleteIncident(
    Incident incident, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(incidentsRepositoryProvider)
        .delete(incident, actorUserId: actorUserId, actorName: actorName);
  }
}

final incidentsControllerProvider =
    StreamNotifierProvider<IncidentsController, List<Incident>>(
      IncidentsController.new,
    );

final filteredIncidentsProvider = Provider<AsyncValue<List<Incident>>>((ref) {
  final incidentsAsync = ref.watch(incidentsControllerProvider);
  final query = ref.watch(incidentsSearchQueryProvider).trim().toLowerCase();
  final status = ref.watch(incidentsStatusFilterProvider);

  return incidentsAsync.whenData(
    (incidents) => incidents.where((incident) {
      final matchesQuery =
          query.isEmpty ||
          incident.title.toLowerCase().contains(query) ||
          incident.neighborhood.toLowerCase().contains(query) ||
          incident.category.label.toLowerCase().contains(query);
      final matchesStatus = status == null || incident.status == status;
      return matchesQuery && matchesStatus;
    }).toList(),
  );
});
