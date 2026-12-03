import '../../../../generated/translations.g.dart';
import '../failure/failure.dart';

extension FailureLocalizationX on Failure {
  String toLocalizedMessage() {
    return switch (this) {
      InvalidCredentialsFailure() => t.core.errors.emailOrPasswordIsIncorrect,
      EmailAlreadyInUseFailure() =>
        t.core.errors.emailAddressAlreadyInUseByAnotherAccount,
      WeakPasswordFailure() => t.core.errors.weakPassword,
      TooManyRequestsFailure() => t.core.errors.tooManyRequests,
      NetworkFailure(:final message) => _mapNetworkFailure(message),
      SlotAlreadyBookedFailure() => t.core.errors.slotAlreadyBooked,
      PhotoPermissionDeniedFailure() =>
        t.core.errors.photoPermissionRequired,
      PermissionDeniedFailure() => t.core.errors.permissionDenied,
      NotFoundFailure() => t.core.errors.someThingWentWrong,
      AlreadyExistsFailure(:final message) =>
        _mapAlreadyExistsFailure(message),
      CancelledByUserFailure() => '',
      UnauthorizedFailure(:final message) => _mapUnauthorizedMessage(message),
      ServerFailure(:final message) => _mapServerFailure(message),
      _ => t.core.errors.someThingWentWrong,
    };
  }

  static String _mapNetworkFailure(String message) {
    if (message == 'location_offline_warning') {
      return t.clinicLocation.offlineWarning;
    }
    return t.core.errors.noInternet;
  }

  static String _mapAlreadyExistsFailure(String message) {
    if (message == 'review_already_submitted') {
      return t.core.errors.reviewAlreadySubmitted;
    }
    return t.core.errors.alreadyExists;
  }

  static String _mapUnauthorizedMessage(String message) {
    return switch (message) {
      'account_disabled' => t.core.errors.accountDisabled,
      'no_account_associated' => t.core.errors.noAccountAssociated,
      _ => t.core.errors.userNotAuthenticated,
    };
  }

  static String _mapServerFailure(String message) {
    return switch (message) {
      'gps_disabled' => t.clinicLocation.gpsDisabled,
      'location_permission_denied' => t.clinicLocation.permissionDenied,
      'location_permission_permanently_denied' =>
        t.clinicLocation.permissionPermanentlyDenied,
      'appointment_not_completed' => t.core.errors.appointmentNotCompleted,
      _ => t.core.errors.someThingWentWrong,
    };
  }
}
