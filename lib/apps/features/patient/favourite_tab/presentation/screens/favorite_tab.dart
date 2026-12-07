import 'package:doctor_hunt/apps/core/presentation/controller/user/user_bloc.dart';
import 'package:doctor_hunt/apps/core/widgets/search_text_field_widget.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:doctor_hunt/apps/features/patient/favourite_tab/presentation/widget/favourite_doctor_card.dart';
import 'package:doctor_hunt/apps/features/patient/favourite_tab/presentation/widget/favourite_doctors_shimmer.dart';
import 'package:doctor_hunt/apps/features/patient/home_tab/presentation/controller/patient_doctors_bloc.dart';
import 'package:doctor_hunt/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

import '../../../../../../generated/style_atoms.dart';
import '../../../../../core/presentation/controller/user/user_state.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../common/auth/domain/entity/user/patient.dart';
import '../controller/favourite_doctors_bloc.dart';

class FavoriteTab extends HookWidget {
  const FavoriteTab({super.key});

  @override
  Widget build(BuildContext context) {
    final patientState = context.read<PatientDoctorsBloc>().state;
    final allDoctors = patientState is PatientDoctorsSuccess
        ? patientState.doctors
        : <DoctorEntity>[];

    final patient = context.read<UserBloc>().state.user is PatientEntity
        ? context.read<UserBloc>().state.user as PatientEntity
        : null;
    final initialFavIds = patient?.favDoctors ?? [];

    useEffect(() {
      context.read<FavouriteDoctorsBloc>().add(
        LoadFavoritesEvent(
          allDoctors: allDoctors,
          favoriteDoctorIds: initialFavIds,
        ),
      );
      return null;
    }, const []);
    return MultiBlocListener(
      listeners: [
        BlocListener<PatientDoctorsBloc, PatientDoctorsState>(
          listenWhen: (previous, current) => current is PatientDoctorsSuccess,
          listener: (context, state) {
            if (state is PatientDoctorsSuccess) {
              final user = context.read<UserBloc>().state.user;
              final favIds =
                  user is PatientEntity ? user.favDoctors : <String>[];
              context.read<FavouriteDoctorsBloc>().add(
                LoadFavoritesEvent(
                  allDoctors: state.doctors,
                  favoriteDoctorIds: favIds,
                ),
              );
            }
          },
        ),
        BlocListener<UserBloc, UserState>(
          listenWhen: (previous, current) {
            final previousPatient = previous.user is PatientEntity
                ? previous.user as PatientEntity
                : null;
            final currentPatient = current.user is PatientEntity
                ? current.user as PatientEntity
                : null;
            final prevFavs = previousPatient?.favDoctors ?? [];
            final currFavs = currentPatient?.favDoctors ?? [];
            return prevFavs != currFavs;
          },
          listener: (context, state) {
            final patient = state.user is PatientEntity
                ? state.user as PatientEntity
                : null;
            final newFavIds = patient?.favDoctors ?? [];
            final doctorsState = context.read<PatientDoctorsBloc>().state;
            final doctors = doctorsState is PatientDoctorsSuccess
                ? doctorsState.doctors
                : null;
            context.read<FavouriteDoctorsBloc>().add(
              UpdateFavoriteIdsEvent(newFavIds, allDoctors: doctors),
            );
          },
        ),
      ],
      child: AppScaffold(
        bottomSafeArea: false,
        body: Column(
          spacing: 10,
          children: [
            AppBar(title: Text(t.features.patient.favouriteTab.title)),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SearchTextFieldWidget(
                onTapOutside: (event) {
                  FocusScope.of(context).unfocus();
                },
                onChanged: (query) {
                  context.read<FavouriteDoctorsBloc>().add(
                    SearchFavouriteDoctorsRequested(query),
                  );
                },
              ),
            ),
            Expanded(
              child: SafeArea(
                top: false,
                child: BlocBuilder<FavouriteDoctorsBloc, FavouriteDoctorsState>(
                  builder: (context, state) {
                    if (state is FavouriteDoctorsSuccess) {
                      if (state.filteredDoctors.isEmpty) {
                        if (state.searchQuery?.isNotEmpty ?? false) {
                          return _buildText(
                            text: t.features.patient.favouriteTab
                                .noFavouriteDoctorsMatchSearch,
                            context: context,
                          );
                        } else {
                          return _buildText(
                            text: t.features.patient.favouriteTab
                                .noFavouriteDoctorsDescription,
                            context: context,
                          );
                        }
                      }

                      final currentDoctorsList = state.filteredDoctors;

                      return GridView.builder(
                        padding: EdgeInsets.all(20),
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          childAspectRatio: 180 / 160,
                          mainAxisExtent: 280,
                          mainAxisSpacing: 15,
                          crossAxisSpacing: 15,
                          crossAxisCount: 2,
                        ),
                        itemBuilder: (context, index) => FavouriteDoctorCard(
                          doctor: currentDoctorsList[index],
                        ),
                        itemCount: currentDoctorsList.length,
                      );
                    }
                    return const FavouriteDoctorsShimmer();
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildText({required String text, required BuildContext context}) {
    return Padding(
      padding: const EdgeInsets.all(30),
      child: Center(
        child: Text(
          text,
          style: context.medium16.textTertiary.rubik,
          textAlign: TextAlign.center,
        ),
      ),
    );
  }
}
