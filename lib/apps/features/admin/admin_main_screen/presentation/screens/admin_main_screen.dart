import 'package:doctor_hunt/apps/core/utils/dialog_utils.dart';
import 'package:doctor_hunt/apps/features/admin/admin_doctors_tab/presentation/screens/admin_doctors_tab.dart';
import 'package:doctor_hunt/apps/features/admin/admin_patients_tab/presentation/screens/admin_patients_tab.dart';
import 'package:doctor_hunt/apps/features/admin/admin_settings_tab/presentation/screens/admin_settings_tab.dart';
import 'package:doctor_hunt/apps/features/common/appointments_management/presentation/widgets/appointments_view.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/controller/auth/auth_bloc.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/controller/auth/auth_state.dart';
import 'package:doctor_hunt/generated/app_assets.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../../../../core/di/di.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../admin_patients_tab/presentation/controller/admin_patients_bloc.dart';

class AdminMainScreen extends HookWidget {
  const AdminMainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final selectedIndex = useState(0);
    final tabsList = useMemoized(
      () => [
        const AdminDoctorsTab(),
        BlocProvider(
          create: (context) =>
              getIt<AdminPatientsBloc>()..add(AdminGetPatientsRequested()),
          child: const AdminPatientsTab(),
        ),
        const SafeArea(top: false, child: AppointmentsView()),
        const AdminSettingsTab(),
      ],
      const [],
    );

    var t = context.t;
    final List<String> titlesList = [
      t.features.admin.adminMainScreen.doctors,
      t.features.admin.adminPatientsTab.title,
      t.features.common.appointmentsManagement.title,
      t.features.admin.adminMainScreen.settings,
    ];

    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (previous, current) =>
          current is LogoutLoadingState ||
          current is LogoutErrorState ||
          current is UserUnauthenticatedState,
      listener: (context, state) {
        if (state is LogoutLoadingState) {
          DialogUtils.showLoading(context: context);
        } else if (state is LogoutErrorState) {
          DialogUtils.hideLoading(context: context);
          DialogUtils.showMessage(
            posActionText: t.core.dialogs.ok,
            title: t.core.dialogs.error,
            context: context,
            message: state.message,
          );
        } else if (state is UserUnauthenticatedState) {
          DialogUtils.hideLoading(context: context);
        }
      },
      child: Scaffold(
        resizeToAvoidBottomInset: true,
        extendBody: true,
        appBar: AdminAppbar(title: titlesList[selectedIndex.value]),
        body: IndexedStack(index: selectedIndex.value, children: tabsList),
        bottomNavigationBar: Theme(
          data: Theme.of(context).copyWith(
            splashColor: AppColors.transparent,
            highlightColor: AppColors.transparent,
            canvasColor: AppColors.bgPrimary,
          ),
          child: BottomNavigationBar(
            type: .fixed,
            currentIndex: selectedIndex.value,
            elevation: 0,
            unselectedLabelStyle: context.regular12.textSecondary.rubik,
            selectedLabelStyle: context.bold12.brandPrimary.rubik,
            showSelectedLabels: true,
            showUnselectedLabels: true,
            selectedItemColor: AppColors.brandPrimary,
            unselectedItemColor: AppColors.textSecondary,
            backgroundColor: AppColors.bgPrimary,
            onTap: (index) {
              if (selectedIndex.value != index) {
                selectedIndex.value = index;
              }
            },
            items: [
              builtBottomNavigationBarItem(
                iconName: AppAssets.icons.medicalIcon.path,
                label: t.features.admin.adminMainScreen.doctors,
                index: 0,
                selectedIndex: selectedIndex.value,
                context: context,
              ),
              builtBottomNavigationBarItem(
                iconName: AppAssets.icons.patientIcon.path,
                label: t.features.admin.adminMainScreen.patients,
                index: 1,
                selectedIndex: selectedIndex.value,
                context: context,
              ),
              builtBottomNavigationBarItem(
                iconName: AppAssets.icons.appointmentsIcon.path,
                label: t.features.common.appointmentsManagement.title,
                index: 2,
                selectedIndex: selectedIndex.value,
                context: context,
              ),
              builtBottomNavigationBarItem(
                iconName: AppAssets.icons.settingsIcon.path,
                label: t.features.admin.adminMainScreen.settings,
                index: 3,
                selectedIndex: selectedIndex.value,
                context: context,
              ),
            ],
          ),
        ),
      ),
    );
  }

  BottomNavigationBarItem builtBottomNavigationBarItem({
    required String iconName,
    required int index,
    required int selectedIndex,
    required String label,
    required BuildContext context,
  }) {
    return BottomNavigationBarItem(
      label: label,
      icon: Padding(
        padding: const EdgeInsets.all(8.0),
        child: SvgPicture.asset(
          iconName,
          width: 25,
          colorFilter: ColorFilter.mode(
            index == selectedIndex
                ? AppColors.brandPrimary
                : AppColors.textSecondary,
            .srcIn,
          ),
        ),
      ),
    );
  }
}
