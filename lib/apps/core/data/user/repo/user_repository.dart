import 'dart:io';

import 'package:dartz/dartz.dart';
import 'package:doctor_hunt/apps/core/data/image_service/image_service.dart';
import 'package:doctor_hunt/apps/core/data/shared_prefs/user_pref.dart';
import 'package:doctor_hunt/apps/core/exceptions/app_exceptions.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:doctor_hunt/apps/core/mapper/exception_mapper.dart';
import 'package:doctor_hunt/apps/core/network/cloudinary/cloudinary_service.dart';
import 'package:doctor_hunt/apps/features/common/auth/data/service/firebase_services/user_firestore_service.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/app_user.dart';
import 'package:injectable/injectable.dart';

import '../../../../features/common/auth/data/mappers/user_mapper.dart';

@injectable
class UserRepository {
  final UserFirestoreService _firestoreService;
  final CloudinaryService _cloudinaryService;
  final ImageService _imageService;
  final UserPrefs _userPrefs;

  UserRepository(
    this._firestoreService,
    this._cloudinaryService,
    this._imageService,
    this._userPrefs,
  );

  Future<Either<Failure, File>> pickUserImage() async {
    try {
      final result = await _imageService.pickImage();
      return Right(result);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, AppUserEntity>> updateUserProfile({
    required AppUserEntity user,
    File? image,
  }) async {
    try {
      String? imageUrl = user.image;
      if (image != null) {
        imageUrl = await _cloudinaryService.replaceImage(
          newImage: image,
          oldImageUrl: user.image,
        );
      }

      final updatedUser = user.copyWithImage(imageUrl ?? user.image);
      final userDto = updatedUser.toDto();

      await _firestoreService.updateUser(userDto);
      await _userPrefs.setUser(userDto);

      return Right(updatedUser);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
