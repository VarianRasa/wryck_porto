import 'package:flutter/foundation.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

class PosthogEnv {
  static const projectToken = String.fromEnvironment('POSTHOG_PROJECT_TOKEN');
  static const host = String.fromEnvironment('POSTHOG_HOST');
}

Future<void> setupPostHog() async {
  if (PosthogEnv.projectToken.isEmpty) {
    _requireConfiguration('POSTHOG_PROJECT_TOKEN');
    return;
  }

  if (PosthogEnv.host.isEmpty) {
    _requireConfiguration('POSTHOG_HOST');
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

void _requireConfiguration(String variableName) {
  if (kDebugMode) {
    throw StateError(
      '$variableName variable required by PostHog is missing or un-configured, '
      'this causes events to be silently missed. This error stops appearing '
      'once $variableName is configured',
    );
  }
}
