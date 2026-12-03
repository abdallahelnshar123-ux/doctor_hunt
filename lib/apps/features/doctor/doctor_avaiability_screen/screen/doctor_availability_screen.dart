import 'package:doctor_hunt/apps/core/data/models/doctor/slot_duration.dart';
import 'package:doctor_hunt/apps/core/data/models/doctor/working_days.dart';
import 'package:doctor_hunt/apps/core/data/models/doctor/working_hour.dart';
import 'package:doctor_hunt/apps/core/presentation/controller/user/user_bloc.dart';
import 'package:doctor_hunt/apps/core/theme/app_colors.dart';
import 'package:doctor_hunt/apps/core/utils/dialog_utils.dart';
import 'package:doctor_hunt/apps/core/utils/snack_bar_utils.dart';
import 'package:doctor_hunt/apps/core/widgets/app_container_with_shadow.dart';
import 'package:doctor_hunt/apps/core/widgets/custom_cached_network_image.dart';
import 'package:doctor_hunt/apps/core/widgets/main_app_bar.dart';
import 'package:doctor_hunt/apps/core/widgets/profile_save_button.dart';
import 'package:doctor_hunt/apps/core/widgets/unsaved_changes_pop_scope.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/app_user.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:doctor_hunt/apps/features/doctor/doctor_avaiability_screen/controller/doctor_availability_bloc.dart';
import 'package:doctor_hunt/apps/features/doctor/doctor_avaiability_screen/controller/doctor_availability_event.dart';
import 'package:doctor_hunt/apps/features/doctor/doctor_avaiability_screen/controller/doctor_availability_state.dart';
import 'package:doctor_hunt/apps/features/doctor/widget/working_days_widget.dart';
import 'package:doctor_hunt/apps/features/doctor/widget/working_hours_widget.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/generated/translations.g.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/widgets/app_scaffold.dart';

class DoctorAvailabilityScreen extends HookWidget {
  const DoctorAvailabilityScreen({
    super.key,
    this.showAppBar = true,
    this.automaticallyImplyLeading = true,
  });

  final bool showAppBar;
  final bool automaticallyImplyLeading;

  @override
  Widget build(BuildContext context) {
    final user = context.select<UserBloc, AppUserEntity?>(
      (bloc) => bloc.currentUser,
    );
    final doctor = user is DoctorEntity ? user : null;

    final initialWorkingDays = useMemoized(
      () => (doctor?.availability?.workingDays ?? []).toSet(),
    );
    final initialStartTime = useMemoized(
      () => doctor?.availability?.startTime ?? WorkingHour.values.first,
    );
    final initialEndTime = useMemoized(
      () => doctor?.availability?.endTime ?? WorkingHour.values.first,
    );
    final initialSlotDuration = useMemoized(
      () => doctor?.availability?.slotDuration ?? SlotDuration.values.first,
    );

    final workingDays = useValueNotifier<List<WorkingDay>>(
      doctor?.availability?.workingDays ?? [],
    );
    final startTime = useRef(initialStartTime);
    final endTime = useRef(initialEndTime);
    final slotDuration = useRef(initialSlotDuration);
    final hasChanges = useValueNotifier<bool>(false);

    void checkForChanges() {
      final isDaysChanged = !setEquals(
        workingDays.value.toSet(),
        initialWorkingDays,
      );
      final isStartTimeChanged = startTime.value != initialStartTime;
      final isEndTimeChanged = endTime.value != initialEndTime;
      final isSlotDurationChanged = slotDuration.value != initialSlotDuration;

      hasChanges.value =
          isDaysChanged ||
          isStartTimeChanged ||
          isEndTimeChanged ||
          isSlotDurationChanged;
    }

    useEffect(() {
      workingDays.addListener(checkForChanges);
      return () => workingDays.removeListener(checkForChanges);
    }, [workingDays]);

    void handleSave() {
      if (startTime.value.hour24 >= endTime.value.hour24) {
        SnackBarUtils.showInfoSnackBar(
          context: context,
          message: t
              .features
              .doctor
              .doctorAvailabilityScreen
              .startTimeMustBeBeforeEndTime,
        );
        return;
      }
      context.read<DoctorAvailabilityBloc>().add(
        UpdateAvailabilityConfigEvent(
          workingDays: workingDays.value,
          startTime: startTime.value,
          endTime: endTime.value,
          slotDuration: slotDuration.value,
        ),
      );
    }

    return BlocListener<DoctorAvailabilityBloc, DoctorAvailabilityState>(
      listener: (context, state) {
        if (state is DoctorAvailabilityError) {
          DialogUtils.hideLoading(context: context);
          SnackBarUtils.showErrorSnackBar(
            context: context,
            message: state.message,
          );
        }
        if (state is DoctorAvailabilitySuccess) {
          DialogUtils.hideLoading(context: context);
          hasChanges.value = false;
          SnackBarUtils.showSuccessSnackBar(
            context: context,
            message: t
                .features
                .doctor
                .doctorAvailabilityScreen
                .dataUpdatedSuccessfully,
          );
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (context.mounted && context.canPop()) {
              context.pop();
            }
          });
        }
        if (state is DoctorAvailabilityLoading) {
          DialogUtils.showLoading(context: context);
        }
      },
      child: UnsavedChangesPopScope(
        hasChanges: hasChanges,
        onSave: handleSave,
        child: AppScaffold(
          body: Column(
            children: [
              MainAppBar(
                title: t.features.doctor.doctorAvailabilityScreen.title,
                onPressed: () => Navigator.maybePop(context),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.all(20),
                  children: [
                    if (doctor != null)
                      _buildDoctorCard(doctor: doctor, context: context),
                    WorkingDaysWidget(workingDays: workingDays),
                    WorkingHoursWidget(
                      startTime: startTime,
                      endTime: endTime,
                      slotDuration: slotDuration,
                      onChanged: checkForChanges,
                    ),
                    const SizedBox(height: 20),
                    ProfileSaveButton(
                      onPressed: handleSave,
                      valueListenable: hasChanges,
                    ),
                    // const SizedBox(height: 80),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDoctorCard({
    required DoctorEntity doctor,
    required BuildContext context,
  }) {
    return AppContainerWithShadow(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                fit: BoxFit.cover,
                image: CustomCachedNetworkImage.getProvider(doctor.image ?? ''),
              ),
            ),
          ),
          const SizedBox(width: 15),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  doctor.name,
                  style: context.medium16.textPrimary.rubik,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  doctor.specialty.localizedName(),
                  style: context.light14.textSecondary.rubik,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          Chip(
            padding: const EdgeInsets.all(5),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(30),
            ),
            side: const BorderSide(width: 0, color: AppColors.transparent),
            backgroundColor: doctor.active
                ? AppColors.brandPrimary20
                : AppColors.statusErrorSurface,
            avatarBoxConstraints: const BoxConstraints.tightFor(width: 15),
            avatar: Icon(
              Icons.circle,
              size: 10,
              color: doctor.active
                  ? AppColors.brandPrimaryDark
                  : AppColors.statusError,
            ),
            label: Text(
              doctor.active
                  ? t.features.doctor.doctorAvailabilityScreen.active
                  : t.features.doctor.doctorAvailabilityScreen.inactive,
              style: doctor.active
                  ? context.medium10.brandPrimaryDark.rubik
                  : context.regular10.statusError.rubik,
            ),
          ),
        ],
      ),
    );
  }
}
