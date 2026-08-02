import 'package:aidbridge/core/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('initials use the first and last name fragments', () {
    final user = AppUser(
      id: 'user_1',
      fullName: 'Bornita Rahman',
      email: 'bornita@aidbridge.local',
      passwordHash: 'hash',
      phoneNumber: '+8801722001001',
      role: UserRole.admin,
      responderStatus: ResponderStatus.available,
      neighborhood: 'Dhanmondi',
      notes: '',
      isActive: true,
      isDemoAccount: true,
      createdAt: DateTime(2026, 1, 1),
      lastSeenAt: DateTime(2026, 1, 2),
    );

    expect(user.initials, 'BR');
    expect(user.role.label, 'Admin');
  });
}
