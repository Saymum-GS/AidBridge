import 'package:aidbridge/core/models/shelter.dart';
import 'package:aidbridge/features/history/providers/history_provider.dart';
import 'package:aidbridge/features/shelters/data/shelters_repository.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

final sheltersRepositoryProvider = Provider<SheltersRepository>((ref) {
  return SheltersRepository(ref.watch(historyRepositoryProvider));
});

final sheltersSearchQueryProvider = StateProvider<String>((ref) => '');

class SheltersController extends StreamNotifier<List<Shelter>> {
  @override
  Stream<List<Shelter>> build() {
    return ref.watch(sheltersRepositoryProvider).watchAll();
  }

  Future<void> saveShelter(
    Shelter shelter, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(sheltersRepositoryProvider)
        .upsert(shelter, actorUserId: actorUserId, actorName: actorName);
  }

  Future<void> deleteShelter(
    Shelter shelter, {
    required String actorUserId,
    required String actorName,
  }) async {
    await ref
        .read(sheltersRepositoryProvider)
        .delete(shelter, actorUserId: actorUserId, actorName: actorName);
  }
}

final sheltersControllerProvider =
    StreamNotifierProvider<SheltersController, List<Shelter>>(
      SheltersController.new,
    );

final filteredSheltersProvider = Provider<AsyncValue<List<Shelter>>>((ref) {
  final sheltersAsync = ref.watch(sheltersControllerProvider);
  final query = ref.watch(sheltersSearchQueryProvider).trim().toLowerCase();

  return sheltersAsync.whenData(
    (shelters) => shelters.where((shelter) {
      return query.isEmpty ||
          shelter.name.toLowerCase().contains(query) ||
          shelter.neighborhood.toLowerCase().contains(query) ||
          shelter.address.toLowerCase().contains(query);
    }).toList(),
  );
});
