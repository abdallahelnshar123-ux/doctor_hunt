abstract class AppException implements Exception {
  final String message;

  final int? statusCode;

  const AppException({required this.message, required this.statusCode});
}

class ServerException extends AppException {
  const ServerException({required super.message, super.statusCode});
}

class NetworkException extends AppException {
  const NetworkException({super.message = 'no_internet', super.statusCode});
}

class UnauthorizedException extends AppException {
  const UnauthorizedException({
    super.message = 'unauthorized',
    super.statusCode = 401,
  });
}

class PermissionDeniedException extends AppException {
  const PermissionDeniedException({
    super.message = 'permission_denied',
    super.statusCode = 403,
  });
}

class PhotoPermissionDeniedException extends AppException {
  const PhotoPermissionDeniedException({
    super.message = 'photo_permission_required',
    super.statusCode = 403,
  });
}

class CancelledByUserException extends AppException {
  const CancelledByUserException()
    : super(message: 'cancelled_by_user', statusCode: null);
}

class InvalidCredentialsException extends AppException {
  const InvalidCredentialsException({
    super.message = 'invalid_credentials',
    super.statusCode = 401,
  });
}

class EmailAlreadyInUseException extends AppException {
  const EmailAlreadyInUseException({
    super.message = 'email_already_in_use',
    super.statusCode = 409,
  });
}

class WeakPasswordException extends AppException {
  const WeakPasswordException({
    super.message = 'weak_password',
    super.statusCode = 400,
  });
}

class TooManyRequestsException extends AppException {
  const TooManyRequestsException({
    super.message = 'too_many_requests',
    super.statusCode = 429,
  });
}

class NotFoundException extends AppException {
  const NotFoundException({
    super.message = 'not_found',
    super.statusCode = 404,
  });
}

class AlreadyExistsException extends AppException {
  const AlreadyExistsException({
    super.message = 'already_exists',
    super.statusCode = 409,
  });
}

class CacheException extends AppException {
  const CacheException({required super.message, super.statusCode});
}

class BiometricException extends AppException {
  const BiometricException({required super.message, super.statusCode});
}

class UnexpectedException extends AppException {
  const UnexpectedException({required super.message, super.statusCode});
}

class SlotAlreadyBookedException extends AppException {
  const SlotAlreadyBookedException([
    String message = 'slot_already_booked',
  ]) : super(message: message, statusCode: 409);
}
