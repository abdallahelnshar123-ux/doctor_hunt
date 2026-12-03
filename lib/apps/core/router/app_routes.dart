import 'dart:async';

import 'package:doctor_hunt/apps/core/data/session/user_session_manager.dart';
import 'package:doctor_hunt/apps/core/data/shared_prefs/user_pref.dart';
import 'package:doctor_hunt/apps/core/di/di.dart';
import 'package:doctor_hunt/apps/features/admin/add_doctor_screen/presentation/controller/add_doctors_bloc.dart';
import 'package:doctor_hunt/apps/features/admin/add_doctor_screen/presentation/screens/add_doctor_screen.dart';
import 'package:doctor_hunt/apps/features/admin/admin_doctors_tab/presentation/controller/admin_doctors_bloc.dart';
import 'package:doctor_hunt/apps/features/admin/admin_main_screen/presentation/screens/admin_main_screen.dart';
import 'package:doctor_hunt/apps/features/admin/admin_profile_screen/presentation/screens/admin_profile_screen.dart';
import 'package:doctor_hunt/apps/features/admin/doctor_details_screen/presentation/controller/admin_doctor_action_bloc.dart';
import 'package:doctor_hunt/apps/features/common/auth/domain/entity/user/doctor.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/forgot_password_screen.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/patient_login_screen.dart';
import 'package:doctor_hunt/apps/features/common/auth/presentation/screens/patient_register_screen.dart';
import 'package:doctor_hunt/apps/features/common/choose_role/presentation/screens/choose_role_screen.dart';
import 'package:doctor_hunt/apps/features/common/onboarding/presentation/screens/onboarding_screen.dart';
import 'package:doctor_hunt/apps/features/doctor/doctor_profile_screen/screen/doctor_profile_screen.dart';
import 'package:doctor_hunt/apps/features/patient/doctor_details_screen/presentation/screens/doctor_details_screen.dart';
import 'package:doctor_hunt/apps/features/patient/find_doctors_screen/presentation/screens/find_doctors_screen.dart';
import 'package:doctor_hunt/apps/features/patient/home_tab/presentation/controller/patient_doctors_bloc.dart';
import 'package:doctor_hunt/apps/features/patient/patient_profile_screen/presentation/screens/patient_profile_screen.dart';
import 'package:doctor_hunt/apps/features/patient/popular_doctor_screen/presentation/screens/popular_doctor_screen.dart';
import 'package:doctor_hunt/apps/features/patient/privacy_policy_screen/presentation/screens/privacy_policy_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../features/admin/appointment_details_screen/presentation/screens/admin_appointment_details_screen.dart';
import '../../features/admin/doctor_details_screen/presentation/screens/admin_doctor_details_screen.dart';
import '../../features/common/auth/domain/entity/user/app_user.dart';
import '../../features/common/auth/domain/entity/user/user_roles.dart';
import '../../features/common/auth/presentation/screens/admin_login_screen.dart';
import '../../features/common/auth/presentation/screens/doctor_login_screen.dart';
import '../../features/doctor/doctor_avaiability_screen/controller/doctor_availability_bloc.dart';
import '../../features/doctor/doctor_avaiability_screen/screen/doctor_availability_screen.dart';
import '../../features/doctor/doctor_main_screen/screen/doctor_main_screen.dart';
import '../../features/doctor/doctor_onboarding_screen/controller/doctor_onboarding_bloc.dart';
import '../../features/doctor/doctor_onboarding_screen/screen/doctor_onboarding_screen.dart';
import '../../features/common/appointments_management/presentation/screens/appointment_details_screen.dart';
import '../data/appointment/models/appointment.dart';
import '../../features/patient/main_screen/presentation/screens/patient_main_screen.dart';
import '../../features/patient/select_time_screen/presentation/controller/select_time_bloc.dart';
import '../../features/patient/select_time_screen/presentation/controller/select_time_event.dart';
import '../../features/patient/select_time_screen/presentation/screens/select_time_screen.dart';
import '../data/models/doctor/doctor_availability.dart';
import '../../features/common/clinic_location_picker/presentation/controller/clinic_location_picker_bloc.dart';
import '../../features/common/clinic_location_picker/presentation/screens/clinic_location_picker_screen.dart';
import '../../../generated/translations.g.dart';

part 'app_routes.g.dart';

@TypedGoRoute<AdminLoginRoute>(path: '/admin_login')
class AdminLoginRoute extends GoRouteData with $AdminLoginRoute {
  const AdminLoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AdminLoginScreen();
  }
}

@TypedGoRoute<PatientLoginRoute>(path: '/patient_login')
class PatientLoginRoute extends GoRouteData with $PatientLoginRoute {
  const PatientLoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return PatientLoginScreen();
  }
}

@TypedGoRoute<DoctorLoginRoute>(path: '/doctor_login')
class DoctorLoginRoute extends GoRouteData with $DoctorLoginRoute {
  const DoctorLoginRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const DoctorLoginScreen();
  }
}

@TypedGoRoute<PatientRegisterRoute>(path: '/register')
class PatientRegisterRoute extends GoRouteData with $PatientRegisterRoute {
  const PatientRegisterRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const PatientRegisterScreen();
  }
}

@TypedGoRoute<ForgotPasswordRoute>(path: '/forget_password')
class ForgotPasswordRoute extends GoRouteData with $ForgotPasswordRoute {
  const ForgotPasswordRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ForgotPasswordScreen();
  }
}

@TypedGoRoute<PatientMainRoute>(path: '/patient_main')
class PatientMainRoute extends GoRouteData with $PatientMainRoute {
  const PatientMainRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<PatientDoctorsBloc>(),
      child: const PatientMainScreen(),
    );
  }
}

@TypedGoRoute<AdminMainRoute>(path: '/admin_main')
class AdminMainRoute extends GoRouteData with $AdminMainRoute {
  const AdminMainRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) =>
          getIt<AdminDoctorsBloc>()..add(AdminGetDoctorsRequested()),
      child: const AdminMainScreen(),
    );
  }
}

@TypedGoRoute<DoctorMainRoute>(path: '/doctor_main')
class DoctorMainRoute extends GoRouteData with $DoctorMainRoute {
  const DoctorMainRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<DoctorAvailabilityBloc>(),
      child: const DoctorMainScreen(),
    );
  }
}

@TypedGoRoute<AdminAppointmentDetailsRoute>(path: '/admin_appointment_details')
class AdminAppointmentDetailsRoute extends GoRouteData
    with $AdminAppointmentDetailsRoute {
  const AdminAppointmentDetailsRoute(this.$extra);

  final Appointment $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AdminAppointmentDetailsScreen(appointment: $extra);
  }
}

@TypedGoRoute<PatientAppointmentDetailsRoute>(
  path: '/patient_appointment_details',
)
class PatientAppointmentDetailsRoute extends GoRouteData
    with $PatientAppointmentDetailsRoute {
  const PatientAppointmentDetailsRoute(this.$extra);

  final Appointment $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AppointmentDetailsScreen(
      appointment: $extra,
      userRole: UserRoles.patient,
    );
  }
}

@TypedGoRoute<DoctorAppointmentDetailsRoute>(
  path: '/doctor_appointment_details',
)
class DoctorAppointmentDetailsRoute extends GoRouteData
    with $DoctorAppointmentDetailsRoute {
  const DoctorAppointmentDetailsRoute(this.$extra);

  final Appointment $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AppointmentDetailsScreen(
      appointment: $extra,
      userRole: UserRoles.doctor,
    );
  }
}

@TypedGoRoute<AddDoctorRoute>(path: '/add_doctor')
class AddDoctorRoute extends GoRouteData with $AddDoctorRoute {
  const AddDoctorRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<AddDoctorsBloc>(),
      child: AddDoctorScreen(),
    );
  }
}

@TypedGoRoute<OnboardingRoute>(path: '/')
class OnboardingRoute extends GoRouteData with $OnboardingRoute {
  const OnboardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const OnboardingScreen();
  }
}

@TypedGoRoute<ChooseRoleRoute>(path: '/choose_role')
class ChooseRoleRoute extends GoRouteData with $ChooseRoleRoute {
  const ChooseRoleRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return const ChooseRoleScreen();
  }
}

@TypedGoRoute<PopularDoctorsRoute>(path: '/popular_doctors')
class PopularDoctorsRoute extends GoRouteData with $PopularDoctorsRoute {
  const PopularDoctorsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<PatientDoctorsBloc>(),
      child: PopularDoctorScreen(),
    );
  }
}

@TypedGoRoute<FindDoctorsRoute>(path: '/find_doctors')
class FindDoctorsRoute extends GoRouteData with $FindDoctorsRoute {
  const FindDoctorsRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<PatientDoctorsBloc>(),
      child: const FindDoctorsScreen(),
    );
  }
}

@TypedGoRoute<PatientDoctorDetailsRoute>(path: '/patient_doctor_details')
class PatientDoctorDetailsRoute extends GoRouteData
    with $PatientDoctorDetailsRoute {
  const PatientDoctorDetailsRoute(this.$extra);

  final DoctorEntity $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return PatientDoctorDetailsScreen(doctor: $extra);
  }
}

@TypedGoRoute<PatientProfileRoute>(path: '/patient_profile')
class PatientProfileRoute extends GoRouteData with $PatientProfileRoute {
  const PatientProfileRoute(this.$extra);

  final AppUserEntity $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return PatientProfileScreen(user: $extra);
  }
}

@TypedGoRoute<AdminProfileRoute>(path: '/admin_profile')
class AdminProfileRoute extends GoRouteData with $AdminProfileRoute {
  const AdminProfileRoute(this.$extra);

  final AppUserEntity $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return AdminProfileScreen(user: $extra);
  }
}

@TypedGoRoute<PrivacyPolicyRoute>(path: '/privacy_policy')
class PrivacyPolicyRoute extends GoRouteData with $PrivacyPolicyRoute {
  const PrivacyPolicyRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return PrivacyPolicyScreen();
  }
}

@TypedGoRoute<AdminDoctorDetailsRoute>(path: '/admin_doctor_details')
class AdminDoctorDetailsRoute extends GoRouteData
    with $AdminDoctorDetailsRoute {
  const AdminDoctorDetailsRoute(this.$extra);

  final DoctorEntity $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<AdminDoctorActionBloc>(),
      child: AdminDoctorDetailsScreen(doctor: $extra),
    );
  }
}

@TypedGoRoute<DoctorProfileRoute>(path: '/doctor_profile')
class DoctorProfileRoute extends GoRouteData with $DoctorProfileRoute {
  const DoctorProfileRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final user = getIt<UserSessionManager>().currentUser;
    if (user is! DoctorEntity) {
      return Scaffold(
        body: Center(child: Text(t.core.errors.userNotAuthenticated)),
      );
    }
    return DoctorProfileScreen(user: user);
  }
}

@TypedGoRoute<DoctorAvailabilityRoute>(path: '/doctor_availability')
class DoctorAvailabilityRoute extends GoRouteData
    with $DoctorAvailabilityRoute {
  const DoctorAvailabilityRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<DoctorAvailabilityBloc>(),
      child: const DoctorAvailabilityScreen(),
    );
  }
}

@TypedGoRoute<DoctorOnboardingRoute>(path: '/doctor_onboarding')
class DoctorOnboardingRoute extends GoRouteData with $DoctorOnboardingRoute {
  const DoctorOnboardingRoute();

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<DoctorOnboardingBloc>(),
      child: const DoctorOnboardingScreen(),
    );
  }
}

@TypedGoRoute<SelectTimeRoute>(path: '/select_time')
class SelectTimeRoute extends GoRouteData with $SelectTimeRoute {
  const SelectTimeRoute(this.$extra);

  final DoctorEntity $extra;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    final doctor = $extra;
    return BlocProvider(
      create: (context) => getIt<SelectTimeBloc>()
        ..add(
          GetDoctorSlotsEvent(
            availability: doctor.availability ?? DoctorAvailability.initial(),
            doctorId: doctor.id,
            startDate: DateTime.now(),
          ),
        ),
      child: SelectTimeScreen(doctor: doctor),
    );
  }
}

@TypedGoRoute<ClinicLocationPickerRoute>(path: '/clinic_location_picker')
class ClinicLocationPickerRoute extends GoRouteData
    with $ClinicLocationPickerRoute {
  const ClinicLocationPickerRoute({
    this.initialLat,
    this.initialLng,
    this.initialAddress,
  });

  final double? initialLat;
  final double? initialLng;
  final String? initialAddress;

  @override
  Widget build(BuildContext context, GoRouterState state) {
    return BlocProvider(
      create: (context) => getIt<ClinicLocationPickerBloc>(),
      child: ClinicLocationPickerScreen(
        initialLat: initialLat,
        initialLng: initialLng,
        initialAddress: initialAddress,
      ),
    );
  }
}

class GoRouterRefreshStream extends ChangeNotifier {
  late final StreamSubscription<dynamic> _subscription;

  GoRouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _subscription = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}

bool isDoctorProfileIncomplete(AppUserEntity? user) {
  if (user is DoctorEntity) {
    final hasNoImage = user.image == null || user.image!.trim().isEmpty;
    final hasNoPhone = user.phone == null || user.phone!.trim().isEmpty;
    final hasNoFee = user.consultationFee == null || user.consultationFee! <= 0;
    final hasNoAvailability =
        user.availability == null || user.availability!.workingDays.isEmpty;
    return hasNoImage || hasNoPhone || hasNoFee || hasNoAvailability;
  }
  return false;
}

GoRouter createRouter({
  required UserSessionManager userSessionManager,
  // AuthBloc? authBloc,
  required UserPrefs userPrefs,
  String initialLocation = '/',
}) {
  return GoRouter(
    routes: $appRoutes,
    initialLocation: initialLocation,
    refreshListenable: GoRouterRefreshStream(
      userSessionManager.authStateStream,
    ),
    redirect: (context, state) {
      final user = userSessionManager.currentUser;
      final isLoggedIn = userSessionManager.isLoggedIn;
      final onboardingDone = userPrefs.onboarding;
      final currentLocation = state.matchedLocation;

      if (!onboardingDone) {
        if (currentLocation != '/') {
          return '/';
        }
        return null;
      }

      final doctorNeedsOnboarding =
          user?.role == UserRoles.doctor && isDoctorProfileIncomplete(user);

      if (currentLocation == '/') {
        if (isLoggedIn) {
          if (user?.role == UserRoles.admin) {
            return '/admin_main';
          } else if (user?.role == UserRoles.doctor) {
            return doctorNeedsOnboarding
                ? '/doctor_onboarding'
                : '/doctor_main';
          } else {
            return '/patient_main';
          }
        } else {
          return '/choose_role';
        }
      }

      const adminRoutes = {
        '/admin_main',
        '/admin_appointment_details',
        '/add_doctor',
        '/admin_profile',
        '/admin_doctor_details',
      };

      const doctorRoutes = {
        '/doctor_main',
        '/doctor_onboarding',
        '/doctor_profile',
        '/doctor_availability',
        '/clinic_location_picker',
        '/doctor_appointment_details',
      };

      const patientRoutes = {
        '/patient_main',
        '/patient_appointment_details',
        '/popular_doctors',
        '/find_doctors',
        '/patient_doctor_details',
        '/patient_profile',
        '/select_time',
      };

      const protectedRoutes = {
        ...adminRoutes,
        ...doctorRoutes,
        ...patientRoutes,
      };

      if (protectedRoutes.contains(currentLocation) && !isLoggedIn) {
        return '/choose_role';
      }

      const authRoutes = {
        '/choose_role',
        '/patient_login',
        '/admin_login',
        '/doctor_login',
        '/register',
      };

      if (isLoggedIn && authRoutes.contains(currentLocation)) {
        if (user?.role == UserRoles.admin) {
          return '/admin_main';
        } else if (user?.role == UserRoles.doctor) {
          return doctorNeedsOnboarding ? '/doctor_onboarding' : '/doctor_main';
        } else {
          return '/patient_main';
        }
      }

      if (isLoggedIn) {
        if (user?.role == UserRoles.doctor) {
          if (adminRoutes.contains(currentLocation) ||
              patientRoutes.contains(currentLocation)) {
            return doctorNeedsOnboarding
                ? '/doctor_onboarding'
                : '/doctor_main';
          }
          if (doctorNeedsOnboarding &&
              currentLocation != '/doctor_onboarding' &&
              currentLocation != '/clinic_location_picker') {
            return '/doctor_onboarding';
          }
          if (!doctorNeedsOnboarding &&
              currentLocation == '/doctor_onboarding') {
            return '/doctor_main';
          }
        }
        if (user?.role == UserRoles.admin &&
            (doctorRoutes.contains(currentLocation) ||
                patientRoutes.contains(currentLocation))) {
          return '/admin_main';
        }
        if (user?.role == UserRoles.patient &&
            (adminRoutes.contains(currentLocation) ||
                doctorRoutes.contains(currentLocation))) {
          return '/patient_main';
        }
      }

      return null;
    },
  );
}

final appRouter = createRouter(
  userSessionManager: getIt<UserSessionManager>(),
  userPrefs: getIt<UserPrefs>(),
);
