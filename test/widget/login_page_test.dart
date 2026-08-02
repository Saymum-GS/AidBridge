import 'package:aidbridge/features/auth/presentation/login_page.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('login page shows the new quick access actions', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: MaterialApp(home: LoginPage())),
    );

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Quick access'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
    expect(find.text('Citizen'), findsOneWidget);
  });
}
