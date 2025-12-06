import 'package:flutter/foundation.dart';

@immutable
abstract class Failure {
  final String message;
  final Object? error;
  final StackTrace? stackTrace;

  const Failure(this.message, [this.error, this.stackTrace]);

  @override
  String toString() => '$runtimeType: $message';
}

class ServerFailure extends Failure {
  final int? statusCode;
  const ServerFailure(
    super.message, [
    this.statusCode,
    super.error,
    super.stackTrace,
  ]);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message, [super.error, super.stackTrace]);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message, [super.error, super.stackTrace]);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message, [super.error, super.stackTrace]);
}

class AuthFailure extends Failure {
  const AuthFailure(super.message, [super.error, super.stackTrace]);
}

class UnknownFailure extends Failure {
  const UnknownFailure(super.message, [super.error, super.stackTrace]);
}
