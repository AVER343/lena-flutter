import 'dart:async';
import 'dart:io';

import 'package:fpdart/fpdart.dart';
import '../errors/exceptions.dart';
import '../errors/failures.dart';
import '../utils/logger.dart';

/// A mixin to handle repository operations safely.
///
/// Wraps async calls in a try-catch block and returns an [Either] of [Failure] or [T].
mixin RepositoryMixin {
  /// Executes a function that returns a [Future] and handles any exceptions.
  ///
  /// Returns [Right]\(data\) if successful, or [Left]\([Failure]\) if an exception occurs.
  Future<Either<Failure, T>> safeCall<T>(
    Future<T> Function() call, {
    String? context,
  }) async {
    try {
      final result = await call();
      return Right(result);
    } on ServerException catch (e, stack) {
      _logError(context ?? 'Server Operation', e, stack);
      return Left(ServerFailure(e.message, e.statusCode, e, stack));
    } on NetworkException catch (e, stack) {
      _logWarning(context ?? 'Network Operation', e, stack);
      return Left(NetworkFailure(e.message, e, stack));
    } on AuthException catch (e, stack) {
      _logWarning(context ?? 'Auth Operation', e, stack);
      return Left(AuthFailure(e.message, e, stack));
    } on ValidationException catch (e, stack) {
      _logWarning(context ?? 'Validation', e, stack);
      return Left(ValidationFailure(e.message, e, stack));
    } on SocketException catch (e, stack) {
      _logWarning(context ?? 'Socket Operation', e, stack);
      return Left(NetworkFailure('No Internet Connection', e, stack));
    } on FormatException catch (e, stack) {
      _logError(context ?? 'Data Parsing', e, stack);
      return Left(ValidationFailure('Failed to parse data', e, stack));
    } catch (e, stack) {
      _logFatal(context ?? 'Unknown Operation', e, stack);
      return Left(UnknownFailure(e.toString(), e, stack));
    }
  }

  void _logError(String context, Object error, StackTrace stack) {
    AppLogger.error('[$context] failed: $error', error, stack);
  }

  void _logWarning(String context, Object error, StackTrace stack) {
    AppLogger.warning('[$context] warning: $error', error, stack);
  }

  void _logFatal(String context, Object error, StackTrace stack) {
    AppLogger.fatal('[$context] fatal error: $error', error, stack);
  }
}
