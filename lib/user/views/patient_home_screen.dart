import 'dart:convert';
import 'dart:ui';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';

import 'package:nurse_care/auth/service/auth_service.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/helper/location_finder.dart';

import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/view/nurse_book.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/modules/appointment_book/widgets/patient_appointment_details_screen.dart';
import 'package:nurse_care/notification/notification_view.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/user/views/patient_appointment_list.dart';

import 'package:nurse_care/utils/core_utils.dart';
import 'package:nurse_care/utils/customer_support.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

class PatientHomeScreen extends ConsumerStatefulWidget {
  const PatientHomeScreen({super.key});
  static const String path = '/patient_home_screen';
  @override
  ConsumerState<PatientHomeScreen> createState() => _UserHomeScreenState();
}

class _UserHomeScreenState extends ConsumerState<PatientHomeScreen> {
  final service = AuthService();
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String _appVersion = '';
  bool nativeLanguage = false;
  @override
  void initState() {
    super.initState();
    service.checkUserCompleteProfile();
    _loadAppVersion();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
      await ref.read(userdetailsProvider.notifier).getUserAdminInfo();
      await ref
          .read(userdetailsProvider.notifier)
          .updateFcmToken(Appcontext.instance.fcmToken ?? "");
      LocationPermission permission = await Geolocator.checkPermission();

      if (permission == LocationPermission.denied) {
        await _showLocationExplanationDialog();
      } else if (permission == LocationPermission.deniedForever) {
        // Show a snackbar telling them they must go to settings
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Please enable location in App Settings"),
          ),
        );
      } else {
        // Already has permission, just get the position silently
        await LocationService.getCurrentPosition();
      }
    });
  }

  Future<void> _loadAppVersion() async {
    final pkg = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _appVersion = 'Version ${pkg.version}');
  }

  Future<void> _showLocationExplanationDialog() async {
    return showDialog(
      context: context,
      barrierDismissible: false, // Force them to choose
      builder:
          (context) => AlertDialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: const Text("Location Access"),
            content: const Text(
              "Nurse Care needs your location to find the nearest available nurses and provide accurate arrival times. We only use this while the app is active.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text(
                  "Not Now",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
              ElevatedButton(
                onPressed: () async {
                  Navigator.pop(context);
                  // NOW trigger the actual permission request
                  await LocationService.getCurrentPosition();
                },
                child: const Text("Continue"),
              ),
            ],
          ),
    );
  }

  void _showCategoryPicker(BuildContext context, dynamic state, bool isTamil) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      builder: (context) {
        return DraggableScrollableSheet(
          initialChildSize: 0.6,
          maxChildSize: 0.9,
          expand: false,
          builder: (context, scrollController) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Text(
                    isTamil
                        ? "என்ன வகையான கவனிப்பு தேவை?"
                        : "What type of care is needed?",
                    style: TextStyle(
                      fontSize: isTamil ? 14 : 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 15),
                  Expanded(
                    child: ListView.builder(
                      controller: scrollController,
                      itemCount:
                          isTamil ? careTypeTamil.length : careType.length,
                      itemBuilder: (context, index) {
                        final item = careType[index];
                        final itemTamil = careTypeTamil[index];
                        return ListTile(
                          leading: Container(
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: ColorsTheme.themeColour.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(10),
                            ),
                            child: Icon(
                              isTamil ? itemTamil.icon : item.icon,
                              color: ColorsTheme.themeColour,
                              size: 22,
                            ),
                          ),
                          trailing: const Icon(
                            Icons.arrow_forward_ios,
                            size: 12,
                            color: Colors.grey,
                          ),
                          title: Text(isTamil ? itemTamil.title : item.title),
                          onTap: () {
                            final appointment = Appointment(
                              appointmentId: '',
                              patientId: _auth.currentUser?.uid ?? "",
                              nurseId: "",
                              status: "created",
                              appointmentTimeFrom: DateTime.now(),
                              createdAt: DateTime.now(),
                              patientLocation:
                                  state.updateUser?.location ??
                                  const GeoPoint(0.0, 0.0),
                              nurseLocation: const GeoPoint(0, 0),
                            );

                            context.pop();
                            context.go(
                              NurseBooking.path,
                              extra: {
                                "book": appointment,
                                "name": "",
                                "selectedType": item,
                              },
                            );
                            DashboardProvider.instance.indexNotifier.value = 1;
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // Helper to get the truly "Next" upcoming appointment
  Appointment? _getNextScheduled(List<Appointment> appointments) {
    final now = DateTime.now();
    final futureAppts =
        appointments.where((a) {
          return a.appointmentTimeFrom != null &&
              a.appointmentTimeEnd!.isAfter(now) &&
              a.isDeleted == false;
        }).toList();

    if (futureAppts.isEmpty) return null;

    // Sort so the one closest to 'now' is first
    futureAppts.sort(
      (a, b) => a.appointmentTimeFrom!.compareTo(b.appointmentTimeFrom!),
    );
    return futureAppts.first;
  }

  // Helper to calculate total hours for the last 7 days
  // double _calculateWeeklyHours(List<Appointment> appointments) {
  //   final now = DateTime.now();
  //   final lastWeek = now.subtract(const Duration(days: 7));

  //   return appointments
  //       .where((a) {
  //         return a.isDeleted == false &&
  //             a.appointmentTimeFrom != null &&
  //             a.appointmentTimeFrom!.isAfter(lastWeek);
  //         //  &&
  //         // a.appointmentTimeFrom!.isBefore(now);
  //       })
  //       .fold(0.0, (sum, a) {
  //         // If your model has a duration field, use it.
  //         // Otherwise, assuming a default of 1 hour per session for now.
  //         return sum + (a.durationHours ?? 1.0);
  //       });
  // }
  double _calculateWeeklyHours(List<Appointment> appointments) {
    final now = DateTime.now();
    // Set to start of the day 7 days ago to be inclusive
    final lastWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(const Duration(days: 7));

    return appointments
        .where((a) {
          final startTime = a.appointmentTimeFrom;
          if (startTime == null || (a.isDeleted ?? false)) return false;

          // Remove the .isBefore(now) if you want to include UPCOMING appointments in the total
          return startTime.isAfter(lastWeek);
        })
        .fold(0.0, (sum, a) => sum + a.durationHours);
  }

  final ValueNotifier<int> _currentIndex = ValueNotifier<int>(0);
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userdetailsProvider);
    final profileImageBase64 = state.updateUser?.profileImageUrl;
    final patientId = _auth.currentUser?.uid ?? "";
    final appointmentsAsync = ref.watch(patientAppointmentsProvider(patientId));
    final isTamil = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: const Color(0xFFFBFDFF),
      body: RefreshIndicator(
        onRefresh: () async {
          await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
          return ref.refresh(patientAppointmentsProvider(patientId));
        },
        child: SafeArea(
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // CardSwiper(cardBuilder:  (
                //   context,
                //   index,
                //   horizontalThresholdPercentage,
                //   verticalThresholdPercentage,
                // ) =>
                //     _buildStatusStoryCard(activeAppts.first), cardsCount: careType.length),
                _buildNewHeader(
                  state,
                  profileImageBase64,
                  appointmentsAsync,
                  isTamil,
                ),
                const SizedBox(height: 10),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    InkWell(
                      onTap: () {
                        context.push(PatientAppointmentListPage.path);
                        //DashboardProvider.instance.changeIndex(1);
                      },
                      child: Text(
                        textAlign: TextAlign.center,
                        "View All...",
                        style: TextStyles.commonHeading.copyWith(fontSize: 14),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                // LIVE TRACKER LOGIC
                appointmentsAsync.when(
                  data: (appointments) {
                    final now = DateTime.now();

                    // 1. Filter, Sort, and Limit Logic
                    final activeAppts =
                        appointments.where((a) {
                          final status = AppointmentStatusX.fromValue(a.status);
                          final appointmentDate =
                              a.appointmentTimeFrom ??
                              DateTime.fromMillisecondsSinceEpoch(0);
                          // Only show if not completed, not deleted, and NOT expired (after now)
                          return status != AppointmentStatus.completed &&
                              (a.isDeleted ?? false) == false &&
                              appointmentDate.isAfter(
                                now.subtract(const Duration(days: 1)),
                              ); // Give 1 hour buffer
                        }).toList();

                    // 2. Sort by soonest first
                    activeAppts.sort((a, b) {
                      final appointmentDate =
                          a.appointmentTimeFrom ??
                          DateTime.fromMillisecondsSinceEpoch(0);
                      return appointmentDate.compareTo(
                        b.appointmentTimeFrom ?? DateTime.now(),
                      );
                    });

                    // 3. Limit to top 3
                    final displayAppts = activeAppts.take(3).toList();

                    if (displayAppts.isEmpty) {
                      return _buildReadyForCareCard(isTamil);
                    }

                    // 4. Return the Swiper for multiple cards
                    return Column(
                      children: [
                        SizedBox(
                          height: 254, // Adjust based on your card height
                          child: CardSwiper(
                            isDisabled: displayAppts.length > 1 ? false : true,
                            cardsCount: displayAppts.length,
                            numberOfCardsDisplayed:
                                1, // displayAppts.length > 1 ? 2 : 1,
                            backCardOffset: const Offset(0, 10),
                            padding: const EdgeInsets.all(0),
                            onSwipe: (previousIndex, currentIndex, direction) {
                              _currentIndex.value = currentIndex ?? 0;
                              return true;
                            },
                            cardBuilder: (
                              context,
                              index,
                              horizontalThresholdPercentage,
                              verticalThresholdPercentage,
                            ) {
                              return GestureDetector(
                                onTap: () {
                                  context.push(
                                    PatientAppointmentDetailsPage.path,
                                    extra: {
                                      "appointmentDetails": displayAppts[index],
                                    },
                                  );
                                },
                                child: _buildStatusStoryCard(
                                  displayAppts[index],
                                  displayAppts.length > 1,
                                  isTamil,
                                ),
                              );
                            },
                          ),
                        ),
                        if (displayAppts.length > 1)
                          ValueListenableBuilder(
                            valueListenable: _currentIndex,
                            builder: (context, value, child) {
                              return Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(displayAppts.length, (
                                  index,
                                ) {
                                  return AnimatedContainer(
                                    duration: const Duration(milliseconds: 300),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                      vertical: 12,
                                    ),
                                    height: 8,
                                    width: value == index ? 24 : 8,
                                    decoration: BoxDecoration(
                                      color:
                                          value == index
                                              ? ColorsTheme.themeColour
                                              : Colors.grey.withOpacity(0.3),
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  );
                                }),
                              );
                            },
                          ),
                      ],
                    );
                  },
                  loading:
                      () => const Center(
                        child: AppLoader(animation: Media.loader),
                      ),
                  error: (e, s) => _buildReadyForCareCard(isTamil),
                ),
                const SizedBox(height: 30),
                // Update your Care Summary section to this:
                isTamil
                    ? Text("உங்கள் கவனிப்பு சுருக்கம்")
                    : Text(
                      "Your Care Summary",
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                const SizedBox(height: 15),
                appointmentsAsync.when(
                  data: (appointments) {
                    // 1. Filter out deleted items immediately
                    final activeList = appointments;

                    // 2. Calculate dynamic values
                    final nextAppt = _getNextScheduled(activeList);
                    final weeklyHours = _calculateWeeklyHours(activeList);
                    final totalSessions = activeList.length;

                    // 3. Format the Next Visit string
                    String nextVisitText =
                        isTamil
                            ? "வரவிருக்கும் வருகைகள் எதுவும் திட்டமிடப்படவில்லை."
                            : "No upcoming visits scheduled.";
                    if (nextAppt != null) {
                      final dateStr = CoreUtils.formatDateTime(
                        nextAppt.appointmentTimeFrom!,
                      ); // Use your existing util
                      if (nextAppt.appointmentTimeFrom?.isBefore(
                            DateTime.now(),
                          ) ??
                          false) {
                        nextVisitText =
                            isTamil
                                ? "சந்திப்புகளை முன்பதிவு செய்யவும்"
                                : 'Please Book an appointments';
                      }
                      nextVisitText =
                          isTamil
                              ? "உங்கள் அடுத்த வருகை $dateStr"
                              : "Your next visit is $dateStr";
                    }

                    return Column(
                      children: [
                        _buildInfoTile(
                          isTamil ? "பராமரிப்பு நேரம்" : "Care Hours",
                          isTamil
                              ? "இந்த வாரம் நீங்கள் ${weeklyHours.toStringAsFixed(1)} மணிநேர கவனிப்பைப் பெற்றுள்ளீர்கள்"
                              : "You've received ${weeklyHours.toStringAsFixed(1)} hours of care this week.",
                          Icons.timer_outlined,
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTile(
                          isTamil
                              ? "அடுத்து திட்டமிடப்பட்டது"
                              : "Next Scheduled",
                          nextVisitText,
                          Icons.event_available_rounded,
                        ),
                        const SizedBox(height: 12),
                        _buildInfoTile(
                          isTamil ? "மொத்த பதிவு" : "Total History",
                          isTamil
                              ? "$totalSessions அமர்வுகள் பதிவு செய்யப்பட்டன"
                              : "$totalSessions sessions recorded.",
                          Icons.history_rounded,
                        ),
                      ],
                    );
                  },
                  loading:
                      () => const Center(
                        child: AppLoader(animation: Media.loader),
                      ),
                  error:
                      (e, s) => _buildInfoTile(
                        isTamil ? "தகவல் இல்லை" : "No Data",
                        isTamil
                            ? "உங்கள் சுருக்கத்தைப் பார்க்க முன்பதிவு செய்யத் தொடங்குங்கள்."
                            : "Start booking to see your summary.",
                        Icons.info_outline,
                      ),
                ),
                const SizedBox(height: 100),
              ],
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showCategoryPicker(context, state, isTamil),
        backgroundColor: ColorsTheme.themeColour,
        icon: const Icon(Icons.add_task_rounded, color: Colors.white),
        label: Text(
          isTamil ? "புதிய சந்திப்பை பதிவு செய்யவும்" : "Book New Appointment",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  // --- UI COMPONENTS ---

  Widget _buildReadyForCareCard(bool isTamil) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            ColorsTheme.themeColour,
            ColorsTheme.themeColour.withOpacity(0.8),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            isTamil ? "" : "Status: Idle",
            style: TextStyle(color: Colors.white70, fontSize: 14),
          ),
          const SizedBox(height: 8),
          Text(
            isTamil ? "கவனிப்புக்கு தயாரா?" : "Ready for Care?",
            style: TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            isTamil
                ? "வீட்டில் மருத்துவ உதவி தேவையா? இப்போது ஒரு செவிலியரை முன்பதிவு செய்யுங்கள்."
                : "Need medical assistance at home? Book now.",
            style: TextStyle(color: Colors.white, fontSize: 14),
          ),
          const SizedBox(height: 20),
          _statusBadge(
            isTamil
                ? "செயலில் உள்ள சந்திப்புகள் இல்லை"
                : "No active appointments",
          ),
        ],
      ),
    );
  }

  Widget _buildMiniTimeline({
    required int currentStep,
    required Color accentColor,
    required Color onAccentColor,
  }) {
    return Row(
      children: [
        _buildTimelineNode(
          isActive: currentStep >= 1,
          isCurrent: currentStep == 1,
          isCompleted: 1 < currentStep,
          icon: Icons.assignment_turned_in_rounded,
          accentColor: accentColor,
          onAccentColor: onAccentColor,
        ),
        _buildTimelineBar(isActive: currentStep >= 2, accentColor: accentColor),
        _buildTimelineNode(
          isActive: currentStep >= 2,
          isCurrent: currentStep == 2,
          isCompleted: 2 < currentStep,
          icon: Icons.badge_rounded,
          accentColor: accentColor,
          onAccentColor: onAccentColor,
        ),
        _buildTimelineBar(isActive: currentStep >= 3, accentColor: accentColor),
        _buildTimelineNode(
          isActive: currentStep >= 3,
          isCurrent: currentStep == 3,
          isCompleted: false,
          icon: Icons.local_hospital_rounded,
          accentColor: accentColor,
          onAccentColor: onAccentColor,
        ),
      ],
    );
  }

  Widget _buildTimelineBar({
    required bool isActive,
    required Color accentColor,
  }) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 6),
        height: 3,
        decoration: BoxDecoration(
          color:
              isActive
                  ? accentColor.withOpacity(0.90)
                  : Colors.white.withOpacity(0.18),
          borderRadius: BorderRadius.circular(999),
        ),
      ),
    );
  }

  Widget _buildTimelineNode({
    required bool isActive,
    required bool isCurrent,
    required bool isCompleted,
    required IconData icon,
    required Color accentColor,
    required Color onAccentColor,
  }) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: isActive ? accentColor : Colors.white.withOpacity(0.10),
        shape: BoxShape.circle,
        border: Border.all(
          color:
              isActive
                  ? accentColor.withOpacity(0.90)
                  : Colors.white.withOpacity(0.18),
        ),
        boxShadow:
            isCurrent
                ? [
                  BoxShadow(
                    color: accentColor.withOpacity(0.35),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ]
                : [],
      ),
      child: Icon(
        isCompleted ? Icons.check_rounded : icon,
        size: 14,
        color: isActive ? onAccentColor : Colors.white70,
      ),
    );
  }

  // --- Updated Active Card with Cancel Button ---
  Widget _buildStatusStoryCard(
    Appointment latestAppt,
    bool showSwipeHint,
    bool isTamil,
  ) {
    final status = AppointmentStatusX.fromValue(latestAppt.status);

    int currentStep = 1;
    String title =
        isTamil ? "கோரிக்கை பெறப்பட்டது" : "Request Send Successfully";
    String subtext =
        isTamil
            ? "உங்கள் கோரிக்கையை\nமதிப்பாய்வு செய்கிறோம்."
            : "We are reviewing/processing your request.";
    String animationView = Media.requestRecieve;

    if (status == AppointmentStatus.assignedByAdmin) {
      currentStep = 2;
      title = isTamil ? "செவிலியர் நியமனம்" : "Assigning Nurse";
      subtext =
          isTamil
              ? "சிறந்த வல்லுனர்களுடன்\nபொருத்துகிறோம்."
              : "Matching you with the best\nprofessional.";
      animationView = Media.nurseAssign;
    } else if (status == AppointmentStatus.acceptedByNurse) {
      currentStep = 3;
      title = isTamil ? "செவிலியர் தயார்" : "Nurse is on Duty";
      subtext =
          isTamil
              ? "உங்களிடம் பயணம் செய்ய\nதயாராகி வருகிறார்."
              : "A nurse is preparing to travel for you.";
      animationView = Media.nurseOntheWay;
    }

    final rawCareColor =
        careTypeColors[latestAppt.typeOfCare] ?? ColorsTheme.themeColour;
    final accentColor = _uiAccentColor(rawCareColor);
    final onAccentColor = _onColor(accentColor);

    final accentHsl = HSLColor.fromColor(accentColor);

    final cardStart =
        accentHsl
            .withSaturation((accentHsl.saturation * 0.75).clamp(0.35, 0.95))
            .withLightness((accentHsl.lightness * 0.40).clamp(0.16, 0.26))
            .toColor();

    final cardEnd =
        accentHsl
            .withSaturation((accentHsl.saturation * 0.95).clamp(0.35, 0.95))
            .withLightness((accentHsl.lightness * 0.24).clamp(0.08, 0.16))
            .toColor();

    final rawCareText = latestAppt.typeOfCare ?? "Care Request";
    final careText =
        isTamil ? rawCareText.toTamil() : rawCareText.toUpperCase();

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 350;
        final animationBoxSize = isCompact ? 56.0 : 64.0;
        final animationSize = isCompact ? 46.0 : 54.0;

        return ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: BackdropFilter(
            filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
            child: Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(
                horizontal: isCompact ? 14 : 16,
                vertical: isCompact ? 14 : 16,
              ),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    cardStart.withOpacity(0.92),
                    cardEnd.withOpacity(0.98),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
                borderRadius: BorderRadius.circular(24),
                border: Border.all(
                  color: Colors.white.withOpacity(0.14),
                  width: 1,
                ),
                boxShadow: [
                  BoxShadow(
                    color: accentColor.withOpacity(0.22),
                    blurRadius: 20,
                    offset: const Offset(0, 10),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -28,
                    right: -20,
                    child: Container(
                      width: 90,
                      height: 90,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: accentColor.withOpacity(0.14),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: -36,
                    left: -16,
                    child: Container(
                      width: 72,
                      height: 72,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withOpacity(0.05),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      /// top row
                      Row(
                        children: [
                          Expanded(
                            child: Align(
                              alignment: Alignment.centerLeft,
                              child: Container(
                                constraints: BoxConstraints(
                                  maxWidth:
                                      constraints.maxWidth *
                                      (isCompact ? 0.60 : 0.68),
                                ),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 7,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.10),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: accentColor.withOpacity(0.35),
                                  ),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      careIcons[latestAppt.typeOfCare] ??
                                          Icons.medical_services_outlined,
                                      color:
                                          careTypeColors[latestAppt.typeOfCare],
                                      size: 20,
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: Text(
                                        careText,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          color:
                                              careTypeColors[latestAppt
                                                  .typeOfCare],
                                          fontWeight: FontWeight.w700,
                                          fontSize: 12,
                                          letterSpacing: 0.4,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: isCompact ? 8 : 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: accentColor.withOpacity(0.18),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: accentColor.withOpacity(0.35),
                              ),
                            ),
                            child: Text(
                              isTamil
                                  ? "படி $currentStep/3"
                                  : "Step $currentStep/3",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// title + animation
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  title,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize:
                                        isTamil
                                            ? (isCompact ? 15 : 16)
                                            : (isCompact ? 17 : 18.5),
                                    fontWeight: FontWeight.bold,
                                    height: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  subtext,
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    color: Colors.white70,
                                    fontSize: 13,
                                    height: 1.4,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 10),
                          Container(
                            width: animationBoxSize,
                            height: animationBoxSize,
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.08),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: Colors.white.withOpacity(0.10),
                              ),
                            ),
                            child: Center(
                              child: AppLoader(
                                width: animationSize,
                                height: animationSize,
                                animation: animationView,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      /// minimal timeline only
                      _buildMiniTimeline(
                        currentStep: currentStep,
                        accentColor: accentColor,
                        onAccentColor: onAccentColor,
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10.0,
                          vertical: 12.0,
                        ),
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: RichText(
                            text: TextSpan(
                              children: [
                                TextSpan(
                                  text: CoreUtils.formatDateTime(
                                    latestAppt.appointmentTimeFrom ??
                                        DateTime.now(),
                                  ),
                                ),
                                TextSpan(text: " - "),
                                TextSpan(
                                  text: CoreUtils.formatDateTime(
                                    latestAppt.appointmentTimeEnd ??
                                        DateTime.now(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (status != AppointmentStatus.acceptedByNurse) ...[
                        const SizedBox(height: 0),
                        Align(
                          alignment: Alignment.centerRight,
                          child: TextButton.icon(
                            onPressed:
                                () => _handleCancel(
                                  latestAppt.appointmentId,
                                  isTamil,
                                ),
                            style: TextButton.styleFrom(
                              foregroundColor: Colors.white,
                              backgroundColor: Colors.white.withOpacity(0.10),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 8,
                              ),
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                                side: BorderSide(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                            ),
                            icon: const Icon(Icons.close_rounded, size: 15),
                            label: Text(
                              isTamil
                                  ? "கோரிக்கையை ரத்துசெய்ய"
                                  : "Cancel Request",
                              style: const TextStyle(fontSize: 12),
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Color _uiAccentColor(Color color) {
    final hsl = HSLColor.fromColor(color);

    final double newLightness =
        (hsl.lightness < 0.58 ? 0.64 : hsl.lightness)
            .clamp(0.48, 0.72)
            .toDouble();

    final double newSaturation =
        (hsl.saturation + 0.06).clamp(0.45, 0.95).toDouble();

    return hsl
        .withLightness(newLightness)
        .withSaturation(newSaturation)
        .toColor();
  }

  Color _onColor(Color color) {
    return color.computeLuminance() > 0.55 ? Colors.black87 : Colors.white;
  }

  // --- Logic for Cancellation ---
  Future<void> _handleCancel(String appointmentId, bool isTamil) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(
              isTamil ? "கோரிக்கையை ரத்து செய்யவா?" : "Cancel Request?",
            ),
            content: Text(
              isTamil
                  ? "இது உங்கள் அப்பாயிண்ட்மெண்ட் கோரிக்கையை நிரந்தரமாக அகற்றும்."
                  : "This will remove your appointment request permanently.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(isTamil ? "திரும்பி செல்" : "Go Back"),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  isTamil ? "நீக்குவதை உறுதிப்படுத்தவும்" : "Confirm Delete",
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
    );

    if (confirm == true) {
      try {
        // 1.delete from Firestore
        await FirebaseFirestore.instance
            .collection('appointments')
            .doc(appointmentId)
            .update({"isDeleted": true});

        // 2. Refresh the UI
        ref.invalidate(
          patientAppointmentsProvider(_auth.currentUser?.uid ?? ""),
        );

        if (mounted) {
          CoreUtils.showtoast(
            context,
            isTamil
                ? "அப்பாயிண்ட்மெண்ட் கோரிக்கை வெற்றிகரமாக நீக்கப்பட்டது"
                : "Appointment request deleted successfully.",
            Colors.green,
          );
          // ScaffoldMessenger.of(context).showSnackBar(
          //   const SnackBar(
          //     content: Text("Appointment request deleted successfully."),
          //   ),
          // );
        }
      } catch (e) {
        debugPrint("Error deleting appointment: $e");
      }
    }
  }

  void showUserHubSheet(BuildContext context, UserState user, bool isTamil) {
    bool isVerified = user.updateUser?.isProfileDone ?? false;

    final MemeberedAt = DateFormat(
      "dd MMM yyyy",
    ).format(user.updateUser?.createdAt ?? DateTime.now());
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setSheetState) {
            return Container(
              decoration: const BoxDecoration(
                color: Color(0xffF8F9FA), // Subtle off-white for a premium feel
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // --- Drag Handle ---
                  Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 25),

                  // --- 1. Status Section ---
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 10,
                        ),
                      ],
                    ),
                    child: Row(
                      children: [
                        Icon(
                          isVerified
                              ? Icons.verified_user_rounded
                              : Icons.pending_actions_rounded,
                          color: isVerified ? Colors.green : Colors.orange,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isVerified
                                  ? isTamil
                                      ? "பயனர் அங்கீகரிக்கப்பட்டார்"
                                      : "Account Verified"
                                  : "Profile Incomplete",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                color:
                                    isVerified
                                        ? Colors.green.shade700
                                        : Colors.orange.shade700,
                              ),
                            ),
                            Text(
                              isTamil
                                  ? "$MemeberedAt"
                                  : "Member since $MemeberedAt", // You can parse user.createdAt here
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- 2. Language Switcher ---
                  _buildActionCard(
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.translate_rounded,
                              color: ColorsTheme.layoutTheme,
                            ),
                            SizedBox(width: 12),
                            Text(
                              isTamil
                                  ? "பயன்பாட்டு மொழி\n(English / தமிழ்)"
                                  : "App Language (English / தமிழ்)",
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                        Switch(
                          value:
                              Appcontext
                                  .instance
                                  .isNativeLanguage, // Link to your language variable
                          activeColor: ColorsTheme.layoutTheme,
                          onChanged: (val) async {
                            setSheetState(() {
                              nativeLanguage = val;
                            });
                            await Appcontext.instance.setNativeLanguage(val);
                            ref.read(languageProvider.notifier).state = val;

                            debugPrint(
                              "the value of native language ${Appcontext.instance.isNativeLanguage}",
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // --- 3. Contact Support Section ---
                  _buildActionCard(
                    child: Column(
                      children: [
                        _buildSupportTile(
                          icon: Icons.call_outlined,
                          label: isTamil ? "அழைப்பு ஆதரவு" : "Call Support",
                          onTap: () {
                            CustomerSupport.callDailer(
                              "+91${user.admin?.phone ?? ""}",
                            );
                          },
                        ),
                        const Divider(height: 1),
                        _buildSupportTile(
                          icon: Icons.message,
                          label:
                              isTamil ? "WhatsApp ஆதரவு" : "WhatsApp Support",
                          onTap: () {
                            launchUrl(
                              CustomerSupport.whatsAppurl(
                                "+91${user.admin?.phone ?? ""}",
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  // --- 4. App Version ---
                  Text(
                    _appVersion,
                    style: TextStyle(
                      color: ColorsTheme.layoutTheme,
                      fontSize: 14,
                      letterSpacing: 1,
                    ),
                  ),
                  const SizedBox(height: 20),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // --- UI Helper Widgets ---

  Widget _buildActionCard({required Widget child}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: child,
    );
  }

  Widget _buildSupportTile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(icon, size: 22, color: ColorsTheme.themeColour),
      title: Text(
        label,
        style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
      ),
      trailing: const Icon(
        Icons.arrow_forward_ios_rounded,
        size: 14,
        color: Colors.grey,
      ),
      onTap: onTap,
    );
  }

  Widget _statusBadge(String label) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontSize: 12),
      ),
    );
  }

  Widget _buildInfoTile(String title, String subtitle, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade100),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: ColorsTheme.themeColour.withOpacity(0.1),
            child: Icon(icon, color: ColorsTheme.themeColour),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(
                  subtitle,
                  style: TextStyle(color: Colors.grey[600], fontSize: 12),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNewHeader(
    dynamic state,
    String? profileImageBase64,
    AsyncValue<List<Appointment>> appts,
    bool isTamil,
  ) {
    // if (isTamil) here handle null exception
    final asyncName = ref.watch(
      profileNameProvider(state.updateUser?.name ?? ""),
    );
    // final int count = appts.maybeWhen(data: (l) => l.length, orElse: () => 0);
    final int count = appts.maybeWhen(
      data: (l) {
        return l
            .where(
              (a) =>
                  a.isViewed == false &&
                  //a.isDeleted == false &&
                  a.status == AppointmentStatus.acceptedByNurse.value,
            )
            .length;
      },
      orElse: () => 0,
    );
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isTamil ? "வரவேற்கிறோம்" : "Welcome back,",
              style: TextStyle(color: Colors.grey[600], fontSize: 14),
            ),
            GestureDetector(
              onTap: () async {
                showUserHubSheet(context, state, isTamil);
              },
              child: Text(
                asyncName.value ?? state.updateUser?.name ?? "Guest",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 22,
                ),
              ),
            ),
          ],
        ),
        Row(
          children: [
            _notificationIcon(count),
            const SizedBox(width: 12),
            GestureDetector(
              onTap: () {
                context.go(ProfilePage.path);
                DashboardProvider.instance.changeIndex(2);
              },
              child: _profileIcon(profileImageBase64: profileImageBase64),
            ),
          ],
        ),
      ],
    );
  }

  Widget _notificationIcon(int count) {
    return GestureDetector(
      onTap: () => context.push(NotificationView.path),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          const Icon(
            Icons.notifications_none_rounded,
            size: 28,
            color: Colors.black87,
          ),
          if (count > 0)
            Positioned(
              right: -2,
              top: -2,
              child: Container(
                padding: const EdgeInsets.all(4),
                decoration: const BoxDecoration(
                  color: Colors.red,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  '$count',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 8,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _profileIcon({String? profileImageBase64}) {
    return Container(
      width: 45,
      height: 45,
      decoration: BoxDecoration(
        color: Colors.white,
        shape: BoxShape.circle,
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: ClipOval(
        child:
            profileImageBase64 != null
                ? Image.memory(
                  base64Decode(profileImageBase64),
                  fit: BoxFit.cover,
                )
                : Icon(Icons.person_pin_outlined),
      ),
    );
  }
}
