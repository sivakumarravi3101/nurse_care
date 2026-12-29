import 'dart:collection';

import 'package:flutter/widgets.dart';
import 'package:go_router/go_router.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nurse_care/admin/view/admin_dashboard.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/admin/view/admin_profile_page.dart';
import 'package:nurse_care/admin/view/nurse_request_assign.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/screen/nurse_form.dart';
import 'package:nurse_care/appointment/screen/nurse_request_form.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/screen/forgetpassword_screen.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/auth/screen/registeration_page.dart';
import 'package:nurse_care/layout/bottom_nav_bar/view/navigation_screen.dart';
import 'package:nurse_care/mappls/views/patient_address_map.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/view/appointment_details_screen.dart';
import 'package:nurse_care/modules/appointment_book/view/nurse_book.dart';
import 'package:nurse_care/modules/appointment_book/view/page_views_slider.dart';
import 'package:nurse_care/modules/appointment_book/widgets/patient_appointment_details_screen.dart';
import 'package:nurse_care/navigate_map/view/pharmacy_map_screen.dart';
import 'package:nurse_care/notification/rating_review_view.dart';
import 'package:nurse_care/modules/appointment_book/view/role_selection_view.dart';
import 'package:nurse_care/modules/constant/user_role.dart';

import 'package:nurse_care/navigate_map/view/route_map_screen.dart';
import 'package:nurse_care/notification/notification_view.dart';
import 'package:nurse_care/nurse/view/home_view.dart' hide Appointment;
//import 'package:mappls_gl/mappls_gl.dart' as mappls;
import 'package:nurse_care/nurse/view/nurse_profile_screen.dart';
import 'package:nurse_care/nurse/view/patient_doc_view.dart';
import 'package:nurse_care/nurse/view/schedule_screen.dart';
import 'package:nurse_care/profile/enums/selected_edit_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:latlong2/latlong.dart' as ln;
import 'package:nurse_care/profile/screen/delete_account.dart';
import 'package:nurse_care/profile/screen/medical_history_page.dart';
import 'package:nurse_care/profile/screen/privacy_policy_page.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/profile/screen/setting_page.dart';
import 'package:nurse_care/profile/screen/terms_condition_page.dart';
import 'package:nurse_care/profile/screen/user_form.dart';
import 'package:nurse_care/profile/service/user_details_service.dart';
import 'package:nurse_care/user/views/patient_appointment_list.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';

final rootNavigatorKey = GlobalKey<NavigatorState>();
final _shallNavigatorKey = GlobalKey<NavigatorState>();

final router = GoRouter(
  navigatorKey: rootNavigatorKey,
  debugLogDiagnostics: true,
  refreshListenable: Appcontext.instance,
  initialLocation: PageViewsSlider.path,
  routes: [
    GoRoute(path: '/onboarding', builder: (_, _) => PageViewsSlider()),
    GoRoute(
      path: RegisterationPage.path,
      builder: (context, state) => RegisterationPage(),
    ),
    GoRoute(path: LoginScreen.path, builder: (context, state) => LoginScreen()),
    GoRoute(
      path: ForgetpasswordScreen.path,
      builder: (context, state) {
        final isEmailVerify = state.extra as bool? ?? false;
        return ForgetpasswordScreen(isEmailVerify: isEmailVerify);
      },
    ),
    GoRoute(
      path: RoleSelectionView.path,
      builder: (context, state) => RoleSelectionView(),
    ),
    GoRoute(
      path: NurseSetupScreen.path,
      builder: (_, __) => NurseSetupScreen(),
    ),
    GoRoute(
      path: ReviewScreen.path,
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        final nurseId = data['nurseId'];
        return ReviewScreen(nurseId: nurseId);
      },
    ),

    GoRoute(
      path: RequestDetailAssignNurseScreen.path,
      builder: (context, state) {
        final data = state.extra as Map<String, dynamic>;
        final AppUser user = data['user'];
        final Appointment appointment = data['book'];
        final String id = data['id'];
        return RequestDetailAssignNurseScreen(
          userData: user,
          appointment: appointment,
          appointmentId: id,
        );
      },
    ),
    ShellRoute(
      navigatorKey: _shallNavigatorKey,
      builder: (context, state, child) {
        return NavigationScreen(state: state, child: child);
      },
      routes: [
        GoRoute(
          path: PatientHomeScreen.path,
          builder: (_, __) => PatientHomeScreen(),
        ),
        GoRoute(
          path: NurseRequestForm.path,
          builder: (_, __) => NurseRequestForm(),
        ),
        GoRoute(
          path: NurseBooking.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final Appointment book = data['book'];
            final String name = data['name'];
            final CareType type = data['selectedType'];
            return NurseBooking(data: book, name: name, extra: type);
          },
        ),
        GoRoute(path: ProfilePage.path, builder: (_, __) => ProfilePage()),

        GoRoute(
          path: UserForm.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final AppUser user = data['user'];
            final SelectedEditEnum edit = data['edit'];

            return UserForm(userDetails: user, edit: edit);
          },
        ),

        GoRoute(
          path: PrivacyPolicyPage.path,
          builder: (context, state) => PrivacyPolicyPage(),
        ),
        GoRoute(
          path: TermsConditionPage.path,
          builder: (context, state) => TermsConditionPage(),
        ),
        GoRoute(
          path: DeleteAccount.path,
          builder: (context, state) => DeleteAccount(),
        ),
        GoRoute(
          path: MedicalHistoryPage.path,

          builder: (context, state) => MedicalHistoryPage(),
        ),
        GoRoute(
          path: SettingPage.path,
          builder: (context, state) => SettingPage(),
        ),
        GoRoute(
          path: NurseProfileScreen.path,
          builder: (context, state) => NurseProfileScreen(),
        ),
        GoRoute(
          path: ScheduleScreen.path,
          builder: (context, state) => ScheduleScreen(),
        ),
        GoRoute(
          path: PatientAppointmentListPage.path,
          builder: (context, state) => PatientAppointmentListPage(),
        ),
        GoRoute(
          path: PatientAppointmentDetailsPage.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final Appointment app = data['appointmentDetails'];
            return PatientAppointmentDetailsPage(appointment: app);
          },
        ),
        GoRoute(
          path: PatientDocView.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final patientDoc = data['patientDoc'];
            final appntId = data['appntId'];
            return PatientDocView(pateintDetails: patientDoc, appntId: appntId);
          },
        ),
        GoRoute(
          path: RouteMapScreen.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final nurseDoc = data['nursePos'];
            final patientDoc = data['patientPos'];
            final AppUser user = data['user'];
            return RouteMapScreen(
              patientPos: patientDoc,
              nursePos: nurseDoc,
              user: user,
            );
          },
        ),
        GoRoute(
          path: PharmacyMapScreen.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final nurseDoc = data['pharmacy'];
            final radiusKm = data['radius'];
            return PharmacyMapScreen(nursePos: nurseDoc, radius: radiusKm);
          },
        ),

        GoRoute(
          path: DashboardScreen.path,
          builder: (context, state) => DashboardScreen(isAvailable: true),
        ),
        GoRoute(
          path: NotificationView.path,
          builder: (_, __) => NotificationView(),
        ),
        GoRoute(
          path: AdminDashboardScreen.path,
          builder: (context, state) {
            return AdminDashboardScreen();
          },
        ),
        GoRoute(
          path: AdminHomeScreen.path,
          builder: (_, __) => AdminHomeScreen(),
        ),
        GoRoute(
          path: AdminProfilePage.path,
          builder: (_, __) => AdminProfilePage(),
        ),
        GoRoute(
          path: AppointmentDetailsScreen.path,
          builder: (context, state) {
            final data = state.extra as Map<String, dynamic>;
            final String id = data['bookId'];
            return AppointmentDetailsScreen(appointmentId: id);
          },
        ),
      ],
    ),
  ],
  redirect: (context, state) {
    final appCtx = Appcontext.instance;
    final location = state.matchedLocation;
    if (location == ReviewScreen.path) {
      return null;
    }
    if (!appCtx.hasSeenOnboarding && location == PageViewsSlider.path) {
      return PageViewsSlider.path;
    }

    if (appCtx.hasSeenOnboarding && location == PageViewsSlider.path) {
      return LoginScreen.path;
    }
    if (appCtx.isSignedIn && location == LoginScreen.path) {
      return RoleSelectionView.path;
    }
    if (appCtx.hasSetupCompeleted && appCtx.isSignedIn) {
      final userRole = appCtx.userRole ?? "";
      if (userRole.isEmpty) return RoleSelectionView.path;
      if (location == LoginScreen.path || location == RoleSelectionView.path) {
        if (Appcontext.instance.userRole == UserRole.patient) {
          return PatientHomeScreen.path;
        }
        if (Appcontext.instance.userRole == UserRole.nurse) {
          if (appCtx.userRole == UserRole.nurse &&
              appCtx.isProfileDone != true) {
            return NurseSetupScreen.path;
          }
          return DashboardScreen.path;
        }
        return AdminDashboardScreen.path;
      }
    }
    return null;
  },
);
