import 'package:equatable/equatable.dart';

abstract class Failure extends Equatable {
  final String message;

  const Failure(this.message);

  @override
  List<Object?> get props => [message];
}

class ServerFailure extends Failure {
  const ServerFailure(super.message);
}

class NetworkFailure extends Failure {
  const NetworkFailure(super.message);
}

class CacheFailure extends Failure {
  const CacheFailure(super.message);
}

class BiometricFailure extends Failure {
  const BiometricFailure(super.message);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure(super.message);
}

class PermissionDeniedFailure extends Failure {
  const PermissionDeniedFailure([super.message = 'permission_denied']);
}

class PhotoPermissionDeniedFailure extends Failure {
  const PhotoPermissionDeniedFailure([
    super.message = 'photo_permission_required',
  ]);
}

class CancelledByUserFailure extends Failure {
  const CancelledByUserFailure() : super('cancelled_by_user');
}

class InvalidCredentialsFailure extends Failure {
  const InvalidCredentialsFailure([super.message = 'invalid_credentials']);
}

class EmailAlreadyInUseFailure extends Failure {
  const EmailAlreadyInUseFailure([super.message = 'email_already_in_use']);
}

class WeakPasswordFailure extends Failure {
  const WeakPasswordFailure([super.message = 'weak_password']);
}

class TooManyRequestsFailure extends Failure {
  const TooManyRequestsFailure([super.message = 'too_many_requests']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'not_found']);
}

class AlreadyExistsFailure extends Failure {
  const AlreadyExistsFailure([super.message = 'already_exists']);
}

class SlotAlreadyBookedFailure extends Failure {
  const SlotAlreadyBookedFailure([super.message = 'slot_already_booked']);
}

class UnexpectedFailure extends Failure {
  const UnexpectedFailure(super.message);
}
