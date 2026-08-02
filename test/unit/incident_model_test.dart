import 'package:aidbridge/core/models/incident.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('incident json round-trip preserves category and priority', () {
    final incident = Incident(
      id: 'inc_1',
      title: 'Flooded access road near Mirpur 10',
      description: 'Water has covered the lane.',
      location: 'Circle 10 service road',
      neighborhood: 'Mirpur',
      category: IncidentCategory.flood,
      status: IncidentStatus.dispatched,
      priority: IncidentPriority.high,
      reportedByUserId: 'user_citizen',
      assignedResponderId: 'user_resp',
      createdAt: DateTime(2026, 4, 22, 10),
      updatedAt: DateTime(2026, 4, 22, 11),
      affectedPeople: 12,
      contactPhone: '+8801722333001',
      isSosLinked: false,
      tags: const ['Flood', 'Access route'],
    );

    final restored = Incident.fromJson(incident.toJson());

    expect(restored.category, IncidentCategory.flood);
    expect(restored.priority, IncidentPriority.high);
    expect(restored.tags, contains('Access route'));
  });
}
