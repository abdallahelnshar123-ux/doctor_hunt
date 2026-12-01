import 'dart:async';

import 'package:dartz/dartz.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:injectable/injectable.dart';

import '../../../features/common/auth/data/dto/user/app_user_dto.dart';
import '../../../features/common/auth/data/mappers/user_mapper.dart';
import '../../../features/common/auth/data/service/firebase_services/user_firestore_service.dart';
import '../../../features/common/auth/domain/entity/user/app_user.dart';
import '../../../features/common/auth/domain/entity/user/doctor.dart';
import '../../../features/common/auth/domain/entity/user/patient.dart';
import '../../../features/common/auth/domain/entity/user/user_roles.dart';
import '../shared_prefs/user_pref.dart';

@lazySingleton
class UserSessionManager {
  final UserPrefs _userPrefs;
  final FirebaseAuth _firebaseAuth;
  final UserFirestoreService _userFirestoreService;

  final StreamController<AppUserEntity?> _userStreamController =
      StreamController<AppUserEntity?>.broadcast();

  final StreamController<bool> _authStateController =
      StreamController<bool>.broadcast();

  StreamSubscription<User?>? _authStateSubscription;
  StreamSubscription<AppUserDto?>? _userDocSubscription;

  AppUserEntity? _currentUser;
  String? _watchedUserId;
  bool _disposed = false;
  bool _isInvalidatingSession = false;

  UserSessionManager(
    this._userPrefs,
    this._firebaseAuth,
    this._userFirestoreService,
  ) {
    final userDto = _userPrefs.getCurrentUser();
    if (userDto != null) {
      _currentUser = userDto.toEntity();
    }
    _startSessionSync();
  }

  AppUserEntity? get currentUser => _currentUser;

  bool get isLoggedIn => _currentUser != null;

  Stream<AppUserEntity?> get userStream async* {
    yield _currentUser;
    yield* _userStreamController.stream;
  }

  Stream<bool> get authStateStream async* {
    yield isLoggedIn;
    yield* _authStateController.stream;
  }

  void _startSessionSync() {
    _authStateSubscription = _firebaseAuth.authStateChanges().listen(
      _onAuthStateChanged,
      onError: (Object error) {
        debugPrint('FirebaseAuth authStateChanges error: $error');
      },
    );
  }

  Future<void> _onAuthStateChanged(User? firebaseUser) async {
    if (_disposed) return;

    if (firebaseUser == null) {
      _cancelUserDocSubscription();
      if (isLoggedIn) {
        clearSession();
      }
      return;
    }

    if (!isLoggedIn) {
      // Do not auto-authenticate here because FirebaseAuth signs in newly
      // registered users before explicit login, and LoginUseCase validates
      // role/disabled status before calling updateUser().
      return;
    }

    if (_currentUser!.id != firebaseUser.uid) {
      await _invalidateSession();
      return;
    }

    _watchUserDocument(firebaseUser.uid);
  }

  void _watchUserDocument(String uid) {
    if (_disposed) return;
    if (_watchedUserId == uid && _userDocSubscription != null) return;

    _cancelUserDocSubscription();
    _watchedUserId = uid;

    _userDocSubscription = _userFirestoreService.watchUser(uid).listen(
      (userDto) async {
        if (_disposed || !isLoggedIn || _currentUser?.id != uid) return;

        if (userDto == null) {
          await _invalidateSession();
          return;
        }

        final serverUser = userDto.toEntity();
        final isDisabled = serverUser.role != UserRoles.admin &&
            ((serverUser is PatientEntity && serverUser.disabled) ||
                (serverUser is DoctorEntity && serverUser.disabled));

        if (isDisabled) {
          await _invalidateSession();
          return;
        }

        if (serverUser != _currentUser) {
          updateUser(serverUser);
        }
      },
      onError: (Object error) {
        debugPrint('Firestore user sync error: $error');
      },
    );
  }

  void _cancelUserDocSubscription() {
    _userDocSubscription?.cancel();
    _userDocSubscription = null;
    _watchedUserId = null;
  }

  Future<void> _invalidateSession() async {
    if (_disposed || _isInvalidatingSession) return;
    _isInvalidatingSession = true;
    try {
      clearSession();
      if (_firebaseAuth.currentUser != null) {
        await _firebaseAuth.signOut();
      }
    } catch (e) {
      debugPrint('Error invalidating session: $e');
    } finally {
      _isInvalidatingSession = false;
    }
  }

  void updateUser(AppUserEntity? user) {
    if (_disposed) return;

    final bool wasLoggedIn = isLoggedIn;
    _currentUser = user;
    if (user != null) {
      _userPrefs.setUser(user.toDto());
      if (_firebaseAuth.currentUser?.uid == user.id) {
        _watchUserDocument(user.id);
      }
    } else {
      _cancelUserDocSubscription();
      _userPrefs.clearUser();
    }
    _userStreamController.add(_currentUser);

    // Only notify auth stream if login state actually changed
    if (wasLoggedIn != isLoggedIn) {
      _authStateController.add(isLoggedIn);
    }
  }

  Option<AppUserEntity> getCurrentUser() {
    try {
      if (_currentUser != null) {
        return Some(_currentUser!);
      }
      final userDto = _userPrefs.getCurrentUser();
      if (userDto != null) {
        final user = userDto.toEntity();
        _currentUser = user;
        return Some(user);
      } else {
        return none();
      }
    } catch (e) {
      return none();
    }
  }

  void clearSession() {
    updateUser(null);
  }

  @disposeMethod
  void dispose() {
    _disposed = true;
    _authStateSubscription?.cancel();
    _cancelUserDocSubscription();
    _userStreamController.close();
    _authStateController.close();
  }
}
