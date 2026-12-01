import 'package:doctor_hunt/apps/core/data/session/user_session_manager.dart';
import 'package:doctor_hunt/apps/core/extensions/failure_extension.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:doctor_hunt/apps/features/doctor/domain/repository/doctor_repository.dart';
import 'package:doctor_hunt/generated/translations.g.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';

import 'doctor_onboarding_event.dart';
import 'doctor_onboarding_state.dart';

@injectable
class DoctorOnboardingBloc
    extends Bloc<DoctorOnboardingEvent, DoctorOnboardingState> {
  final DoctorRepository _doctorRepository;
  final UserSessionManager _userSessionManager;

  DoctorOnboardingBloc(this._doctorRepository, this._userSessionManager)
    : super(DoctorOnboardingInitial()) {
    on<PickDoctorOnboardingImageRequested>(_onPickImageRequested);
    on<SaveDoctorOnboardingRequested>(_onSaveDoctorOnboardingRequested);
  }

  Future<void> _onPickImageRequested(
    PickDoctorOnboardingImageRequested event,
    Emitter<DoctorOnboardingState> emit,
  ) async {
    final result = await _doctorRepository.pickDoctorImage();
    result.fold(
      (failure) {
        if (failure is CancelledByUserFailure) return;
        emit(
          PickDoctorOnboardingImageErrorState(failure.toLocalizedMessage()),
        );
      },
      (image) => emit(PickDoctorOnboardingImageSuccessState(image)),
    );
  }

  Future<void> _onSaveDoctorOnboardingRequested(
    SaveDoctorOnboardingRequested event,
    Emitter<DoctorOnboardingState> emit,
  ) async {
    emit(DoctorOnboardingLoading());

    final currentUser = _userSessionManager.currentUser;
    if (currentUser == null || currentUser is! DoctorEntity) {
      emit(DoctorOnboardingError(t.core.errors.userNotAuthenticated));
      return;
    }

    final updatedDoctor = currentUser.copyWith(
      phone: event.phone,
      consultationFee: event.consultationFee,
      availability: event.availability,
      clinicAddress: event.clinicAddress,
      latitude: event.latitude,
      longitude: event.longitude,
      bio: event.bio,
    );

    final result = await _doctorRepository.updateDoctorProfile(
      doctor: updatedDoctor,
      image: event.image,
    );

    result.fold(
      (failure) => emit(DoctorOnboardingError(failure.toLocalizedMessage())),
      (savedDoctor) {
        _userSessionManager.updateUser(savedDoctor);
        emit(DoctorOnboardingSuccess());
      },
    );
  }
}
