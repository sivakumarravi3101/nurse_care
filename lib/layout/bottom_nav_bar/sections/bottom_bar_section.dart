import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/admin/view/admin_dashboard.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/admin/view/admin_profile_page.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/screen/nurse_form.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/view/nurse_book.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/modules/constant/user_role.dart';
import 'package:nurse_care/nurse/view/home_view.dart' hide Appointment;
import 'package:nurse_care/nurse/view/nurse_profile_screen.dart';
import 'package:nurse_care/nurse/view/schedule_screen.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';

class BottomBarSection extends ConsumerWidget {
  const BottomBarSection({super.key, required this.activeIndex});

  final int activeIndex;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final role = Appcontext.instance.userRole;
    final isTamil = ref.watch(languageProvider);
    List<BottomNavigationBarItem> nurseNavBar(int isSelected) {
      return [
        _buildBottomNavItem(
          icon: Media.assignmentUnSelect,
          filledIcon: Media.assignmentSelect,
          label: "Dashboard",
          isSelected: isSelected == 0,
        ),
        _buildBottomNavItem(
          icon: Media.appointmentUnselect,
          filledIcon: Media.appointmentSelect,
          label: "Schedule",
          isSelected: isSelected == 1,
        ),
        _buildBottomNavItem(
          icon: Media.nurseProfileUnselect,
          filledIcon: Media.nurseProfileSelect,
          label: "Profile",
          isSelected: isSelected == 2,
        ),
      ];
    }

    List<BottomNavigationBarItem> adminNavBar(int isSelected) {
      return [
        _buildBottomNavItem(
          icon: Media.assignmentUnSelect,
          filledIcon: Media.assignmentSelect,
          label: "Dashboard",
          isSelected: isSelected == 0,
        ),
        _buildBottomNavItem(
          icon: Media.appointmentUnselect,
          filledIcon: Media.appointmentSelect,
          label: "Appointments",
          isSelected: isSelected == 1,
        ),
        _buildBottomNavItem(
          icon: Media.nurseProfileUnselect,
          filledIcon: Media.nurseProfileSelect,
          label: "Profile",
          isSelected: isSelected == 2,
        ),
      ];
    }

    return ValueListenableBuilder(
      valueListenable: DashboardProvider.instance.indexNotifier,
      builder: (_, currentIndex, __) {
        return SizedBox(
          height: 60,
          child: BottomNavigationBar(
            type: BottomNavigationBarType.fixed,
            iconSize: 24,
            currentIndex: currentIndex,
            backgroundColor: ColorsTheme.elevatedButtonColor,
            selectedItemColor: Colors.white,
            unselectedItemColor: Color(0xff5E5F60),
            items:
                role == UserRole.admin
                    ? adminNavBar(currentIndex)
                    : role == UserRole.patient
                    ? [
                      _buildBottomNavItem(
                        icon: Media.homeUnselect,
                        filledIcon: Media.homeSelect,
                        label: isTamil ? "வீடு" : 'Home',
                        isSelected: currentIndex == 0,
                      ),
                      _buildBottomNavItem(
                        icon: Media.appointmentUnselect,
                        filledIcon: Media.appointmentSelect,
                        label: isTamil ? 'சந்திப்பு' : 'Appointment',
                        isSelected: currentIndex == 1,
                      ),

                      // _buildBottomNavItem(
                      //   icon: Media.favUnSelect,
                      //   filledIcon: Media.favSelect,
                      //   label: 'Favourities',
                      //   isSelected: currentIndex == 2,
                      // ),
                      _buildBottomNavItem(
                        icon: Media.patientProfileUnselect,
                        filledIcon: Media.patientProfileSelect,
                        label: isTamil ? 'சுயவிவரம்' : 'Profile',
                        isSelected: currentIndex == 2,
                      ),
                    ]
                    : nurseNavBar(currentIndex),
            onTap: (index) async {
              DashboardProvider.instance.changeIndex(index);
              switch (index) {
                case 0:
                  role == UserRole.admin
                      ? context.go(AdminDashboardScreen.path)
                      : role == UserRole.patient
                      ? context.go(PatientHomeScreen.path)
                      : context.go(DashboardScreen.path);
                  break;

                case 1:
                  role == UserRole.admin
                      ? context.go(AdminHomeScreen.path)
                      : role == UserRole.patient
                      ? context.go(
                        NurseBooking.path,
                        extra: {
                          "book": Appointment(
                            appointmentId: "",
                            patientId: "",
                            nurseId: "",
                            status: "",
                            appointmentTimeFrom: DateTime(2000),
                            createdAt: DateTime(2000),
                            patientLocation: GeoPoint(0, 0),
                            nurseLocation: GeoPoint(0, 0),
                          ),
                          'name': "",
                          'selectedType': careType.first,
                        },
                      )
                      : context.go(ScheduleScreen.path);
                  break;
                case 2:
                  role == UserRole.admin
                      ? context.go(AdminProfilePage.path)
                      : role == UserRole.patient
                      ? context.go(ProfilePage.path)
                      : context.go(NurseProfileScreen.path);
                  break;
              }
            },
          ),
        );
      },
    );
  }

  BottomNavigationBarItem _buildBottomNavItem({
    required String icon,
    required String filledIcon,
    required String label,
    required bool isSelected,
  }) {
    return BottomNavigationBarItem(
      label: label,
      icon: Image.asset(isSelected ? filledIcon : icon, width: 20, height: 20),
    );
  }
}
