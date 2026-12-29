import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/appointment/screen/nurse_form.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/helper/fcm_v1_service.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/helper/review_remainder_notification.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/modules/appointment_book/view/appointment_details_screen.dart';
import 'package:nurse_care/navigate_map/provider/pharmacy_provider.dart';
import 'package:nurse_care/navigate_map/view/pharmacy_map_screen.dart';
import 'package:nurse_care/navigate_map/view/route_map_screen.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  final bool isAvailable;
  final ValueChanged<bool>? onToggleAvailability;

  static const String path = '/dashboard';

  const DashboardScreen({
    super.key,
    required this.isAvailable,
    this.onToggleAvailability,
  });

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? kmRadius;
  bool? _isProfileDone;
  bool _checkingProfile = true;
  bool? turnOn;
  final user = FirebaseAuth.instance.currentUser;
  @override
  void initState() {
    debugPrint(
      "the value in nurse home screen ${Appcontext.instance.userRole}",
    );

    debugPrint(
      "the value of user role is ${Appcontext.instance.isProfileDone}",
    );
    debugPrint("the value in nurse home screen ${_auth.currentUser?.uid}");
    Future.microtask(() async {
      WidgetsBinding.instance.addPostFrameCallback((_) async {
        final userDoc =
            await FirebaseFirestore.instance
                .collection('users')
                .doc(user?.uid ?? "")
                .get();
        if (!userDoc.exists) {
          return;
        }
        debugPrint("the user role in login page ${userDoc.data()?['role']}");
        final data = userDoc.data()!;

        final bool isProfileDone = data['isProfileDone'] ?? false;
        if (isProfileDone == false) {
          return context.go(NurseSetupScreen.path);
        }
      });
      await ref
          .read(appointmentProvider.notifier)
          .loadNurseDashboard(_auth.currentUser?.uid ?? "");
      await ref
          .read(userdetailsProvider.notifier)
          .getPatientById(_auth.currentUser?.uid);
      // await ref.read(authProvider.notifier).isUserCompleteInfo();
      await ref.read(userdetailsProvider.notifier).getUserAdminInfo();
      await ref
          .read(userdetailsProvider.notifier)
          .updateFcmToken(Appcontext.instance.fcmToken ?? "");
      await ReviewNotificationService().requestPermissions();
    });

    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(userdetailsProvider);
    final map = ref.watch(pharmacyMapProvider);
    final state = ref.watch(appointmentProvider);
    final authLoading = ref.watch(authProvider).isLoading ?? false;
    // final authNurseProfileDone = ref.watch(authProvider).isProfileDone;
    final isLoading = state.isLoading ?? false;
    final admin = user.admin;
    final patient = state.patients;
    final pendingRequests = state.nursePending;
    final acceptedRequests = state.nurseAccepted;

    final now = DateTime.now();
    final upcomingAppointments =
        acceptedRequests
            .where((item) => item.appointmentEndDate?.isAfter(now) ?? false)
            .toList();

    if (isLoading) {
      return Center(child: AppLoader(animation: Media.loader));
    }
    if (authLoading) {
      return Scaffold(body: Center(child: AppLoader(animation: Media.loader)));
    }

    return Scaffold(
      //
      body: RefreshIndicator(
        onRefresh: () async {
          await ref
              .read(appointmentProvider.notifier)
              .loadNurseDashboard(_auth.currentUser?.uid ?? "");
          return ref.invalidate(
            nurseAppointmentsProvider(user.updateUser?.id ?? ""),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(8.0),
          child: CustomScrollView(
            slivers: [
              SliverAppBar(
                title: Text('Hello, ${user.updateUser?.name}'),
                floating: true,
                pinned: true,
                // actions: [
                //   Padding(
                //     padding: const EdgeInsets.symmetric(horizontal: 16.0),
                //     child: Row(
                //       children: [
                //         GestureDetector(
                //           onTap: () {
                //             context.push(
                //               AppointmentDetailsScreen.path,
                //               extra: {"bookId": "9ndme5HriFNI3bSb9ejm"},
                //             );
                //           },
                //           child: Text(
                //             widget.isAvailable ? 'Available' : 'Unavailable',
                //             style: TextStyle(
                //               color:
                //                   widget.isAvailable
                //                       ? Colors.green
                //                       : Colors.red,
                //               fontWeight: FontWeight.bold,
                //             ),
                //           ),
                //         ),
                //         SizedBox(
                //           child: Switch(
                //             value: user.updateUser?.isAvailable ?? false,
                //             onChanged: (bool value) async {
                //               setState(() => turnOn = value);
                //               await ref
                //                   .read(userdetailsProvider.notifier)
                //                   .updateNurseAvailable(
                //                     value,
                //                     user.updateUser?.id ?? "",
                //                   );
                //               if (value == true) {
                //                 await LocationService.updateUserLocation();
                //                 await ref
                //                     .read(userdetailsProvider.notifier)
                //                     .updateFcmToken(
                //                       Appcontext.instance.fcmToken ?? "",
                //                     );
                //               }
                //             },
                //             activeColor: ColorsTheme.themeColour,
                //           ),
                //         ),
                //       ],
                //     ),
                //   ),
                // ],
              ),
              buildDashboardStats(
                appointment:
                    (pendingRequests.length + acceptedRequests.length)
                        .toString(),
                accept: acceptedRequests.length.toString(),
                reject: "0", // nurse rejected items are released, not tracked
                upcoming: upcomingAppointments.length.toString(),
              ),
              //SliverFloatingHeader(child: Text("data")),
              SliverList(
                delegate: SliverChildListDelegate([
                  // ------------------ Pending Requests ------------------
                  if (pendingRequests.isNotEmpty)
                    _buildSectionHeader(context, 'New Appointment Requests'),

                  ...pendingRequests.map((req) {
                    // get correct patient by appointment.patientId
                    final patientData = patient?[req.patientId];

                    return _buildPendingRequestCard(
                      context,
                      req,
                      patientData,
                      user.updateUser,
                      admin,
                    );
                  }).toList(),

                  if (pendingRequests.isEmpty)
                    CoreUtils.buildInfoPlaceholder(
                      'No new requests at the moment. Keep up the great work!',
                      Icons.check_circle_outline,
                    ),

                  const SizedBox(height: 24.0),

                  // ------------------ Upcoming Appointments ------------------
                  if (upcomingAppointments.isEmpty)
                    CoreUtils.buildInfoPlaceholder(
                      'Accept a request to see your schedule here.',
                      Icons.schedule,
                    ),

                  if (upcomingAppointments.isNotEmpty)
                    _buildSectionHeader(context, 'Upcoming Appointments'),

                  ...upcomingAppointments.map((appt) {
                    final patientData = patient?[appt.patientId];

                    return _buildUpcomingAppointmentCard(
                      context,
                      appt,
                      patientData,
                    );
                  }).toList(),

                  const SizedBox(height: 40.0),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildDashboardStats({
    String? appointment,
    String? accept,
    String? reject,
    String? upcoming,
  }) {
    // Replace these with your actual logic from your Appointment collection
    final stats = [
      {
        'title': 'Total Appointments',
        'count': appointment,
        'icon': Icons.assignment,
        'color': Colors.blue,
      },
      {
        'title': 'Accepted',
        'count': accept,
        'icon': Icons.check_circle,
        'color': Colors.green,
      },
      // {
      //   'title': 'Rejected',
      //   'count': reject,
      //   'icon': Icons.cancel,
      //   'color': Colors.red,
      // },
      {
        'title': 'Upcoming',
        'count': upcoming,
        'icon': Icons.event,
        'color': Colors.orange,
      },
    ];

    return SliverGrid.builder(
      // shrinkWrap: true, // Crucial for use inside SingleChildScrollView
      // physics: const NeverScrollableScrollPhysics(),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2, // 2 columns like your image
        crossAxisSpacing: 15,
        mainAxisSpacing: 15,
        childAspectRatio: 1.1, // Adjust this to make cards taller or wider
      ),
      itemCount: stats.length,
      itemBuilder: (context, index) {
        final item = stats[index];
        return _buildDashboardCard(
          title: item['title'] as String,
          count: item['count'] as String,
          icon: item['icon'] as IconData,
          color: item['color'] as Color,
        );
      },
    );
  }

  Widget _buildDashboardCard({
    required String title,
    required String count,
    required IconData icon,
    required Color color,
  }) {
    return Card(
      elevation: 2,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(40), // The "Leaf" curve
          bottomRight: Radius.circular(40), // The "Leaf" curve
          topRight: Radius.circular(8),
          bottomLeft: Radius.circular(8),
        ),
      ),
      child: Container(
        decoration: BoxDecoration(
          border: Border.all(color: color.withOpacity(0.5), width: 1.5),
          borderRadius: const BorderRadius.only(
            topLeft: Radius.circular(40),
            bottomRight: Radius.circular(40),
            topRight: Radius.circular(8),
            bottomLeft: Radius.circular(8),
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 40, color: color),
            const SizedBox(height: 12),
            Text(
              count,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade700, fontSize: 13),
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget for Section Headers
  Widget _buildSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16.0, 16.0, 16.0, 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey[700],
        ),
      ),
    );
  }

  // Helper Widget for Pending Request Card
  Widget _buildPendingRequestCard(
    BuildContext context,
    Appointment appointment,
    AppUser? patient,
    AppUser? nurse,
    AppUser? admin,
  ) {
    String formatDateTime(DateTime dt) {
      return DateFormat("dd MMM yyyy • hh:mm a").format(dt);
    }

    final profileImageBase64 = patient?.profileImageUrl;
    final patientLatitude = appointment.patientLocation.latitude;
    final patientLongitude = appointment.patientLocation.longitude;
    final nurseLatitude = appointment.nurseLocation.latitude;
    final nurseLongitude = appointment.nurseLocation.longitude;
    final location = LocationUtils.calculateDistanceKm(
      patientLatitude,
      patientLongitude,
      nurseLatitude,
      nurseLongitude,
    );
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12.0),
        side: const BorderSide(color: Colors.blue, width: 2),
      ),
      elevation: 4,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          spacing: 8,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  spacing: 4,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Patient: ${patient?.name}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Distance: ${location.toStringAsFixed(2)} km',
                      style: const TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'Time: ${formatDateTime(appointment.appointmentTimeFrom ?? DateTime.now())}',
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                  ],
                ),
                CircleAvatar(
                  minRadius: 35,
                  backgroundColor: Colors.blueGrey,
                  child: ClipOval(
                    child:
                        profileImageBase64 != null
                            ? Image.memory(
                              base64Decode(profileImageBase64),
                              fit: BoxFit.cover,
                              width: 40.0 * 2,
                              height: 40.0 * 2,
                            )
                            : Icon(
                              Icons.person_outline,
                              color: Colors.white,
                              size: 35,
                            ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 8),
            Row(
              spacing: 10,
              mainAxisAlignment: MainAxisAlignment.start,
              children: [
                ElevatedButton.icon(
                  onPressed: () async {
                    final now = DateTime.now();

                    if (appointment.expiresAt != null &&
                        appointment.expiresAt!.isBefore(now)) {
                      CoreUtils.showtoast(
                        context,
                        'Sorry, this assignment has expired. Please refresh the page',
                        Colors.red,
                      );
                      return;
                    }
                    final position = await LocationService.getCurrentPosition();
                    await ref
                        .read(appointmentProvider.notifier)
                        .nurseAcceptAppointment(
                          appointmentId: appointment.appointmentId,
                          nurseId: _auth.currentUser!.uid,
                          nurseLocation: GeoPoint(
                            position?.latitude ?? 0,
                            position?.longitude ?? 0,
                          ),
                        );

                    await FCMV1Service.sendNotification(
                      targetToken: patient?.deviceToken ?? "",
                      title: "Booking Accepted",
                      body: "Nurse ${nurse?.name} is on the way for Care",
                      data: {
                        "bookingId": appointment.appointmentId,
                        "type": AppointmentStatus.acceptedByNurse.value,
                      },
                    );
                    await FCMV1Service.sendNotification(
                      targetToken: admin?.deviceToken ?? "",
                      title: "Booking Accepted",
                      body:
                          "Nurse ${nurse?.name} has accepted appointment with.${patient?.name} at${CoreUtils.formatDateTime(appointment.appointmentTimeFrom ?? DateTime.now())}",
                      data: {
                        "bookingId": appointment.appointmentId,
                        "type": AppointmentStatus.acceptedByNurse.value,
                      },
                    );
                    CoreUtils.showtoast(
                      context,
                      'Appointment with ${patient?.name} accepted!',
                      Colors.green,
                    );
                  },

                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Accept'),
                  style: ElevatedButton.styleFrom(
                    minimumSize: Size(90, 40),
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Decline Button
                OutlinedButton(
                  onPressed: () async {
                    final now = DateTime.now();
                    if (appointment.expiresAt != null &&
                        appointment.expiresAt!.isBefore(now)) {
                      CoreUtils.showtoast(
                        context,
                        'Sorry, this assignment has expired. Please refresh the page.',
                        Colors.red,
                      );
                      return;
                    }
                    await ref
                        .read(appointmentProvider.notifier)
                        .nurseRejectAppointment(
                          appointmentId: appointment.appointmentId,
                          nurseId: _auth.currentUser!.uid,
                        );

                    await FCMV1Service.sendNotification(
                      targetToken: admin?.deviceToken ?? "",
                      title: "Booking Rejected",
                      body:
                          "Nurse ${nurse?.name} has declined appointment with.${patient?.name} at${CoreUtils.formatDateTime(appointment.appointmentTimeFrom ?? DateTime.now())}",
                      data: {
                        "bookingId": appointment.appointmentId,
                        "type": AppointmentStatus.rejectedByNurse.value,
                      },
                    );

                    CoreUtils.showtoast(
                      context,
                      'Appointment with ${patient?.name} rejected!',
                      Colors.red,
                    );
                  },

                  style: OutlinedButton.styleFrom(
                    minimumSize: Size(90, 40),
                    side: const BorderSide(color: Colors.red),
                    foregroundColor: Colors.red,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(18),
                    ),
                  ),

                  child: Row(
                    children: [
                      const Icon(Icons.close, size: 18),
                      Text("Reject"),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Helper Widget for Upcoming Appointment Card
  Widget _buildUpcomingAppointmentCard(
    BuildContext context,
    Appointment appointment,
    AppUser? patient,
  ) {
    final profileImageBase64 = patient?.profileImageUrl;
    final patientLatitude = appointment.patientLocation.latitude;
    final patientLongitude = appointment.patientLocation.longitude;
    final nurseLatitude = appointment.nurseLocation.latitude;
    final nurseLongitude = appointment.nurseLocation.longitude;
    final location = LocationUtils.calculateDistanceKm(
      patientLatitude,
      patientLongitude,
      nurseLatitude,
      nurseLongitude,
    );
    String formatDateTime(DateTime dt) {
      return DateFormat("dd MMM yyyy • hh:mm a").format(dt);
    }

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.0)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Row(
          children: [
            // Avatar
            CircleAvatar(
              minRadius: 30,
              backgroundColor: Colors.blueGrey,
              child: ClipOval(
                child:
                    profileImageBase64 != null
                        ? Image.memory(
                          base64Decode(profileImageBase64),
                          fit: BoxFit.cover,
                          width: 30.0 * 2,
                          height: 30.0 * 2,
                        )
                        : Icon(
                          Icons.person_outline,
                          color: Colors.white,
                          size: 30,
                        ),
              ),
            ),
            const SizedBox(width: 16),

            // Text on left side
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patient?.name ?? "",
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '${CoreUtils.formatDate(appointment.appointmentTimeFrom ?? DateTime.now())}•${CoreUtils.formatTime(appointment.appointmentTimeFrom ?? DateTime.now())}',
                    style: const TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "${location.toStringAsFixed(2)}-km",
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            // Map button on the right
            ElevatedButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder:
                        (_) => RouteMapScreen(
                          nursePos: LatLng(
                            appointment.nurseLocation.latitude,
                            appointment.nurseLocation.longitude,
                          ),
                          patientPos: LatLng(
                            appointment.patientLocation.latitude,
                            appointment.patientLocation.longitude,
                          ),
                        ),
                  ),
                );
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Opening map for ${appointment.patientId}'),
                  ),
                );
              },
              style: ElevatedButton.styleFrom(
                minimumSize: Size(50, 50),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              child: const Text('Map'),
            ),
          ],
        ),
      ),
    );
  }
}
