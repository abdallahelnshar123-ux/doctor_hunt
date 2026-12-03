import 'package:doctor_hunt/apps/core/presentation/controller/user/user_bloc.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_cached_network_image.dart';
import 'package:doctor_hunt/apps/features/patient/settings_tab/presentation/screens/settings_tab.dart';
import 'package:doctor_hunt/generated/app_assets.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:flutter_svg/svg.dart';
import 'package:kf_drawer/kf_drawer.dart';

import '../../../../../core/di/di.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/dialog_utils.dart';
import '../../../../common/auth/domain/entity/user/app_user.dart';
import '../../../../common/auth/presentation/controller/auth/auth_bloc.dart';
import '../../../../common/auth/presentation/controller/auth/auth_event.dart';
import '../../../../common/auth/presentation/controller/auth/auth_state.dart';
import '../../../../common/appointments_management/presentation/screens/appointments_tab.dart';
import '../../../favourite_tab/presentation/controller/favourite_doctors_bloc.dart';
import '../../../favourite_tab/presentation/screens/favorite_tab.dart';
import '../../../home_tab/presentation/screens/home_tab.dart';

class PatientMainScreen extends HookWidget {
  const PatientMainScreen({super.key});

  static const String _homeAlias = 'home';
  static const String _favouriteAlias = 'favourite';
  static const String _appointmentsAlias = 'appointments';
  static const String _settingsAlias = 'settings';

  @override
  Widget build(BuildContext context) {
    final user = context.select<UserBloc, AppUserEntity?>(
      (bloc) => bloc.currentUser,
    );

    final selectedIndex = useValueNotifier<int>(0);
    final isDrawerOpen = useValueNotifier<bool>(false);

    final tabsList = useRef([
      HomeTab(),
      BlocProvider(
        create: (context) => getIt<FavouriteDoctorsBloc>(),
        child: FavoriteTab(),
      ),
      const AppointmentsTab(),
      SettingsTab(),
    ]);

    final drawerController = useMemoized(
      () => KFDrawerController(
        items: <KFDrawerItem>[
          KFDrawerItem(
            onPressed: () {
              if (selectedIndex.value == 0) return;
              selectedIndex.value = 0;
            },
            alias: _homeAlias,
            icon: buildDrawerIcon(iconName: AppAssets.icons.homeIcon.path),
            text: Text(
              t.features.patient.mainScreen.home,
              style: context.regular16.white.rubik,
            ),
            page: tabsList.value[0],
          ),
          KFDrawerItem(
            onPressed: () {
              if (selectedIndex.value == 1) return;

              selectedIndex.value = 1;
            },
            alias: _favouriteAlias,
            icon: buildDrawerIcon(iconName: AppAssets.icons.favouriteIcon.path),
            text: Text(
              t.features.patient.mainScreen.favourite,
              style: context.regular16.white.rubik,
            ),
            page: tabsList.value[1],
          ),

          KFDrawerItem(
            onPressed: () {
              if (selectedIndex.value == 2) return;

              selectedIndex.value = 2;
            },
            alias: _appointmentsAlias,
            icon: buildDrawerIcon(
              iconName: AppAssets.icons.appointmentsIcon.path,
            ),
            text: Text(
              t.features.patient.mainScreen.appointments,
              style: context.regular16.white.rubik,
            ),
            page: tabsList.value[2],
          ),
          KFDrawerItem(
            onPressed: () {
              if (selectedIndex.value == 3) return;
              selectedIndex.value = 3;
            },
            alias: _settingsAlias,
            icon: buildDrawerIcon(iconName: AppAssets.icons.settingsIcon.path),
            text: Text(
              t.features.patient.mainScreen.settings,
              style: context.regular16.white.rubik,
            ),
            page: tabsList.value[3],
          ),
        ],
        initialPage: tabsList.value[selectedIndex.value],
      ),
      [LocaleSettings.currentLocale],
    );
    useEffect(() {
      return () => drawerController.dispose();
    }, [drawerController]);

    return BlocListener<AuthBloc, AuthState>(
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
      listenWhen: (previous, current) {
        return current is LogoutLoadingState ||
            current is LogoutErrorState ||
            current is UserUnauthenticatedState;
      },
      child: SafeArea(
        top: false,
        child: Scaffold(
          extendBody: true,
          backgroundColor: AppColors.textSecondary,
          body: KFDrawer(
            controller: drawerController,
            drawerWidth: 0.8,
            edgeDragWidth: 50,
            footerPinned: true,
            footer: _buildLogoutButton(context),
            header: _buildHeader(context: context, user: user),
            onDrawerChanged: (value) => isDrawerOpen.value = value,
          ),
          bottomNavigationBar: _buildBottomNavBr(
            selectedIndex: selectedIndex,
            isDrawerOpen: isDrawerOpen,
            drawerController: drawerController,
          ),
        ),
      ),
    );
  }

  Widget _buildHeader({
    required BuildContext context,
    required AppUserEntity? user,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.all(16),
      leading: CircleAvatar(
        radius: 30,
        backgroundColor: AppColors.shimmerBaseColor,
        backgroundImage: CustomCachedNetworkImage.getProvider(user?.image),
      ),
      titleTextStyle: context.medium16.white.rubik,
      subtitleTextStyle: context.regular12.white.rubik,
      title: Text(
        user?.name ?? '-',
        textAlign: .start,
        maxLines: 1,
        overflow: .ellipsis,
      ),
      subtitle: Text(user?.email ?? '-', maxLines: 1, overflow: .ellipsis),
    );
  }

  Widget _buildBottomNavBr({
    required ValueNotifier<int> selectedIndex,
    required ValueNotifier<bool> isDrawerOpen,
    required KFDrawerController drawerController,
  }) {
    return ValueListenableBuilder(
      valueListenable: isDrawerOpen,
      builder: (context, isDrawerOpenValue, child) {
        return ValueListenableBuilder(
          valueListenable: selectedIndex,
          builder: (context, selectedIndexValue, child) {
            return AnimatedSlide(
              offset: isDrawerOpenValue ? const Offset(0, 1) : Offset.zero,
              duration: const Duration(milliseconds: 300),
              curve: Curves.easeInOut,
              child: Container(
                width: double.infinity,
                clipBehavior: .antiAlias,
                decoration: BoxDecoration(
                  color: AppColors.bgPrimary,
                  borderRadius: BorderRadius.only(
                    topRight: Radius.circular(20),
                    topLeft: Radius.circular(20),
                  ),
                ),
                padding: EdgeInsets.symmetric(vertical: 13),
                child: Theme(
                  data: Theme.of(context).copyWith(
                    splashColor: AppColors.transparent,
                    highlightColor: AppColors.transparent,
                    canvasColor: AppColors.bgPrimary,
                  ),

                  child: BottomNavigationBar(
                    type: .fixed,
                    elevation: 0,
                    unselectedLabelStyle: context.semiBold0,
                    selectedLabelStyle: context.semiBold0,
                    backgroundColor: AppColors.transparent,
                    currentIndex: selectedIndexValue,
                    onTap: (index) {
                      if (index == selectedIndexValue) return;

                      switch (index) {
                        case 0:
                          drawerController.selectItem(_homeAlias);
                          selectedIndex.value = 0;
                          break;
                        case 1:
                          drawerController.selectItem(_favouriteAlias);
                          selectedIndex.value = 1;
                          break;
                        case 2:
                          drawerController.selectItem(_appointmentsAlias);
                          selectedIndex.value = 2;

                          break;
                        case 3:
                          drawerController.selectItem(_settingsAlias);
                          selectedIndex.value = 3;
                          break;
                        default:
                          drawerController.selectItem(_homeAlias);
                          selectedIndex.value = 0;
                      }
                    },
                    items: [
                      buildBottomNavigationBarItem(
                        iconName: AppAssets.icons.homeIcon.path,
                        index: 0,
                        selectedIndex: selectedIndexValue,
                        context: context,
                      ),
                      buildBottomNavigationBarItem(
                        iconName: AppAssets.icons.favouriteIcon.path,
                        index: 1,
                        selectedIndex: selectedIndexValue,
                        context: context,
                      ),
                      buildBottomNavigationBarItem(
                        iconName: AppAssets.icons.appointmentsIcon.path,
                        index: 2,
                        selectedIndex: selectedIndexValue,
                        context: context,
                      ),
                      buildBottomNavigationBarItem(
                        iconName: AppAssets.icons.settingsIcon.path,
                        index: 3,
                        selectedIndex: selectedIndexValue,
                        context: context,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget _buildLogoutButton(BuildContext context) {
    return TextButton.icon(
      icon: Icon(Icons.logout),
      style: ButtonStyle(
        shape: WidgetStatePropertyAll(
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        ),
        padding: WidgetStatePropertyAll(EdgeInsets.all(16)),
        backgroundColor: WidgetStatePropertyAll(AppColors.transparent),
        iconColor: WidgetStatePropertyAll(AppColors.white),
        iconSize: WidgetStatePropertyAll(25),
        textStyle: WidgetStatePropertyAll(context.medium20.rubik),
        foregroundColor: WidgetStatePropertyAll(AppColors.white),
      ),

      onPressed: () {
        DialogUtils.showMessage(
          context: context,
          message: t.features.patient.settingsTab.logoutConfirmation,
          title: t.features.patient.settingsTab.logout,
          posActionText: t.core.dialogs.ok,
          posAction: () {
            context.read<AuthBloc>().add(LogoutRequested());
          },
          negActionText: t.core.dialogs.cancel,
        );
      },
      label: Text(t.features.patient.settingsTab.logout),
    );
  }

  BottomNavigationBarItem buildBottomNavigationBarItem({
    required String iconName,
    required int index,
    required int selectedIndex,
    required BuildContext context,
  }) {
    return BottomNavigationBarItem(
      label: '',
      icon: Container(
        padding: EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: index == selectedIndex
              ? AppColors.brandPrimary
              : AppColors.transparent,
          shape: .circle,
        ),
        child: SvgPicture.asset(
          iconName,
          colorFilter: ColorFilter.mode(
            index == selectedIndex ? AppColors.bgPrimary : AppColors.textMuted,
            BlendMode.srcIn,
          ),
          width: 24,
        ),
      ),
    );
  }

  Widget buildDrawerIcon({required String iconName}) {
    return SvgPicture.asset(
      iconName,
      colorFilter: ColorFilter.mode(AppColors.white, BlendMode.srcIn),
      width: 15,
    );
  }
}
