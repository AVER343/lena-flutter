import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'core/debug/debug_provider.dart';
import 'package:flutter_lena/config/router/app_router.dart';
import 'package:flutter_lena/config/theme/app_theme.dart';
import 'package:flutter_lena/config/theme/theme_provider.dart';

import 'core/utils/logger.dart';
import 'core/debug/app_provider_observer.dart';
import 'core/services/toast_service.dart';
import 'core/widgets/custom_error_widget.dart';

void main() {
  runZonedGuarded(
    () async {
      WidgetsFlutterBinding.ensureInitialized();

      // Capture Flutter framework errors
      FlutterError.onError = (FlutterErrorDetails details) {
        if (kDebugMode) {
          FlutterError.presentError(details);
        }
        AppLogger.error(
          'Flutter Framework Error',
          details.exception,
          details.stack,
        );
      };

      // Replace Red Screen of Death
      ErrorWidget.builder = (FlutterErrorDetails details) {
        AppLogger.error('UI Render Error', details.exception, details.stack);
        return CustomErrorWidget(errorDetails: details);
      };

      // Handle platform errors (async)
      PlatformDispatcher.instance.onError = (error, stack) {
        AppLogger.fatal('Platform Error', error, stack);
        return true;
      };

      runApp(
        ProviderScope(
          observers: [AppProviderObserver()],
          child: const LenaApp(),
        ),
      );
    },
    (error, stack) {
      // Catch-all for uncaught Dart errors
      AppLogger.fatal('Uncaught Exception', error, stack);

      // In production, we might want to show a clean restart dialog here
      // But for now, we just log it.
    },
  );
}

class LenaApp extends ConsumerWidget {
  const LenaApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);
    final debugOptions = ref.watch(debugProvider);
    final themeState = ref.watch(appThemeControllerProvider);

    return MaterialApp.router(
      title: 'LENA Assistant',
      theme: AppTheme.create(themeState, Brightness.light),
      darkTheme: AppTheme.create(themeState, Brightness.dark),
      themeMode: themeState.themeMode,
      routerConfig: router,
      // Connect ToastService
      scaffoldMessengerKey: ToastService.scaffoldMessengerKey,

      debugShowCheckedModeBanner: false,
      showPerformanceOverlay: debugOptions.showPerformanceOverlay,
      showSemanticsDebugger: debugOptions.showSemanticsDebugger,
      debugShowMaterialGrid: debugOptions.debugShowMaterialGrid,
      checkerboardRasterCacheImages: debugOptions.checkerboardRasterCacheImages,
      checkerboardOffscreenLayers: debugOptions.checkboardOffscreenLayers,
    );
  }
}
