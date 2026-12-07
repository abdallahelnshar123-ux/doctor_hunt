import '../exceptions/app_exceptions.dart';
import '../failure/failure.dart';

extension ExceptionMapper on AppException {
  Failure toFailure() {
    return switch (this) {
      InvalidCredentialsException() => const InvalidCredentialsFailure(),
      EmailAlreadyInUseException() => const EmailAlreadyInUseFailure(),
      WeakPasswordException() => const WeakPasswordFailure(),
      TooManyRequestsException() => const TooManyRequestsFailure(),
      CancelledByUserException() => const CancelledByUserFailure(),
      NotFoundException() => const NotFoundFailure(),
      AlreadyExistsException(:final message) => AlreadyExistsFailure(message),
      PhotoPermissionDeniedException() =>
        const PhotoPermissionDeniedFailure(),
      PermissionDeniedException() => const PermissionDeniedFailure(),
      NetworkException(:final message) => NetworkFailure(message),
      UnauthorizedException(:final message) => UnauthorizedFailure(message),
      ServerException(:final message) => ServerFailure(message),
      CacheException(:final message) => CacheFailure(message),
      BiometricException(:final message) => BiometricFailure(message),
      SlotAlreadyBookedException(:final message) =>
        SlotAlreadyBookedFailure(message),
      _ => UnexpectedFailure(message),
    };
  }
}
