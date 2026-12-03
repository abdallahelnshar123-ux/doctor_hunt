import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:doctor_hunt/apps/core/constants/firestore_constants.dart';
import 'package:doctor_hunt/apps/core/exceptions/app_exceptions.dart';
import 'package:doctor_hunt/apps/core/exceptions/firebase_exception_mapper.dart';
import 'package:injectable/injectable.dart';

import '../../dto/user/app_user_dto.dart';

@lazySingleton
class UserFirestoreService {
  final FirebaseFirestore _firebaseFirestore;

  UserFirestoreService(this._firebaseFirestore);

  /// ==========================   users     ==============================
  CollectionReference<AppUserDto> _getUsersCollection() {
    return _firebaseFirestore
        .collection(FirestoreConstants.usersCollection)
        .withConverter<AppUserDto>(
          fromFirestore: (snapshot, options) =>
              AppUserDto.fromJson(snapshot.data()!),
          toFirestore: (user, options) => user.toJson(),
        );
  }

  Future<void> addUser(AppUserDto myUser) async {
    try {
      await _getUsersCollection().doc(myUser.id).set(myUser);
    } on FirebaseException catch (e) {
      throw e.toFirestoreAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  Stream<AppUserDto?> watchUser(String uId) {
    return _getUsersCollection()
        .doc(uId)
        .snapshots()
        .map((snapshot) => snapshot.exists ? snapshot.data() : null)
        .handleError((e) {
          if (e is FirebaseException) {
            throw e.toFirestoreAppException();
          } else if (e is SocketException) {
            throw const NetworkException(message: 'no_internet');
          }
          if (e is AppException) throw e;
          throw UnexpectedException(message: e.toString());
        });
  }

  Future<AppUserDto?> getUser(String uId) async {
    try {
      var documentSnapshot = await _getUsersCollection().doc(uId).get();
      return documentSnapshot.data();
    } on FirebaseException catch (e) {
      throw e.toFirestoreAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  Future<void> updateUser(AppUserDto user) async {
    try {
      var querySnapshot = _getUsersCollection().doc(user.id);
      await querySnapshot.update(user.toJson());
    } on FirebaseException catch (e) {
      throw e.toFirestoreAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  Future<void> deleteUser(String uId) async {
    try {
      await _getUsersCollection().doc(uId).delete();
    } on FirebaseException catch (e) {
      throw e.toFirestoreAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }
}
