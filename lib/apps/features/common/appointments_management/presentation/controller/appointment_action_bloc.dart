import 'package:doctor_hunt/apps/core/data/appointment/models/appointment.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import '../../../../../../apps/core/data/appointment/repo/appointment_repository.dart';
import '../../../../../../apps/core/extensions/failure_extension.dart';
import 'appointment_action_event.dart';
import 'appointment_action_state.dart';

@lazySingleton
class AppointmentActionBloc
    extends Bloc<AppointmentActionEvent, AppointmentActionState> {
  final AppointmentRepository _appointmentRepository;

  AppointmentActionBloc(this._appointmentRepository)
    : super(AppointmentActionInitial()) {
    on<CancelAppointmentEvent>(_onCancelAppointment);
    on<CompleteAppointmentEvent>(_onCompleteAppointment);
    on<AddAppointmentReviewEvent>(_onAddAppointmentReview);
  }

  Future<void> _onCancelAppointment(
    CancelAppointmentEvent event,
    Emitter<AppointmentActionState> emit,
  ) async {
    emit(AppointmentActionLoading(event.appointmentId));

    final result = await _appointmentRepository.cancelAppointment(
      appointmentId: event.appointmentId,
      doctorId: event.doctorId,
      sessionTime: event.sessionTime,
    );

    result.fold(
      (failure) {
        emit(
          AppointmentActionError(
            failure.toLocalizedMessage(),
            event.appointmentId,
          ),
        );
      },
      (_) {
        emit(AppointmentActionSuccess(event.appointmentId));
      },
    );
  }

  Future<void> _onCompleteAppointment(
    CompleteAppointmentEvent event,
    Emitter<AppointmentActionState> emit,
  ) async {
    emit(AppointmentActionLoading(event.appointmentId));

    final result = await _appointmentRepository.updateAppointmentStatus(
      event.appointmentId,
      AppointmentStatus.completed,
    );

    result.fold(
      (failure) {
        emit(
          AppointmentActionError(
            failure.toLocalizedMessage(),
            event.appointmentId,
          ),
        );
      },
      (_) {
        emit(AppointmentActionSuccess(event.appointmentId));
      },
    );
  }

  Future<void> _onAddAppointmentReview(
    AddAppointmentReviewEvent event,
    Emitter<AppointmentActionState> emit,
  ) async {
    emit(AppointmentActionLoading(event.appointment.id));

    final result = await _appointmentRepository.addReviewAndUpdateDoctor(
      appointmentId: event.appointment.id,
      doctorId: event.appointment.doctor.id,
      review: event.review,
    );

    result.fold(
      (failure) {
        emit(
          AppointmentActionError(
            failure.toLocalizedMessage(),
            event.appointment.id,
          ),
        );
      },
      (_) {
        emit(AppointmentActionSuccess(event.appointment.id));
      },
    );
  }
}
