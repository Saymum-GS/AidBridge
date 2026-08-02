import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/app/constants/app_constants.dart';
import 'package:aidbridge/app/constants/bangladesh_constants.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SeedService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<void> seedIfNeeded({required String version}) async {
    final prefs = await SharedPreferences.getInstance();
    final currentVersion = prefs.getString(AppConstants.seedVersionKey);

    if (currentVersion == version) {
      return;
    }

    final now = DateTime.now();

    // Seed Users
    final users = BangladeshConstants.seededUsers(now)
        .map(
          (user) => user.copyWith(
            passwordHash: _hashPassword(switch (user.email) {
              'bornita@aidbridge.local' => 'bridgeadmin',
              'farzana.ops@aidbridge.local' => 'coordready',
              'rifat.field@aidbridge.local' => 'fieldready',
              'nusrat.citizen@aidbridge.local' => 'citizengo',
              _ => 'support24',
            }, user.email),
          ),
        )
        .toList();

    for (final user in users) {
      await _db.collection('users').doc(user.id).set(user.toJson());
    }

    // Seed Incidents
    final incidents = BangladeshConstants.seededIncidents(now);
    for (final incident in incidents) {
      await _db.collection('incidents').doc(incident.id).set(incident.toJson());
    }

    // Seed Shelters
    final shelters = BangladeshConstants.seededShelters(now);
    for (final shelter in shelters) {
      await _db.collection('shelters').doc(shelter.id).set(shelter.toJson());
    }

    // Seed Alerts
    final alerts = BangladeshConstants.seededAlerts(now);
    for (final alert in alerts) {
      await _db.collection('alerts').doc(alert.id).set(alert.toJson());
    }

    // Seed Assignments
    final assignments = BangladeshConstants.seededAssignments(now);
    for (final assignment in assignments) {
      await _db
          .collection('assignments')
          .doc(assignment.id)
          .set(assignment.toJson());
    }

    // Seed Contacts
    final contacts = BangladeshConstants.seededContacts(now);
    for (final contact in contacts) {
      await _db.collection('contacts').doc(contact.id).set(contact.toJson());
    }

    // Seed Checklist
    final checklist = BangladeshConstants.seededChecklist(now);
    for (final item in checklist) {
      await _db.collection('checklist').doc(item.id).set(item.toJson());
    }

    // Seed History
    final history = BangladeshConstants.seededActivity(now);
    for (final item in history) {
      await _db.collection('activity_history').doc(item.id).set(item.toJson());
    }

    await prefs.setString(AppConstants.seedVersionKey, version);
  }

  String _hashPassword(String password, String email) {
    final bytes = utf8.encode('$email::$password');
    return sha256.convert(bytes).toString();
  }
}
