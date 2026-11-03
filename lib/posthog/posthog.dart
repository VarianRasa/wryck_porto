import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class PosthogEnv {
  static const projectToken = String.fromEnvironment('POSTHOG_PROJECT_TOKEN');
  static const host = String.fromEnvironment('POSTHOG_HOST');
}

Future<void> setupPostHog() async {
  if (PosthogEnv.projectToken.isEmpty || PosthogEnv.host.isEmpty) {
    debugPrint(
      '[PostHog] Analytics disabled. Set POSTHOG_PROJECT_TOKEN and '
      'POSTHOG_HOST to enable tracking.',
    );
    return;
  }

  final config = PostHogConfig(PosthogEnv.projectToken);
  config.host = PosthogEnv.host;
  config.debug = kDebugMode;

  config.logsConfig.serviceName = 'wryck_porto';

  config.errorTrackingConfig.captureFlutterErrors = true;
  config.errorTrackingConfig.capturePlatformDispatcherErrors = true;
  config.errorTrackingConfig.inAppIncludes.add('package:wryck_porto');

  await Posthog().setup(config);
}

abstract final class PortfolioLog {
  static void info(String body, Map<String, Object> attributes) {
    Posthog().logger.info(body, attributes);
  }

  static void warn(String body, Map<String, Object> attributes) {
    Posthog().logger.warn(body, attributes);
  }
}
