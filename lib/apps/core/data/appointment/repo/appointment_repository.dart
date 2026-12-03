import 'package:dartz/dartz.dart';
import 'package:doctor_hunt/apps/core/data/appointment/mappers/appointment_mapper.dart';
import 'package:doctor_hunt/apps/core/data/appointment/models/appointment.dart';
import 'package:doctor_hunt/apps/core/data/appointment/service/appointment_firestore_service.dart';
import 'package:doctor_hunt/apps/core/data/appointment/service/review_batch_firestore_service.dart';
import 'package:doctor_hunt/apps/core/data/models/doctor/review.dart';
import 'package:doctor_hunt/apps/core/exceptions/app_exceptions.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:doctor_hunt/apps/core/mapper/exception_mapper.dart';
import 'package:doctor_hunt/apps/core/mapper/review_dto_mapper.dart';
import 'package:injectable/injectable.dart';

@injectable
class AppointmentRepository {
  final AppointmentFirestoreService _firestoreService;
  final ReviewBatchFirestoreService _reviewBatchService;

  AppointmentRepository(this._firestoreService, this._reviewBatchService);

  Future<Either<Failure, List<Appointment>>> getBookedAppointmentsInRange({
    required String doctorId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final appointmentDtos = await _firestoreService
          .getBookedAppointmentsInRange(
            doctorId: doctorId,
            startDate: startDate,
            endDate: endDate,
          );

      final appointments = appointmentDtos
          .map((dto) => dto.toAppointment())
          .toList();

      return Right(appointments);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, List<DateTime>>> getBookedSlotTimesInRange({
    required String doctorId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final bookedTimes = await _firestoreService.getBookedSlotTimesInRange(
        doctorId: doctorId,
        startDate: startDate,
        endDate: endDate,
      );

      return Right(bookedTimes);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Stream<Either<Failure, List<Appointment>>> getPatientAppointmentsStream(
    String patientId,
  ) async* {
    try {
      await for (final dtos in _firestoreService.getPatientAppointmentsStream(
        patientId,
      )) {
        final appointments = dtos.map((dto) => dto.toAppointment()).toList();
        yield Right(appointments);
      }
    } on AppException catch (e) {
      yield Left(e.toFailure());
    } catch (e) {
      yield Left(UnexpectedFailure(e.toString()));
    }
  }

  Stream<Either<Failure, List<Appointment>>> getDoctorAppointmentsStream(
    String doctorId,
  ) async* {
    try {
      await for (final dtos in _firestoreService.getDoctorAppointmentsStream(
        doctorId,
      )) {
        final appointments = dtos.map((dto) => dto.toAppointment()).toList();
        yield Right(appointments);
      }
    } on AppException catch (e) {
      yield Left(e.toFailure());
    } catch (e) {
      yield Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> bookAppointment(Appointment appointment) async {
    try {
      await _firestoreService.bookAppointment(appointment.toAppointmentDto());
      return const Right(unit);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> addReviewAndUpdateDoctor({
    required String appointmentId,
    required String doctorId,
    required Review review,
  }) async {
    try {
      await _reviewBatchService.addReviewAndUpdateAppointment(
        appointmentId: appointmentId,
        doctorId: doctorId,
        reviewDto: review.toDto(),
      );
      return const Right(unit);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Stream<Either<Failure, List<Appointment>>>
  getAdminAppointmentsStream() async* {
    try {
      await for (final dtos in _firestoreService.getAdminAppointmentsStream()) {
        final appointments = dtos.map((dto) => dto.toAppointment()).toList();
        yield Right(appointments);
      }
    } on AppException catch (e) {
      yield Left(e.toFailure());
    } catch (e) {
      yield Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> updateAppointmentStatus(
    String appointmentId,
    AppointmentStatus status,
  ) async {
    try {
      await _firestoreService.updateAppointmentStatus(appointmentId, status);
      return const Right(unit);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }

  Future<Either<Failure, Unit>> cancelAppointment({
    required String appointmentId,
    required String doctorId,
    required DateTime sessionTime,
  }) async {
    try {
      await _firestoreService.cancelAppointment(
        appointmentId: appointmentId,
        doctorId: doctorId,
        sessionTime: sessionTime,
      );
      return const Right(unit);
    } on AppException catch (e) {
      return Left(e.toFailure());
    } catch (e) {
      return Left(UnexpectedFailure(e.toString()));
    }
  }
}
