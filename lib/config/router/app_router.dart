import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../features/home/presentation/screens/welcome_screen.dart';
import '../../features/chat/presentation/screens/chat_screen.dart';
import '../../features/memory/presentation/screens/memory_screen.dart';
import '../../features/tasks/presentation/screens/tasks_screen.dart';
import '../../features/settings/presentation/screens/settings_screen.dart';

import 'package:flutter_lena/core/widgets/main_shell.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    navigatorKey: rootNavigatorKey,
    initialLocation: '/welcome',
    routes: [
      ShellRoute(
        builder: (context, state, child) {
          return MainShell(child: child);
        },
        routes: [
          GoRoute(
            path: '/welcome',
            builder: (context, state) => const WelcomeScreen(),
          ),
          GoRoute(
            path: '/settings',
            redirect: (context, state) => '/settings/general',
          ),
          GoRoute(
            path: '/settings/:section',
            builder: (context, state) {
              final section = state.pathParameters['section'] ?? 'general';
              return SettingsScreen(section: section);
            },
          ),
          GoRoute(
            path: '/memory',
            builder: (context, state) => const MemoryScreen(),
          ),
          GoRoute(
            path: '/tasks',
            builder: (context, state) => const TasksScreen(),
          ),
          GoRoute(
            path: '/chat/:id',
            pageBuilder: (context, state) {
              final id = state.pathParameters['id']!;
              return CustomTransitionPage(
                key: state.pageKey,
                child: ChatScreen(conversationId: id),
                transitionsBuilder:
                    (context, animation, secondaryAnimation, child) {
                      // Premium "Fade Through" style animation
                      const begin = 0.0;
                      const end = 1.0;
                      const curve = Curves.easeInOutQuart;

                      var fadeAnimation = Tween(begin: begin, end: end).animate(
                        CurvedAnimation(parent: animation, curve: curve),
                      );

                      var scaleAnimation = Tween(begin: 0.95, end: 1.0).animate(
                        CurvedAnimation(parent: animation, curve: curve),
                      );

                      return FadeTransition(
                        opacity: fadeAnimation,
                        child: ScaleTransition(
                          scale: scaleAnimation,
                          child: child,
                        ),
                      );
                    },
                transitionDuration: const Duration(milliseconds: 600),
              );
            },
          ),
        ],
      ),
    ],
  );
});
