import 'package:doctor_hunt/apps/core/extensions/failure_extension.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:doctor_hunt/apps/core/utils/arabic_search_utils.dart';
import 'package:doctor_hunt/apps/features/doctor/domain/repository/doctor_repository.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'patient_doctors_event.dart';

part 'patient_doctors_state.dart';

EventTransformer<T> _debounce<T>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

@injectable
class PatientDoctorsBloc
    extends Bloc<PatientDoctorsEvent, PatientDoctorsState> {
  final DoctorRepository _doctorRepository;

  PatientDoctorsBloc(this._doctorRepository) : super(PatientDoctorsInitial()) {
    on<PatientDoctorsRequested>(_onPatientDoctorsRequested);
    on<SearchPatientDoctorsRequested>(
      _onSearchPatientDoctorsRequested,
      transformer: _debounce(const Duration(milliseconds: 300)),
    );

    add(PatientDoctorsRequested());
  }

  Future<void> _onPatientDoctorsRequested(
    PatientDoctorsRequested event,
    Emitter<PatientDoctorsState> emit,
  ) async {
    emit(PatientDoctorsLoading());

    await emit.forEach(
      _doctorRepository.getDoctors(),
      onData: (result) => result.fold(
        (failure) => PatientDoctorsError(failure.toLocalizedMessage()),
        (doctorsList) {
          final topRated = List<DoctorEntity>.from(doctorsList)
            ..sort((a, b) => b.rating.rating.compareTo(a.rating.rating));

          return PatientDoctorsSuccess(
            doctors: doctorsList,
            topRatedDoctors: topRated,
          );
        },
      ),
      onError: (error, stackTrace) => PatientDoctorsError(
        UnexpectedFailure(error.toString()).toLocalizedMessage(),
      ),
    );
  }

  void _onSearchPatientDoctorsRequested(
    SearchPatientDoctorsRequested event,
    Emitter<PatientDoctorsState> emit,
  ) {
    if (state is PatientDoctorsSuccess) {
      final currentState = state as PatientDoctorsSuccess;
      if (event.query == currentState.searchQuery) return;

      final trimmedQuery = event.query.trim().toLowerCase();
      final List<DoctorEntity> filtered;

      if (trimmedQuery.isEmpty) {
        filtered = currentState.doctors;
      } else {
        filtered = currentState.doctors.where((doctor) {
          final nameMatches =
              SearchUtils.matches(doctor.name, trimmedQuery);
          final specialtyMatches = SearchUtils.matches(
                doctor.specialty.localizedName(),
                trimmedQuery,
              ) ||
              SearchUtils.matches(doctor.specialty.en, trimmedQuery) ||
              SearchUtils.matches(doctor.specialty.ar, trimmedQuery);
          return nameMatches || specialtyMatches;
        }).toList();
      }

      emit(
        currentState.copyWith(
          searchQuery: event.query,
          searchResults: filtered,
        ),
      );
    }
  }
}
