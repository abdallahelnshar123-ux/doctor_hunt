import 'package:doctor_hunt/apps/core/extensions/failure_extension.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:doctor_hunt/apps/core/utils/arabic_search_utils.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:doctor_hunt/apps/features/common/specialties/data/models/specialty_model.dart';
import 'package:doctor_hunt/apps/features/doctor/domain/repository/doctor_repository.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'admin_doctors_event.dart';
part 'admin_doctors_state.dart';

EventTransformer<T> debounce<T>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

@injectable
class AdminDoctorsBloc extends Bloc<AdminDoctorsEvent, AdminDoctorsState> {
  final DoctorRepository _doctorRepository;

  AdminDoctorsBloc(this._doctorRepository) : super(AdminDoctorsInitial()) {
    on<AdminGetDoctorsRequested>(_onGetDoctorsRequested);
    on<AdminFilterDoctorsRequested>(_onFilterDoctorsRequested);
    on<AdminSearchDoctorsRequested>(
      _onSearchDoctorsRequested,
      transformer: debounce(const Duration(milliseconds: 300)),
    );
  }

  Future<void> _onGetDoctorsRequested(
    AdminGetDoctorsRequested event,
    Emitter<AdminDoctorsState> emit,
  ) async {
    emit(AdminDoctorsLoading());
    await emit.forEach(
      _doctorRepository.getDoctorsForAdmin(),
      onData: (result) => result.fold(
        (failure) => AdminDoctorsError(failure.toLocalizedMessage()),
        (doctorsList) {
          int enabledCount = 0;
          final Map<String, ({SpecialtyModel specialty, int count})> countsById =
              {};

          for (var doctor in doctorsList) {
            if (!doctor.disabled) {
              enabledCount++;
            }
            final specialty = doctor.specialty;
            final existing = countsById[specialty.id];
            countsById[specialty.id] = (
              specialty: existing?.specialty ?? specialty,
              count: (existing?.count ?? 0) + 1,
            );
          }

          final List<Map<SpecialtyModel, int>> specialtyCounts = countsById
              .values
              .map((entry) => {entry.specialty: entry.count})
              .toList();

          // Maintain the existing filter and search state if currently in success state
          if (state is AdminDoctorsSuccess) {
            final currentState = state as AdminDoctorsSuccess;
            final updatedFilteredDoctors = _applyFilterAndSearch(
              doctorsList,
              currentState.selectedSpecialty,
            );
            final updatedSearchDoctors = currentState.searchQuery.trim().isEmpty
                ? doctorsList
                : _filterBySearchQuery(doctorsList, currentState.searchQuery);
            return currentState.copyWith(
              allDoctors: doctorsList,
              specialtyCounts: specialtyCounts,
              activeDoctorsCount: enabledCount,
              filteredDoctors: updatedFilteredDoctors,
              searchDoctors: updatedSearchDoctors,
            );
          }

          return AdminDoctorsSuccess(
            allDoctors: doctorsList,
            specialtyCounts: specialtyCounts,
            activeDoctorsCount: enabledCount,
          );
        },
      ),
      onError: (error, stackTrace) => AdminDoctorsError(
        UnexpectedFailure(error.toString()).toLocalizedMessage(),
      ),
    );
  }

  Future<void> _onFilterDoctorsRequested(
    AdminFilterDoctorsRequested event,
    Emitter<AdminDoctorsState> emit,
  ) async {
    final currentState = state;
    if (currentState is AdminDoctorsSuccess) {
      if (event.selectedSpecialty?.id == currentState.selectedSpecialty?.id) {
        return;
      }

      final updatedFilteredDoctors = _applyFilterAndSearch(
        currentState.allDoctors,
        event.selectedSpecialty,
      );

      emit(
        currentState.copyWith(
          selectedSpecialty: event.selectedSpecialty,
          filteredDoctors: updatedFilteredDoctors,
          clearSpecialty: event.selectedSpecialty == null,
        ),
      );
    }
  }

  Future<void> _onSearchDoctorsRequested(
    AdminSearchDoctorsRequested event,
    Emitter<AdminDoctorsState> emit,
  ) async {
    final currentState = state;
    if (currentState is AdminDoctorsSuccess) {
      if (event.query == currentState.searchQuery) return;
      final allDoctors = currentState.allDoctors;

      if (event.query.trim().isEmpty) {
        emit(
          currentState.copyWith(
            searchQuery: event.query,
            searchDoctors: allDoctors,
          ),
        );
        return;
      }

      final searchDoctors = _filterBySearchQuery(allDoctors, event.query);

      emit(
        currentState.copyWith(
          searchQuery: event.query,
          searchDoctors: searchDoctors,
        ),
      );
    }
  }

  List<DoctorEntity> _applyFilterAndSearch(
    List<DoctorEntity> allDoctors,
    SpecialtyModel? specialty,
  ) {
    if (specialty == null) return const [];

    return allDoctors.where((doctor) {
      return doctor.specialty.id == specialty.id;
    }).toList();
  }

  List<DoctorEntity> _filterBySearchQuery(
    List<DoctorEntity> doctors,
    String query,
  ) {
    if (query.trim().isEmpty) return doctors;
    return doctors.where((doctor) {
      return SearchUtils.matches(doctor.name, query) ||
          SearchUtils.matches(doctor.specialty.localizedName(), query) ||
          SearchUtils.matches(doctor.specialty.en, query) ||
          SearchUtils.matches(doctor.specialty.ar, query);
    }).toList();
  }
}
