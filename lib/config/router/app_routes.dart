import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

/// Type-safe route definitions for the application.
///
/// Usage:
/// ```dart
/// context.goToRoute(AppRoute.welcome);
/// context.goToRoute(AppRoute.chat('conversation-id'));
/// context.goToRoute(AppRoute.settings(SettingsSection.general));
/// ```
sealed class AppRoute {
  const AppRoute();

  /// Returns the actual route path string
  String get path;

  // Main Routes
  static const AppRoute welcome = _WelcomeRoute();
  static const AppRoute memory = _MemoryRoute();
  static const AppRoute tasks = _TasksRoute();

  // Dynamic Routes
  static AppRoute chat(String conversationId) => _ChatRoute(conversationId);
  static AppRoute settings(SettingsSection section) => _SettingsRoute(section);
}

// Route implementations
class _WelcomeRoute extends AppRoute {
  const _WelcomeRoute();
  @override
  String get path => '/welcome';
}

class _MemoryRoute extends AppRoute {
  const _MemoryRoute();
  @override
  String get path => '/memory';
}

class _TasksRoute extends AppRoute {
  const _TasksRoute();
  @override
  String get path => '/tasks';
}

class _ChatRoute extends AppRoute {
  final String conversationId;
  const _ChatRoute(this.conversationId);
  @override
  String get path => '/chat/$conversationId';
}

class _SettingsRoute extends AppRoute {
  final SettingsSection section;
  const _SettingsRoute(this.section);
  @override
  String get path => '/settings/${section.key}';
}

/// Settings section definitions
enum SettingsSection {
  general('general'),
  appearance('appearance'),
  intelligence('intelligence'),
  apiKeys('api-keys'),
  memory('memory'),
  automation('automation'),
  voiceInput('voice-input'),
  speechAudio('speech-audio'),
  about('about');

  final String key;
  const SettingsSection(this.key);
}

/// Extension methods for type-safe navigation
extension TypeSafeNavigation on BuildContext {
  /// Navigate to a route using type-safe AppRoute
  void goToRoute(AppRoute route) {
    go(route.path);
  }

  /// Push a route onto the navigation stack using type-safe AppRoute
  void pushRoute(AppRoute route) {
    push(route.path);
  }

  /// Replace the current route with a new route using type-safe AppRoute
  void replaceRoute(AppRoute route) {
    replace(route.path);
  }
}

/// Legacy string-based routes (deprecated - use AppRoute instead)
@Deprecated('Use AppRoute with context.goToRoute() instead')
class LegacyRoutes {
  LegacyRoutes._();

  static const String welcome = '/welcome';
  static const String memory = '/memory';
  static const String tasks = '/tasks';
  static String chatWithId(String conversationId) => '/chat/$conversationId';
  static String settingsSection(String section) => '/settings/$section';
}
