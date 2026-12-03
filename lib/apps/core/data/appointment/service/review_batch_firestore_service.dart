import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:doctor_hunt/apps/core/constants/firestore_constants.dart';
import 'package:doctor_hunt/apps/core/data/appointment/models/appointment.dart';
import 'package:doctor_hunt/apps/core/data/models/doctor/rating_dto.dart';
import 'package:doctor_hunt/apps/core/data/models/doctor/review_dto.dart';
import 'package:doctor_hunt/apps/core/exceptions/app_exceptions.dart';
import 'package:doctor_hunt/apps/core/exceptions/firebase_exception_mapper.dart';
import 'package:injectable/injectable.dart';

@injectable
class ReviewBatchFirestoreService {
  final FirebaseFirestore _firestore;

  ReviewBatchFirestoreService(this._firestore);

  Future<void> addReviewAndUpdateAppointment({
    required String appointmentId,
    required String doctorId,
    required ReviewDto reviewDto,
  }) async {
    try {
      final appointmentRef = _firestore
          .collection(FirestoreConstants.appointmentsCollection)
          .doc(appointmentId);
      final userDoctorRef = _firestore
          .collection(FirestoreConstants.usersCollection)
          .doc(doctorId);
      final reviewRef = userDoctorRef
          .collection(FirestoreConstants.reviews)
          .doc(appointmentId);

      await _firestore.runTransaction((transaction) async {
        // 1. Atomic Reads
        final appointmentSnap = await transaction.get(appointmentRef);
        final doctorSnap = await transaction.get(userDoctorRef);

        // 2. Validate Appointment
        if (!appointmentSnap.exists || appointmentSnap.data() == null) {
          throw const NotFoundException();
        }
        final appointmentData = appointmentSnap.data()!;
        final status = appointmentData[FirestoreConstants.status]?.toString();
        if (status != AppointmentStatus.completed.name) {
          throw const ServerException(message: 'appointment_not_completed');
        }
        if (appointmentData[FirestoreConstants.review] != null) {
          throw const AlreadyExistsException(
            message: 'review_already_submitted',
          );
        }

        // 3. Validate Doctor & Compute Rating
        if (!doctorSnap.exists || doctorSnap.data() == null) {
          throw const NotFoundException();
        }
        final doctorData = doctorSnap.data()!;
        final rawRating = doctorData[FirestoreConstants.rating];
        final oldRatingDto = rawRating is Map
            ? RatingDto.fromFireStore(Map<String, dynamic>.from(rawRating))
            : const RatingDto(rating: 0.0);

        final currentCount = oldRatingDto.reviewsCount > 0
            ? oldRatingDto.reviewsCount
            : oldRatingDto.reviews.length;
        final currentSum = oldRatingDto.totalRatingSum > 0
            ? oldRatingDto.totalRatingSum
            : oldRatingDto.reviews.fold<double>(
                0.0,
                (acc, item) => acc + item.rating,
              );

        final newCount = currentCount + 1;
        final newTotalRating = currentSum + reviewDto.rating;
        final newAverage = double.parse(
          (newTotalRating / newCount).toStringAsFixed(1),
        );

        final updatedRatingDto = RatingDto(
          rating: newAverage,
          reviewsCount: newCount,
          totalRatingSum: newTotalRating,
        );

        // 4. Atomic Writes
        transaction.update(userDoctorRef, {
          FirestoreConstants.rating: updatedRatingDto.toFireStore(),
          FirestoreConstants.updatedAt: FieldValue.serverTimestamp(),
        });

        transaction.set(reviewRef, reviewDto.toFireStore());

        transaction.update(appointmentRef, {
          FirestoreConstants.review: reviewDto.toFireStore(),
        });
      });
    } on FirebaseException catch (e) {
      throw e.toFirestoreAppException();
    } on SocketException {
      throw const NetworkException(message: 'no_internet');
    } catch (e) {
      if (e is AppException) rethrow;
      throw UnexpectedException(message: e.toString());
    }
  }

  Future<List<ReviewDto>> getDoctorReviews(String doctorId) async {
    try {
      final snapshot = await _firestore
          .collection(FirestoreConstants.usersCollection)
          .doc(doctorId)
          .collection(FirestoreConstants.reviews)
          .get();
      return snapshot.docs
          .map((doc) => ReviewDto.fromFireStore(doc.data()))
          .toList();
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
