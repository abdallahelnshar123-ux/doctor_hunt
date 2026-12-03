import 'dart:io';

import 'package:doctor_hunt/apps/core/data/user/repo/user_repository.dart';
import 'package:doctor_hunt/apps/core/di/di.dart';
import 'package:doctor_hunt/apps/core/extensions/failure_extension.dart';
import 'package:doctor_hunt/apps/core/failure/failure.dart';
import 'package:doctor_hunt/apps/core/presentation/controller/user/user_bloc.dart';
import 'package:doctor_hunt/apps/core/presentation/controller/user/user_state.dart';
import 'package:doctor_hunt/apps/core/router/app_routes.dart';
import 'package:doctor_hunt/apps/core/theme/app_colors.dart';
import 'package:doctor_hunt/apps/core/utils/dialog_utils.dart';
import 'package:doctor_hunt/apps/core/utils/snack_bar_utils.dart';
import 'package:doctor_hunt/apps/core/widgets/app_scaffold.dart';
import 'package:doctor_hunt/apps/core/widgets/main_app_bar.dart';
import 'package:doctor_hunt/apps/core/widgets/main_profile_avatar_widget.dart';
import 'package:doctor_hunt/apps/core/widgets/unsaved_changes_pop_scope.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:doctor_hunt/apps/features/doctor/doctor_profile_screen/widget/doctor_profile_form_widget.dart';
import 'package:doctor_hunt/generated/style_atoms.dart';
import 'package:doctor_hunt/generated/translations.g.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_hooks/flutter_hooks.dart';

class DoctorProfileScreen extends HookWidget {
  const DoctorProfileScreen({super.key, required this.user});

  final DoctorEntity user;

  @override
  Widget build(BuildContext context) {
    final selectedImageNotifier = useState<File?>(null);
    final hasChanges = useValueNotifier<bool>(false);
    final onSaveRef = useRef<VoidCallback?>(null);

    return BlocListener<UserBloc, UserState>(
      listener: (context, state) {
        if (state is UserDetailsUpdateLoadingState) {
          DialogUtils.showLoading(context: context);
        } else if (state is UserDetailsUpdateSuccessState) {
          DialogUtils.hideLoading(context: context);
          hasChanges.value = false;
          DialogUtils.showMessage(
            context: context,
            message: t.core.dialogs.profileUpdatedSuccessfully,
            title: t.core.dialogs.success,
            posActionText: t.core.dialogs.ok,
            posAction: () {
              const DoctorMainRoute().go(context);
            },
          );
        } else if (state is UserDetailsUpdateErrorState) {
          DialogUtils.hideLoading(context: context);
          DialogUtils.showMessage(
            context: context,
            message: state.message,
            title: t.core.dialogs.error,
            posActionText: t.core.dialogs.ok,
          );
        }
      },
      child: UnsavedChangesPopScope(
        hasChanges: hasChanges,
        onSave: () => onSaveRef.value?.call(),
        child: AppScaffold(
          body: Column(
            children: [
              MainAppBar(
                backgroundColor: AppColors.brandPrimary,
                title: t.features.doctor.doctorProfileScreen.title,
                titleStyle: context.bold18.white.rubik,
                onPressed: () => Navigator.maybePop(context),
              ),
              MainProfileAvatarWidget(
                user: user,
                selectedImageNotifier: selectedImageNotifier,
                onCameraTap: () async {
                  final result = await getIt<UserRepository>().pickUserImage();
                  result.fold(
                    (failure) {
                      if (failure is! CancelledByUserFailure) {
                        SnackBarUtils.showErrorSnackBar(
                          context: context,
                          message: failure.toLocalizedMessage(),
                        );
                      }
                    },
                    (image) {
                      selectedImageNotifier.value = image;
                    },
                  );
                },
              ),
              Expanded(
                child: DoctorProfileFormWidget(
                  user: user,
                  selectedImageNotifier: selectedImageNotifier,
                  hasChanges: hasChanges,
                  onSaveRef: onSaveRef,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
