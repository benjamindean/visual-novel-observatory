import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:visual_novel_observatory/auth/providers/auth_provider.dart';
import 'package:visual_novel_observatory/settings/screens/login/login_screen.dart';

import '../helpers/test_harness.dart';

void main() {
  testWidgets('repeated login presses start only one validation request', (
    tester,
  ) async {
    final auth = PendingAuthNotifier();

    await tester.pumpWidget(
      ProviderScope(
        overrides: [authProvider.overrideWith(() => auth)],
        child: testMaterialApp(const LoginScreen()),
      ),
    );
    await tester.enterText(find.byType(TextField), 'synthetic-test-token');
    final button = find.byType(ElevatedButton);

    await tester.ensureVisible(button);
    await tester.tap(button);
    await tester.tap(button);
    expect(auth.requests, 1);

    auth.result.completeError(Exception('Token rejected'));
    await tester.pumpAndSettle();
    expect(find.text('Token rejected'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}

class PendingAuthNotifier extends AuthNotifier {
  final result = Completer<void>();
  int requests = 0;

  @override
  Future<AuthState> build() async => const AuthState();

  @override
  Future<void> connect(String token) {
    requests++;

    return result.future;
  }
}
