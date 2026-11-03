import 'package:flutter_test/flutter_test.dart';
import 'package:wryck_porto/posthog/posthog.dart';

void main() {
  test('missing PostHog configuration does not block startup', () async {
    if (PosthogEnv.projectToken.isNotEmpty && PosthogEnv.host.isNotEmpty) {
      return;
    }

    await expectLater(setupPostHog(), completes);
  });
}
