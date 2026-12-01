abstract final class FirebaseAuthCodes {
  static const String invalidCredential = 'invalid-credential';
  static const String userNotFound = 'user-not-found';
  static const String wrongPassword = 'wrong-password';
  static const String emailAlreadyInUse = 'email-already-in-use';
  static const String weakPassword = 'weak-password';
  static const String userDisabled = 'user-disabled';
  static const String networkRequestFailed = 'network-request-failed';
  static const String tooManyRequests = 'too-many-requests';
  static const String operationNotAllowed = 'operation-not-allowed';

  // Google Sign-In & Web Interaction error codes
  static const String webUserInteractionFailed = 'web-user-interaction-failed';
  static const String popupClosedByUser = 'popup-closed-by-user';
  static const String cancelled = 'cancelled';
  static const String signInCanceled = 'sign_in_canceled';
  static const String signInCancelled = 'sign_in_cancelled';
}

abstract final class FirestoreCodes {
  static const String permissionDenied = 'permission-denied';
  static const String unavailable = 'unavailable';
  static const String notFound = 'not-found';
  static const String alreadyExists = 'already-exists';
  static const String deadlineExceeded = 'deadline-exceeded';
  static const String resourceExhausted = 'resource-exhausted';
  static const String cancelled = 'cancelled';
}
