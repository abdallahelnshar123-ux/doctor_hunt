part of '../screens/admin_doctors_tab.dart';

class DoctorsWidget extends StatelessWidget {
  const DoctorsWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AdminDoctorsBloc, AdminDoctorsState>(
      buildWhen: (previous, current) =>
          current is AdminDoctorsSuccess || current is AdminDoctorsLoading,
      builder: (context, state) {
        if (state is AdminDoctorsSuccess) {
          if (state.allDoctors.isEmpty) {
            return Expanded(child: _noDoctorFoundWidget(context: context));
          }
          var doctorList = state.selectedSpecialty != null
              ? state.filteredDoctors
              : state.allDoctors;

          return Expanded(
            child: Column(
              mainAxisSize: .min,
              children: [
                DefaultTabController(
                  length: state.specialtyCounts.length + 1,
                  child: TabBar(
                    overlayColor: WidgetStatePropertyAll(AppColors.transparent),
                    onTap: (index) {
                      if (index == 0) {
                        context.read<AdminDoctorsBloc>().add(
                          const AdminFilterDoctorsRequested(null),
                        );
                      } else {
                        final specialty =
                            state.specialtyCounts[index - 1].keys.first;
                        context.read<AdminDoctorsBloc>().add(
                          AdminFilterDoctorsRequested(specialty),
                        );
                      }
                    },
                    tabAlignment: TabAlignment.start,
                    padding: EdgeInsets.symmetric(horizontal: 20),
                    isScrollable: true,
                    dividerColor: AppColors.transparent,
                    indicatorColor: AppColors.transparent,
                    labelPadding: EdgeInsets.symmetric(
                      horizontal: context.width * 0.01,
                    ),
                    tabs: [
                      TabBarWidget(
                        isSelected: state.selectedSpecialty == null,
                        number: state.allDoctors.length,
                        label: t.features.admin.adminDoctorsTab.all,
                      ),
                      ...state.specialtyCounts.map((map) {
                        final specialty = map.keys.first;
                        final label = specialty.localizedName();
                        final number = map.values.first;
                        return TabBarWidget(
                          isSelected: state.selectedSpecialty?.id == specialty.id,
                          number: number,
                          label: label,
                        );
                      }),
                    ],
                  ),
                ),
                Expanded(
                  child: SafeArea(
                    child: ListView.separated(
                      padding: EdgeInsets.all(20),
                      itemBuilder: (context, index) => GestureDetector(
                        onTap: () {
                          AdminDoctorDetailsRoute(
                            doctorList[index],
                          ).push(context);
                        },
                        child: DoctorCard(doctor: doctorList[index]),
                      ),
                      separatorBuilder: (context, index) =>
                          SizedBox(height: 10),
                      itemCount: doctorList.length,
                    ),
                  ),
                ),
              ],
            ),
          );
        }
        return Expanded(child: AdminDoctorsShimmer());
      },
      listenWhen: (previous, current) => current is AdminDoctorsError,
      listener: (context, state) {
        if (state is AdminDoctorsError) {
          SnackBarUtils.showErrorSnackBar(
            context: context,
            message: state.message,
          );
        }
      },
    );
  }

  Widget _noDoctorFoundWidget({required BuildContext context}) {
    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 70, 40, 40),
      children: [
        Image.asset(
          AppAssets.images.noDoctorsFoundImage.path,
          width: context.width / 4,
          height: context.width / 4,
          fit: .fitHeight,
        ),
        Text(
          t.features.admin.adminDoctorsTab.noDoctorsFound,
          style: context.bold16.textPrimary.rubik.copyWith(height: 2),
          textAlign: .center,
        ),
        Text(
          t.features.admin.adminDoctorsTab.noDoctorsDescription,
          style: context.regular12.textSecondary.rubik,
          textAlign: .center,
        ),
      ],
    );
  }
}
