import 'package:firebase_auth/firebase_auth.dart';

import '../constants/firebase_error_codes.dart';
import 'app_exceptions.dart';

extension FirebaseAuthExceptionX on FirebaseAuthException {
  AppException toAuthAppException() {
    switch (code) {
      case FirebaseAuthCodes.invalidCredential:
      case FirebaseAuthCodes.userNotFound:
      case FirebaseAuthCodes.wrongPassword:
        return const InvalidCredentialsException();

      case FirebaseAuthCodes.emailAlreadyInUse:
        return const EmailAlreadyInUseException();

      case FirebaseAuthCodes.weakPassword:
        return const WeakPasswordException();

      case FirebaseAuthCodes.tooManyRequests:
        return const TooManyRequestsException();

      case FirebaseAuthCodes.networkRequestFailed:
        return const NetworkException(message: 'no_internet');

      case FirebaseAuthCodes.webUserInteractionFailed:
      case FirebaseAuthCodes.popupClosedByUser:
      case FirebaseAuthCodes.cancelled:
        return const CancelledByUserException();

      default:
        return const ServerException(message: 'server_error');
    }
  }
}

extension FirestoreExceptionX on FirebaseException {
  AppException toFirestoreAppException() {
    switch (code) {
      case FirestoreCodes.permissionDenied:
        return const PermissionDeniedException();

      case FirestoreCodes.unavailable:
      case FirestoreCodes.deadlineExceeded:
        return const NetworkException(message: 'no_internet');

      case FirestoreCodes.notFound:
        return const NotFoundException();

      case FirestoreCodes.alreadyExists:
        return const AlreadyExistsException();

      case FirestoreCodes.cancelled:
        return const CancelledByUserException();

      default:
        return const ServerException(message: 'server_error');
    }
  }
}
