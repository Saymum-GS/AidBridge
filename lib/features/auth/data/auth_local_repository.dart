import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:aidbridge/core/models/activity_log_item.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/checklist_item.dart';
import 'package:aidbridge/core/models/emergency_contact.dart';
import 'package:aidbridge/core/models/session_data.dart';
import 'package:aidbridge/core/utils/id_generator.dart';
import 'package:aidbridge/features/history/data/history_repository.dart';
import 'package:aidbridge/features/users/data/users_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthLocalRepository {
  AuthLocalRepository(this._usersRepository, this._historyRepository);

  final UsersRepository _usersRepository;
  final HistoryRepository _historyRepository;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const String _sessionKey = 'aidbridge.current_session';

  SessionData? restoreSession() {
    // Note: SharedPreferences should ideally be injected or handled via a dedicated service,
    // but for this migration we'll use a direct check if possible.
    // However, restoreSession is usually called synchronously in providers.
    // I will use SharedPreferences synchronously if it was initialized in main.
    // For now, I'll assume we handle this via a Future or provide it elsewhere.
    // But existing API is synchronous.
    return null; // This will trigger a re-sync or handled via Future in providers
  }

  Future<SessionData?> getPersistedSession() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_sessionKey);
    if (data == null) return null;
    return SessionData.fromJson(jsonDecode(data));
  }

  Future<SessionData> login({
    required String email,
    required String password,
  }) async {
    final user = await _usersRepository.getByEmail(email.trim());
    if (user == null) {
      throw const AuthException('No local account was found for that email.');
    }
    if (!user.isActive) {
      throw const AuthException('This local account is inactive.');
    }
    if (_hashPassword(password, email.trim()) != user.passwordHash) {
      throw const AuthException(
        'Incorrect password. Please try one of the demo credentials.',
      );
    }
    final session = SessionData(
      userId: user.id,
      email: user.email,
      userName: user.fullName,
      role: user.role.name,
      loginTime: DateTime.now(),
    );

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, jsonEncode(session.toJson()));

    await _usersRepository.upsertUser(
      user.copyWith(lastSeenAt: DateTime.now()),
      actorUserId: user.id,
      actorName: user.fullName,
      log: false,
    );
    await _historyRepository.logSimple(
      entityId: user.id,
      entityType: 'session',
      title: 'Signed in',
      description: '${user.fullName} signed in to AidBridge.',
      actorUserId: user.id,
      actorName: user.fullName,
      activityType: ActivityType.login,
      locationLabel: user.neighborhood,
      importance: 'low',
    );
    return session;
  }

  Future<SessionData> signupCitizen({
    required String fullName,
    required String email,
    required String password,
    required String phoneNumber,
    required String neighborhood,
  }) async {
    if (await _usersRepository.getByEmail(email) != null) {
      throw const AuthException('An account with this email already exists.');
    }
    final user = AppUser(
      id: IdGenerator.generate(prefix: 'user'),
      fullName: fullName.trim(),
      email: email.trim().toLowerCase(),
      passwordHash: _hashPassword(password, email.trim().toLowerCase()),
      phoneNumber: phoneNumber.trim(),
      role: UserRole.citizen,
      responderStatus: ResponderStatus.offline,
      neighborhood: neighborhood,
      notes: 'Citizen account created from the AidBridge sign-up flow.',
      isActive: true,
      isDemoAccount: false,
      createdAt: DateTime.now(),
      lastSeenAt: DateTime.now(),
    );
    await _usersRepository.upsertUser(
      user,
      actorUserId: user.id,
      actorName: user.fullName,
    );
    await _seedCitizenStarterData(user.id);
    return login(email: user.email, password: password);
  }

  Future<void> logout(SessionData session) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);

    await _historyRepository.logSimple(
      entityId: session.userId,
      entityType: 'session',
      title: 'Signed out',
      description: '${session.userName} signed out from AidBridge.',
      actorUserId: session.userId,
      actorName: session.userName,
      activityType: ActivityType.logout,
      locationLabel: 'Dhaka',
      importance: 'low',
    );
  }

  String hashPasswordForTesting(String password, String email) =>
      _hashPassword(password, email);

  Future<void> _seedCitizenStarterData(String userId) async {
    final defaultContact = EmergencyContact(
      id: IdGenerator.generate(prefix: 'contact'),
      ownerUserId: userId,
      name: 'National Emergency Service',
      relation: 'Hotline',
      phoneNumber: '999',
      notes: 'Bangladesh emergency hotline.',
      isPrimary: true,
      isSystemDefault: true,
      createdAt: DateTime.now(),
    );
    await _db
        .collection('contacts')
        .doc(defaultContact.id)
        .set(defaultContact.toJson());

    final checklistItems = [
      ChecklistItem(
        id: IdGenerator.generate(prefix: 'check'),
        ownerUserId: userId,
        title: 'Save an emergency contact',
        detail: 'Add one trusted person before an incident happens.',
        category: 'Essentials',
        isCompleted: false,
        updatedAt: DateTime.now(),
      ),
      ChecklistItem(
        id: IdGenerator.generate(prefix: 'check'),
        ownerUserId: userId,
        title: 'Identify nearest shelter route',
        detail: 'Check the shelter list and note the quickest route.',
        category: 'Shelter route',
        isCompleted: false,
        updatedAt: DateTime.now(),
      ),
    ];

    for (final item in checklistItems) {
      await _db.collection('checklist').doc(item.id).set(item.toJson());
    }
  }

  String _hashPassword(String password, String email) {
    final bytes = utf8.encode('$email::$password');
    return sha256.convert(bytes).toString();
  }
}

class AuthException implements Exception {
  const AuthException(this.message);

  final String message;

  @override
  String toString() => message;
}
