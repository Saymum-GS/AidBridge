import 'package:aidbridge/core/models/shelter.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('available slots are derived from capacity and occupancy', () {
    final shelter = Shelter(
      id: 'shelter_1',
      name: 'Mirpur Community Care Hub',
      address: 'Section 11 civic center, Mirpur, Dhaka',
      neighborhood: 'Mirpur',
      contactPerson: 'Ward support desk',
      phoneNumber: '+8801722444001',
      capacity: 140,
      occupancy: 88,
      status: ShelterStatus.open,
      notes: 'Preview shelter.',
      isDemoData: true,
      updatedAt: DateTime(2026, 4, 22, 12),
    );

    expect(shelter.availableSlots, 52);
    expect(shelter.status.label, 'Open');
  });
}
