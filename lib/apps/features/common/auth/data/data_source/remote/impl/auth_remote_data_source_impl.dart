import 'dart:io';

import 'package:doctor_hunt/apps/core/constants/firebase_error_codes.dart';
import 'package:doctor_hunt/apps/core/exceptions/app_exceptions.dart';
import 'package:doctor_hunt/apps/core/exceptions/firebase_exception_mapper.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/services.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:injectable/injectable.dart';

import '../../../dto/user/app_user_dto.dart';
import '../../../dto/user/auth_user_dto.dart';
import '../../../mappers/auth_user_dto_mapper.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/service/firebase_services/user_firestore_service.dart';
import '../auth_remote_data_source.dart';

@LazySingleton(as: AuthRemoteDataSource)
class AuthRemoteDataSourceImpl implements AuthRemoteDataSource {
  final FirebaseAuth _firebaseAuth;
  final GoogleSignIn _googleSignIn;
  final UserFirestoreService _userFirestoreService;

  AuthRemoteDataSourceImpl(
    this._firebaseAuth,
    this._googleSignIn,
    this._userFirestoreService,
  );

  static const String _googleClientId = String.fromEnvironment(
    'GOOGLE_CLIENT_ID',
  );
  bool _isGoogleSignInInitialized = false;

  Future<void> _ensureGoogleSignInInitialized() async {
    if (_isGoogleSignInInitialized) return;
    await _googleSignIn.initialize(
      clientId: _googleClientId.isNotEmpty ? _googleClientId : null,
    );
    _isGoogleSignInInitialized = true;
  }

  Future<AuthCredential> _getGoogleCredential() async {
    await _ensureGoogleSignInInitialized();

    final GoogleSignInAccount googleAccount = await _googleSignIn
        .authenticate();

    final GoogleSignInAuthentication googleAuth = googleAccount.authentication;

    return GoogleAuthProvider.credential(idToken: googleAuth.idToken);
  }

  @override
  Future<AuthUserDto> continueWithGoogle() async {
    try {
      final credential = await _getGoogleCredential();

      var userCredential = await _firebaseAuth.signInWithCredential(credential);
      return userCredential.toAuthUserDto();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on PlatformException catch (e) {
      if (e.code == FirebaseAuthCodes.signInCanceled ||
          e.code == FirebaseAuthCodes.signInCancelled) {
        throw const CancelledByUserException();
      }
      throw const ServerException(message: 'server_error');
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('GoogleSignInExceptionCode.canceled') ||
          errorStr.contains('sign_in_canceled') ||
          errorStr.contains('Cancelled by user')) {
        throw const CancelledByUserException();
      }
      if (e is AppException) rethrow;
      throw UnexpectedException(message: errorStr);
    }
  }

  @override
  Future<AuthUserDto> loginWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      var userCredential = await _firebaseAuth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.toAuthUserDto();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  @override
  Future<AuthUserDto> registerWithEmailAndPassword({
    required String email,
    required String password,
  }) async {
    try {
      var userCredential = await _firebaseAuth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      return userCredential.toAuthUserDto();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  @override
  Future<void> logout() async {
    try {
      await _firebaseAuth.signOut();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  @override
  Future<AuthUserDto> reAuthenticate({required String password}) async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null || user.email == null) {
        throw const UnauthorizedException();
      }

      final credential = EmailAuthProvider.credential(
        email: user.email!,
        password: password,
      );

      var userCredential = await user.reauthenticateWithCredential(credential);
      return userCredential.toAuthUserDto();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final user = _firebaseAuth.currentUser;
      if (user == null) {
        throw const UnauthorizedException();
      }
      await user.delete();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  @override
  Future<AuthUserDto> reAuthenticateWithGoogle() async {
    try {
      final user = _firebaseAuth.currentUser;

      if (user == null) {
        throw const UnauthorizedException();
      }

      final credential = await _getGoogleCredential();

      var userCredential = await user.reauthenticateWithCredential(credential);
      return userCredential.toAuthUserDto();
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on PlatformException catch (e) {
      if (e.code == FirebaseAuthCodes.signInCanceled ||
          e.code == FirebaseAuthCodes.signInCancelled) {
        throw const CancelledByUserException();
      }
      throw const ServerException(message: 'server_error');
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      final errorStr = e.toString();
      if (errorStr.contains('GoogleSignInExceptionCode.canceled') ||
          errorStr.contains('sign_in_canceled') ||
          errorStr.contains('Cancelled by user')) {
        throw const CancelledByUserException();
      }
      if (e is AppException) rethrow;
      throw UnexpectedException(message: errorStr);
    }
  }

  @override
  Future<void> resetPassword({required String email}) async {
    try {
      await _firebaseAuth.sendPasswordResetEmail(email: email);
    } on FirebaseAuthException catch (e) {
      throw e.toAuthAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  /// ==========================   Firestore Users     ==============================
  @override
  Future<void> addUser(AppUserDto appUser) =>
      _userFirestoreService.addUser(appUser);

  @override
  Future<AppUserDto?> getUser(String uId) => _userFirestoreService.getUser(uId);

  @override
  Future<void> updateUser(AppUserDto user) =>
      _userFirestoreService.updateUser(user);

  @override
  Future<void> deleteUser(String uId) => _userFirestoreService.deleteUser(uId);
}
