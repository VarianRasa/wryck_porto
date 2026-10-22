import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/controllers/portfolio_controller.dart';
import 'package:wryck_porto/services/firebase_portfolio_backend.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const channel = MethodChannel('posthog_flutter');
  final calls = <MethodCall>[];

  setUp(() {
    calls.clear();
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, (call) async {
          calls.add(call);
          return null;
        });
  });

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null);
  });

  test(
    'local draft sign-in does not identify supplied email to PostHog',
    () async {
      const suppliedEmail = 'visitor@example.test';
      final controller = PortfolioController();

      await controller.signIn(email: suppliedEmail, password: 'local-draft');

      expect(controller.user?.isLocalDraft, isTrue);
      expect(calls.where((call) => call.method == 'identify'), isEmpty);
      expect(calls.toString(), isNot(contains(suppliedEmail)));
      controller.dispose();
    },
  );

  test('Firebase identity omits email from PostHog properties', () async {
    const email = 'admin@example.test';
    final controller = PortfolioController(
      backend: _AuthenticatedBackend(email: email),
    );

    await controller.signIn(email: email, password: 'test-password');

    final identifyCalls = calls
        .where((call) => call.method == 'identify')
        .toList();
    expect(identifyCalls, hasLength(1));
    expect(identifyCalls.single.arguments, {'userId': 'firebase-test-uid'});
    expect(calls.toString(), isNot(contains(email)));
    controller.dispose();
  });
}

class _AuthenticatedBackend extends DisabledPortfolioBackend {
  _AuthenticatedBackend({required this.email});

  final String email;

  @override
  bool get isConfigured => true;

  @override
  Future<PortfolioAuthUser> signInWithEmail({
    required String email,
    required String password,
  }) async => PortfolioAuthUser(
    distinctId: 'firebase-test-uid',
    email: this.email,
    isLocalDraft: false,
  );
}
