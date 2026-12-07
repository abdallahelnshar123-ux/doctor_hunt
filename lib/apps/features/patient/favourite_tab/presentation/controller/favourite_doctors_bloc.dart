import 'package:doctor_hunt/apps/core/utils/arabic_search_utils.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import 'package:stream_transform/stream_transform.dart';

part 'favourite_doctors_event.dart';
part 'favourite_doctors_state.dart';

EventTransformer<T> _debounce<T>(Duration duration) {
  return (events, mapper) => events.debounce(duration).switchMap(mapper);
}

@injectable
class FavouriteDoctorsBloc
    extends Bloc<FavouriteDoctorsEvent, FavouriteDoctorsState> {
  List<DoctorEntity> _allDoctors = [];
  List<String> _favoriteIds = [];

  FavouriteDoctorsBloc() : super(FavouriteDoctorsInitial()) {
    on<LoadFavoritesEvent>(_onLoadFavoritesEvent);
    on<UpdateFavoriteIdsEvent>(_onUpdateFavoriteIdsEvent);
    on<SearchFavouriteDoctorsRequested>(
      _onSearchFavouriteDoctorsRequested,
      transformer: _debounce(const Duration(milliseconds: 300)),
    );
  }

  void _onLoadFavoritesEvent(
    LoadFavoritesEvent event,
    Emitter<FavouriteDoctorsState> emit,
  ) {
    _allDoctors = event.allDoctors;
    _favoriteIds = event.favoriteDoctorIds;

    final currentQuery = state is FavouriteDoctorsSuccess
        ? (state as FavouriteDoctorsSuccess).searchQuery
        : null;

    if (state is! FavouriteDoctorsSuccess) {
      emit(FavouriteDoctorsLoading());
    }

    if (_favoriteIds.isEmpty) {
      emit(
        FavouriteDoctorsSuccess(
          allFavouriteDoctors: const [],
          filteredDoctors: const [],
          searchQuery: currentQuery,
        ),
      );
      return;
    }

    final favoriteDoctors = _allDoctors
        .where((doc) => _favoriteIds.contains(doc.id))
        .toList();

    final filteredDoctors = _filterDoctors(
      favoriteDoctors,
      currentQuery ?? '',
    );

    emit(
      FavouriteDoctorsSuccess(
        allFavouriteDoctors: favoriteDoctors,
        filteredDoctors: filteredDoctors,
        searchQuery: currentQuery,
      ),
    );
  }

  void _onUpdateFavoriteIdsEvent(
    UpdateFavoriteIdsEvent event,
    Emitter<FavouriteDoctorsState> emit,
  ) {
    if (event.allDoctors != null) {
      _allDoctors = event.allDoctors!;
    }
    _favoriteIds = event.favoriteDoctorIds;

    final currentQuery = state is FavouriteDoctorsSuccess
        ? (state as FavouriteDoctorsSuccess).searchQuery
        : null;

    final updatedFavouriteDoctors = _allDoctors
        .where((doc) => _favoriteIds.contains(doc.id))
        .toList();

    final updatedFilteredDoctors = _filterDoctors(
      updatedFavouriteDoctors,
      currentQuery ?? '',
    );

    emit(
      FavouriteDoctorsSuccess(
        allFavouriteDoctors: updatedFavouriteDoctors,
        filteredDoctors: updatedFilteredDoctors,
        searchQuery: currentQuery,
      ),
    );
  }

  void _onSearchFavouriteDoctorsRequested(
    SearchFavouriteDoctorsRequested event,
    Emitter<FavouriteDoctorsState> emit,
  ) {
    final currentState = state;
    if (currentState is FavouriteDoctorsSuccess) {
      if (event.query == currentState.searchQuery) return;

      final filtered = _filterDoctors(
        currentState.allFavouriteDoctors,
        event.query,
      );

      emit(
        currentState.copyWith(
          searchQuery: event.query,
          filteredDoctors: filtered,
        ),
      );
    }
  }

  List<DoctorEntity> _filterDoctors(
    List<DoctorEntity> doctors,
    String query,
  ) {
    final trimmedQuery = query.trim().toLowerCase();
    if (trimmedQuery.isEmpty) return doctors;

    return doctors.where((doctor) {
      final nameMatches = SearchUtils.matches(doctor.name, trimmedQuery);
      final specialtyMatches = SearchUtils.matches(
            doctor.specialty.localizedName(),
            trimmedQuery,
          ) ||
          SearchUtils.matches(doctor.specialty.en, trimmedQuery) ||
          SearchUtils.matches(doctor.specialty.ar, trimmedQuery);
      return nameMatches || specialtyMatches;
    }).toList();
  }
}
