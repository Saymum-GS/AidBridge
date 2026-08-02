import 'dart:convert';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:aidbridge/core/models/session_data.dart';
import 'package:aidbridge/core/services/local_bootstrap_service.dart';
import 'package:aidbridge/features/users/providers/users_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class SessionController extends Notifier<SessionData?> {
  static const String _sessionKey = 'current_session';

  @override
  SessionData? build() {
    final prefs = LocalBootstrapService.preferences;
    final data = prefs.getString(_sessionKey);
    if (data == null) {
      return null;
    }
    return SessionData.fromJson(jsonDecode(data));
  }

  void setSession(SessionData? session) {
    state = session;
  }

  void clear() {
    state = null;
  }
}

final sessionProvider = NotifierProvider<SessionController, SessionData?>(
  SessionController.new,
);

final currentUserProvider = Provider<AppUser?>((ref) {
  final session = ref.watch(sessionProvider);
  if (session == null) {
    return null;
  }
  // Read from controller (reactive list) instead of repository directly,
  // so profile and current user info updates immediately after edits.
  final usersAsync = ref.watch(usersControllerProvider);
  return usersAsync.asData?.value
      .where((u) => u.id == session.userId)
      .firstOrNull;
});
