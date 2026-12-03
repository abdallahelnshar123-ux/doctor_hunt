import 'package:flutter/material.dart';

import '../../../../../../generated/style_atoms.dart';
import '../../../../../../generated/translations.g.dart';
import '../../../../../core/data/appointment/models/appointment.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/date_formatter_utils.dart';
import '../../../../../core/widgets/app_container_with_shadow.dart';
import '../../../../../core/widgets/app_scaffold.dart';
import '../../../../../core/widgets/appointment/appointment_review_read_only_widget.dart';
import '../../../../../core/widgets/appointment/appointment_status_chip.dart';
import '../../../../../core/widgets/custom_cached_network_image.dart';
import '../../../../../core/widgets/main_app_bar.dart';
import '../../../auth/domain/entity/user/user_roles.dart';

class AppointmentDetailsScreen extends StatelessWidget {
  const AppointmentDetailsScreen({
    super.key,
    required this.appointment,
    required this.userRole,
  });

  final Appointment appointment;
  final UserRoles userRole;

  @override
  Widget build(BuildContext context) {
    final t = context.t;
    final detailsStrings =
        t.features.common.appointmentsManagement.appointmentDetailsScreen;
    final isDoctor = userRole == UserRoles.doctor;

    return AppScaffold(
      body: Column(
        children: [
          MainAppBar(title: detailsStrings.title),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                _buildText(
                  context: context,
                  text: isDoctor
                      ? detailsStrings.patient
                      : detailsStrings.doctor,
                ),
                _buildPersonCard(
                  title: isDoctor
                      ? appointment.patient.name
                      : appointment.doctor.name,
                  subtitle: isDoctor
                      ? appointment.patient.email
                      : appointment.doctor.specialty.localizedName(),
                  image: isDoctor
                      ? appointment.patient.image
                      : appointment.doctor.image,
                  context: context,
                ),
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    _buildText(
                      context: context,
                      text: detailsStrings.appointment,
                    ),
                    AppointmentStatusChip(status: appointment.status),
                  ],
                ),
                AppContainerWithShadow(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Wrap(
                    spacing: 30,
                    runSpacing: 15,
                    children: [
                      _buildDetailsListTile(
                        icon: Icons.calendar_month_outlined,
                        title: detailsStrings.date,
                        subtitle: DateFormatterUtils.formatLocalizedDate(
                          appointment.sessionTime,
                        ),
                        context: context,
                      ),
                      _buildDetailsListTile(
                        icon: Icons.access_time,
                        title: detailsStrings.time,
                        subtitle: DateFormatterUtils.formatLocalizedTime(
                          appointment.sessionTime,
                        ),
                        context: context,
                      ),
                      _buildDetailsListTile(
                        icon: Icons.payments_outlined,
                        title: detailsStrings.fee,
                        subtitle: t.core.widgets.appointment.feeValue(
                          Fee: appointment.fee.toString(),
                        ),
                        context: context,
                      ),
                    ],
                  ),
                ),
                if (appointment.review != null) ...[
                  const SizedBox(height: 20),
                  AppointmentReviewReadOnlyWidget(
                    review: appointment.review!,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDetailsListTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required BuildContext context,
  }) {
    return Row(
      spacing: 10,
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(7),
          decoration: BoxDecoration(
            color: AppColors.brandPrimary8,
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.brandPrimary),
        ),
        Text.rich(
          TextSpan(
            text: '$title \n',
            style: context.regular9.textSecondary.rubik,
            children: [
              TextSpan(
                text: subtitle,
                style: context.medium11.textTertiary.rubik,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildPersonCard({
    required String title,
    required String subtitle,
    required String? image,
    required BuildContext context,
  }) {
    return AppContainerWithShadow(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        spacing: 15,
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(8),
              image: DecorationImage(
                fit: BoxFit.cover,
                image: CustomCachedNetworkImage.getProvider(image),
              ),
            ),
          ),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: context.medium14.textTertiary.rubik,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  subtitle,
                  style: context.regular12.textCaption.rubik,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildText({required BuildContext context, required String text}) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Text(text, style: context.bold14.textTertiary.rubik),
    );
  }
}
