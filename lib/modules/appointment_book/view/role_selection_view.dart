import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/admin/view/admin_dashboard.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/screen/nurse_form.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/widgets/user_role_select_screen.dart';
import 'package:nurse_care/modules/constant/user_role.dart';
import 'package:nurse_care/nurse/view/home_view.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';

class RoleSelectionView extends ConsumerStatefulWidget {
  const RoleSelectionView({super.key});
  static const String path = '/role_selection';

  @override
  ConsumerState<RoleSelectionView> createState() => _RoleSelectionViewState();
}

class _RoleSelectionViewState extends ConsumerState<RoleSelectionView> {
  String? token;
  final user = FirebaseAuth.instance.currentUser;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getfcmToken();
    debugPrint("the value of user role is ${Appcontext.instance.userRole}");
    debugPrint(
      "the value of user role is ${Appcontext.instance.isProfileDone}",
    );
    if (user == null) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final userDoc =
          await FirebaseFirestore.instance
              .collection('users')
              .doc(user?.uid ?? "")
              .get();
      if (!userDoc.exists) {
        return;
      } else {
        debugPrint("the user role in login page ${userDoc.data()?['role']}");
        final data = userDoc.data()!;
        final String role = data['role'] ?? '';
        final bool isProfileDone = data['isProfileDone'] ?? false;
        Appcontext.instance.getFCMToken(token ?? '');
        Appcontext.instance.isUserSetupTheirRole(true);
        Appcontext.instance.setUserRole(role);
        debugPrint("the user role in login page $role");

        if (role == UserRole.nurse) {
          return isProfileDone
              ? context.go(DashboardScreen.path)
              : context.go(NurseSetupScreen.path);
        }

        if (role == UserRole.admin) {
          return context.go(AdminDashboardScreen.path);
        }
      }
    });
  }

  Future<void> getfcmToken() async {
    final tkn = await FirebaseMessaging.instance.getToken();
    debugPrint('the user token is $tkn');
    token = tkn;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: ColorsTheme.themeColour,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: Column(
            spacing: 30,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text('i am a ....', style: TextStyles.commonTitleStyle),
              Row(
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: InkWell(
                        onTap: () async {
                          Appcontext.instance.getFCMToken(token ?? '');
                          Appcontext.instance.isUserSetupTheirRole(true);
                          Appcontext.instance.setUserRole(UserRole.nurse);
                          await ref
                              .read(authProvider.notifier)
                              .isRoleSelected(UserRole.nurse);
                          final result =
                              await ref
                                  .read(authProvider.notifier)
                                  .isUserCompleteInfo();
                          Appcontext.instance.setProfileComplete(result);

                          if (!mounted) return;
                          if (result == true) {
                            context.go(DashboardScreen.path);
                          }
                        },
                        child: UserRoleSelectScreen(
                          role: 'Nurse',
                          roleImage: Media.themeIcon,
                          borderColor: Colors.white,
                          containerColor: ColorsTheme.layoutTheme,
                          iconColor: Colors.white,
                          textColor: false,
                        ),
                      ),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(4.0),
                      child: InkWell(
                        onTap: () async {
                          Appcontext.instance.getFCMToken(token ?? '');
                          Appcontext.instance.isUserSetupTheirRole(true);
                          Appcontext.instance.setUserRole(UserRole.patient);
                          LocationService.updateUserLocation();
                          context.go(PatientHomeScreen.path);
                          await ref
                              .read(authProvider.notifier)
                              .isRoleSelected(UserRole.patient);
                          // final result =
                          //     await ref
                          //         .read(authProvider.notifier)
                          //         .isUserCompleteInfo();
                        },
                        child: UserRoleSelectScreen(
                          role: 'Patient',
                          roleImage: Media.patientIcon,
                          borderColor: ColorsTheme.elevatedButtonColor,
                          containerColor: Colors.white,
                          iconColor: ColorsTheme.layoutTheme,
                          textColor: true,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
