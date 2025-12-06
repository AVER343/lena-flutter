import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../utils/logger.dart';

class AppProviderObserver extends ProviderObserver {
  @override
  void didUpdateProvider(
    ProviderBase<Object?> provider,
    Object? previousValue,
    Object? newValue,
    ProviderContainer container,
  ) {
    if (newValue is AsyncError) {
      AppLogger.error(
        'Provider ${provider.name ?? provider.runtimeType} Error',
        newValue.error,
        newValue.stackTrace,
      );
    } else if (newValue is AsyncLoading) {
      // Optional: Log loading states if really needed, but can be spammy
    } else {
      // Optional: Log data updates
      // AppLogger.debug('Provider ${provider.name ?? provider.runtimeType} updated');
    }
  }

  @override
  void providerDidFail(
    ProviderBase<Object?> provider,
    Object error,
    StackTrace stackTrace,
    ProviderContainer container,
  ) {
    AppLogger.fatal(
      'Provider ${provider.name ?? provider.runtimeType} Failed',
      error,
      stackTrace,
    );
  }
}
