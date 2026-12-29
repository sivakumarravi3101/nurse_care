// notification_view.dart
import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/modules/appointment_book/widgets/patient_appointment_details_screen.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';
import 'package:nurse_care/utils/core_utils.dart';

class NotificationView extends ConsumerStatefulWidget {
  const NotificationView({super.key});
  static const String path = "/notification_view";

  @override
  ConsumerState<NotificationView> createState() => _NotificationViewState();
}

class _NotificationViewState extends ConsumerState<NotificationView> {
  late final String _uid;
  String nurseId = '';
  @override
  void initState() {
    super.initState();
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      // handle not signed in state if necessary
      _uid = '';
      return;
    }
    Future.microtask(() async {
      await ref.read(userdetailsProvider.notifier).getNurseById(nurseId);

      await ref
          .read(appointmentProvider.notifier)
          .getAppointmentsForPatient(user.uid);
      final appointments = ref.read(appointmentProvider).appointmentList ?? [];
      final unviewed = appointments.where((a) => a.isViewed == false).toList();

      if (unviewed.isNotEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (var appt in unviewed) {
          final docRef = FirebaseFirestore.instance
              .collection(
                'appointments',
              ) // Ensure this matches your collection name
              .doc(appt.appointmentId);
          batch.update(docRef, {'isViewed': true});
        }
        await batch.commit();
      }
    });
    _uid = user.uid;
  }

  @override
  Widget build(BuildContext context) {
    final appointments = ref.watch(appointmentProvider);
    final data = appointments.appointmentList ?? [];
    final user = FirebaseAuth.instance.currentUser;
    final uid = user?.uid ?? '';
    final isTamil = ref.watch(languageProvider);
    final isLoading = appointments.isLoading ?? false;

    final nurse = ref.watch(userdetailsProvider);
    final loading = nurse.isLoading ?? false;
    if (isLoading || loading) {
      return const Scaffold(
        body: Center(child: AppLoader(animation: Media.loader)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: () {
            context.go(PatientHomeScreen.path);
          },
          icon: Icon(Icons.arrow_back),
        ),
        title: Text(isTamil ? "அறிவிப்புகள்" : 'Notifications'),
        centerTitle: true,
      ),
      body: SafeArea(
        child:
            data.isEmpty
                ? Center(child: _buildEmptyState(context, isTamil))
                : Column(
                  children: [
                    const SizedBox(height: 8),
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        itemCount:
                            appointments.appointmentList
                                ?.where(
                                  (a) =>
                                      a.status ==
                                      AppointmentStatus.acceptedByNurse.value,
                                )
                                .length ??
                            0,
                        separatorBuilder: (_, __) => const Divider(height: 1),
                        itemBuilder: (context, i) {
                          final result =
                              appointments.appointmentList
                                  ?.where(
                                    (a) =>
                                        a.status ==
                                        AppointmentStatus.acceptedByNurse.value,
                                  )
                                  .toList() ??
                              [];

                          if (result.length == 0 || result.isEmpty) {
                            return _buildEmptyState(context, isTamil);
                          }
                          final n = result[i];
                          final isNew =
                              n.isViewed ==
                              false; // This stays true until the provider refreshes
                          nurseId = n.nurseId ?? "";
                          return Container(
                            margin: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(16),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.05),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(16),
                              child: InkWell(
                                onTap: () async {
                                  context.push(
                                    PatientAppointmentDetailsPage.path,
                                    extra: {'appointmentDetails': n},
                                  );
                                  // _showAppointmentDetail(
                                  //   context,
                                  //   n,
                                  //   isTamil,
                                  //   nurse.nurse,
                                  // );
                                },
                                child: IntrinsicHeight(
                                  child: Row(
                                    children: [
                                      // Unread Indicator Sidebar
                                      Container(
                                        width: 4,
                                        color:
                                            isNew
                                                ? ColorsTheme.themeColour
                                                : Colors.transparent,
                                      ),
                                      const SizedBox(width: 16),
                                      // Icon Section
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: (isNew
                                                  ? ColorsTheme.themeColour
                                                  : Colors.green)
                                              .withOpacity(0.1),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isNew
                                              ? Icons.notifications_active
                                              : Icons.notifications_none,
                                          color:
                                              isNew
                                                  ? ColorsTheme.themeColour
                                                  : Colors.green,
                                          size: 20,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      // Content Section
                                      Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            vertical: 16,
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                isTamil
                                                    ? "நிலை: ${AppointmentStatusX.fromValue(n.status).value.toTamil().replaceAll("_", " ").replaceAll("BY NURSE", "")}"
                                                    : "STATUS ${AppointmentStatusX.fromValue(n.status).value.toUpperCase().replaceAll("_", " ").replaceAll("BY NURSE", "")}",
                                                style: TextStyle(
                                                  fontWeight:
                                                      isNew
                                                          ? FontWeight.bold
                                                          : FontWeight.w600,
                                                  fontSize: 13,
                                                  color: const Color(
                                                    0xFF1E293B,
                                                  ),
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              isTamil
                                                  ? SizedBox()
                                                  : Text(
                                                    "Response: ${n.nurseResponse ?? 'Waiting for nurse...'}",
                                                    style: TextStyle(
                                                      fontSize: 13,
                                                      color:
                                                          Colors.grey.shade600,
                                                    ),
                                                  ),
                                            ],
                                          ),
                                        ),
                                      ),
                                      // Time Section
                                      Padding(
                                        padding: const EdgeInsets.only(
                                          right: 16,
                                          top: 16,
                                          bottom: 16,
                                        ),
                                        child: Text(
                                          n.createdAt != null
                                              ? CoreUtils.formatDateTime(
                                                n.createdAt,
                                              )
                                              : '',
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: Colors.green.shade700,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ],
                ),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context, bool isTamil) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32.0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // A soft-colored background for the icon
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.blue.withOpacity(0.1),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.notifications_none_rounded,
                size: 80,
                color: Colors.blue,
              ),
            ),
            const SizedBox(height: 24),
            isTamil
                ? SizedBox()
                : Text(
                  "All caught up!",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.black87,
                  ),
                ),
            const SizedBox(height: 12),
            Text(
              isTamil
                  ? "உங்களிடம் தற்போது எந்த அறிவிப்பும் இல்லை. உங்கள் சந்திப்புகள் தொடர்பான எந்த புதுப்பிப்புகளும் இங்கே தோன்றும்."
                  : "You don't have any notifications right now. Any updates regarding your appointments will appear here.",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 32),
            // Action button to go back or book
            isTamil
                ? SizedBox()
                : OutlinedButton.icon(
                  onPressed: () => context.go(PatientHomeScreen.path),
                  icon: isTamil ? SizedBox() : Icon(Icons.arrow_back),
                  label: isTamil ? SizedBox() : Text("Go Back"),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 12,
                    ),
                    side: const BorderSide(color: Colors.blue),
                  ),
                ),
          ],
        ),
      ),
    );
  }

  void _showAppointmentDetail(
    BuildContext context,
    Appointment n,
    bool isTamil,
    AppUser? nurse,
  ) async {
    final data = nurse?.name ?? '';
    final asyncName = ref.watch(profileNameProvider(data ?? ""));
    final description = ref.watch(
      profileNameProvider(n.problemDescription ?? ""),
    );
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: Colors.grey[300],
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  isTamil ? "நியமன விவரங்கள்" : "Appointment Details",
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const Divider(height: 30),

                _detailItem(
                  Icons.info_outline,
                  isTamil ? "செவிலியர்" : "Nurse",
                  isTamil ? asyncName.value ?? "$data" : data ?? "",
                  //n.status.toUpperCase(),
                ),
                _detailItem(
                  Icons.medical_services_outlined,
                  isTamil ? "கவனிப்பு வகை" : "Type of Care",
                  isTamil
                      ? n.typeOfCare?.toTamil() ?? ""
                      : n.typeOfCare ?? "General",
                ),
                _detailItem(
                  Icons.calendar_today,
                  "Scheduled Time",
                  n.appointmentTimeFrom != null
                      ? CoreUtils.formatDateTime(
                        n.appointmentTimeFrom ?? DateTime.now(),
                      )
                      : "Not set",
                ),
                _detailItem(
                  Icons.notes,
                  isTamil ? "விளக்கம்" : "Description",
                  isTamil
                      ? description.value ?? "${n.problemDescription}"
                      : n.problemDescription ?? "No description provided",
                ),

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      padding: const EdgeInsets.all(16),
                    ),
                    onPressed: () => Navigator.pop(context),
                    child: const Text("Close"),
                  ),
                ),
              ],
            ),
          ),
    );
  }

  Widget _detailItem(IconData icon, String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Icon(icon, size: 22, color: ColorsTheme.layoutTheme),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(fontSize: 12, color: Colors.grey),
                ),
                Text(
                  value,
                  overflow: TextOverflow.ellipsis,
                  maxLines: 2,
                  style: const TextStyle(
                    overflow: TextOverflow.ellipsis,
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return "${date.day}/${date.month} ${date.hour}:${date.minute.toString().padLeft(2, '0')}";
  }
}
