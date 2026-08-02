import 'package:aidbridge/app/router/route_guards.dart';
import 'package:aidbridge/core/models/app_user.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('admin can access users and citizen cannot', () {
    expect(roleCanAccessPath(UserRole.admin, '/users'), isTrue);
    expect(roleCanAccessPath(UserRole.citizen, '/users'), isFalse);
  });

  test('citizen and responder can both access sos', () {
    expect(roleCanAccessPath(UserRole.citizen, '/sos'), isTrue);
    expect(roleCanAccessPath(UserRole.responder, '/sos'), isTrue);
  });
}
