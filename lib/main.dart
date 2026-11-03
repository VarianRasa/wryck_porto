import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:posthog_flutter/posthog_flutter.dart';

import 'controllers/portfolio_controller.dart';
import 'models/portfolio_models.dart';
import 'screens/detail_screen.dart';
import 'screens/edit_panel_screen.dart';
import 'screens/home_screen.dart';
import 'services/firebase_portfolio_backend.dart';
import 'posthog/posthog.dart';
import 'theme/moru_theme.dart';
import 'theme/editorial_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupPostHog();
  final backend = await FirebasePortfolioBackend.create().timeout(
    const Duration(seconds: 4),
    onTimeout: () => const DisabledPortfolioBackend(),
  );
  runApp(MyApp(backend: backend));
}

class MyApp extends StatefulWidget {
  const MyApp({super.key, this.initialRoute = '/', this.backend});

  final String initialRoute;
  final PortfolioBackend? backend;

  @override
  State<MyApp> createState() => _MyAppState();
}

class _PortfolioScrollBehavior extends MaterialScrollBehavior {
  const _PortfolioScrollBehavior();

  @override
  Widget buildScrollbar(
    BuildContext context,
    Widget child,
    ScrollableDetails details,
  ) => child;
}

class _MyAppState extends State<MyApp> {
  late final PortfolioController _controller;

  @override
  void initState() {
    super.initState();
    _controller = PortfolioController(backend: widget.backend);
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final route = _resolveInitialRoute(widget.initialRoute);
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) {
        return MaterialApp(
          title: 'Muhammad Varian Warrick Portfolio',
          debugShowCheckedModeBanner: false,
          initialRoute: route,
          onGenerateRoute: _generateRoute,
          navigatorObservers: [PosthogObserver()],
          scrollBehavior: const _PortfolioScrollBehavior(),
          themeMode: _controller.themeMode,
          theme: MoruTheme.build(Brightness.light),
          darkTheme: MoruTheme.build(Brightness.dark),
        );
      },
    );
  }

  String _resolveInitialRoute(String initialRoute) {
    if (!kIsWeb || initialRoute != '/') return initialRoute;

    final uri = Uri.base;
    if (uri.path.isEmpty || uri.path == '/') return '/';

    return uri.path + (uri.hasQuery ? '?${uri.query}' : '');
  }

  Route<void> _generateRoute(RouteSettings settings) {
    final name = settings.name ?? '/';
    final uri = Uri.parse(name);
    final language = uri.queryParameters['lang'] == 'en'
        ? PortfolioLanguage.en
        : PortfolioLanguage.id;

    if (uri.path == '/') {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) =>
            EditorialThemeScope(child: HomeScreen(controller: _controller)),
      );
    }

    if (uri.path == '/admin') {
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => EditPanelScreen(controller: _controller),
      );
    }

    if (uri.pathSegments.length == 2 &&
        (uri.pathSegments.first == 'detail' ||
            uri.pathSegments.first == 'projects')) {
      final slug = uri.pathSegments.last;
      return MaterialPageRoute<void>(
        settings: settings,
        builder: (_) => EditorialThemeScope(
          child: DetailScreen(
            slug: slug,
            language: language,
            controller: _controller,
          ),
        ),
      );
    }

    return MaterialPageRoute<void>(
      settings: settings,
      builder: (_) => EditorialThemeScope(
        child: DetailScreen(
          slug: name,
          language: language,
          controller: _controller,
        ),
      ),
    );
  }
}
