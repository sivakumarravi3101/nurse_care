import 'dart:convert';
import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/gender_extension.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/modules/constant/priority.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/enums/gender_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';
import 'package:nurse_care/utils/customer_support.dart';
import 'package:url_launcher/url_launcher.dart';

class PatientAppointmentDetailsPage extends ConsumerStatefulWidget {
  final Appointment appointment;
  const PatientAppointmentDetailsPage({super.key, required this.appointment});
  static const String path = '/patient_appointment_details_page';
  @override
  ConsumerState<PatientAppointmentDetailsPage> createState() =>
      _AppointmentDetailsPageState();
}

class _AppointmentDetailsPageState
    extends ConsumerState<PatientAppointmentDetailsPage>
    with TickerProviderStateMixin {
  late AnimationController _glowController;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
      await ref
          .read(userdetailsProvider.notifier)
          .getNurseById(widget.appointment.nurseId);
      await ref.read(userdetailsProvider.notifier).getUserAdminInfo();
    });

    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _glowController.dispose();
    super.dispose();
  }

  //final bool isUrgent = true;

  @override
  Widget build(BuildContext context) {
    const bgColor = Colors.white;
    // Color(0xFF071E22);
    const cardColor = Color(0xFF10292E);
    const accent = Color(0xFF0FA3B1);
    final appointmentData = widget.appointment;
    final state = ref.watch(userdetailsProvider);
    final user = state.updateUser;
    final nurse = state.nurse;
    final isLoading = state.isLoading ?? false;
    final isTamil = ref.watch(languageProvider);
    final profileImageBase64 = user?.profileImageUrl;
    final adminData = state.admin;
    final isUrgent = widget.appointment.priority == Priority.Urgent.value;
    final contact =
        appointmentData.status == AppointmentStatus.acceptedByNurse.value
            ? nurse?.phone.toString()
            : adminData?.phone.toString();
    if (isLoading) {
      return Scaffold(
        body: SafeArea(
          child: Center(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [AppLoader(animation: Media.loader)],
            ),
          ),
        ),
      );
    }
    return Scaffold(
      backgroundColor: bgColor,
      body: Stack(
        children: [
          /// BACKGROUND GLOW
          Positioned(
            top: -120,
            right: -80,
            child: AnimatedBuilder(
              animation: _glowController,
              builder: (context, child) {
                return Container(
                  width: 260,
                  height: 260,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: accent.withOpacity(0.12),
                    boxShadow: [
                      BoxShadow(
                        color: accent.withOpacity(
                          0.25 + (_glowController.value * 0.2),
                        ),
                        blurRadius: 120,
                        spreadRadius: 40,
                      ),
                    ],
                  ),
                );
              },
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                Expanded(
                  child: CustomScrollView(
                    physics: const BouncingScrollPhysics(),
                    slivers: [
                      /// HEADER
                      SliverToBoxAdapter(
                        child: _buildHeader(
                          isUrgent,
                          user ?? AppUser(),
                          appointmentData,
                          profileImageBase64 ?? "",
                        ),
                      ),

                      /// CONTENT
                      SliverPadding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 12,
                        ),
                        sliver: SliverList(
                          delegate: SliverChildListDelegate([
                            _glassCard(
                              child: _sectionContent(
                                title: "Patient Information",
                                icon: Icons.person_rounded,
                                content: Column(
                                  children: [
                                    _infoTile(
                                      "Patient Name",
                                      "${user?.name ?? ""}",
                                    ),
                                    _infoTile("Age", "${user?.age ?? ""}"),
                                    _infoTile(
                                      "Gender",
                                      "${GenderValue.fromValue(user?.gender ?? 0).name}",
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            _glassCard(
                              child: _sectionContent(
                                title: "Assigned Nurse",
                                icon: Icons.medical_services_rounded,
                                content: Column(
                                  children: [
                                    _infoTile(
                                      "Nurse Name",
                                      "${nurse?.name ?? "-"}",
                                    ),
                                    _infoTile(
                                      "Department",
                                      "${nurse?.specialization ?? "-"}",
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 18),

                            // _glassCard(
                            //   child: _sectionContent(
                            //     title: "Appointment Details",
                            //     icon: Icons.calendar_month_rounded,
                            //     content: Column(
                            //       children: [
                            //         _infoTile(
                            //           "Appointment Date",
                            //           "${CoreUtils.formatDate(appointmentData.appointmentTimeFrom ?? DateTime.now())}",
                            //         ),
                            //         _infoTile(
                            //           "Appointment Time",
                            //           "${CoreUtils.formatTime(appointmentData.appointmentTimeFrom ?? DateTime.now())}",
                            //         ),
                            //         _infoTile("Care Type", "Home Visit"),
                            //       ],
                            //     ),
                            //   ),
                            // ),
                            const SizedBox(height: 18),

                            _glassCard(
                              child: _sectionContent(
                                title: "Problem Description",
                                icon: Icons.description_rounded,
                                content: Container(
                                  width: double.infinity,
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.3),
                                    borderRadius: BorderRadius.circular(18),
                                    border: Border.all(
                                      color: accent.withOpacity(0.15),
                                    ),
                                  ),
                                  child: Text(
                                    "${widget.appointment.problemDescription?.split(".").last ?? '-'}",
                                    style: TextStyle(
                                      color: const Color.fromARGB(
                                        179,
                                        37,
                                        37,
                                        37,
                                      ),
                                      height: 1.6,
                                      fontSize: 14,
                                    ),
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(height: 120),
                          ]),
                        ),
                      ),
                    ],
                  ),
                ),

                /// BOTTOM ACTION BAR
                _bottomBar(appointmentData, isTamil, contact ?? ""),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader(
    bool isUrgent,
    AppUser user,
    Appointment app,
    String profileImageBase64,
  ) {
    return Container(
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(32),
        gradient: const LinearGradient(
          colors: [Color(0xFF0FA3B1), Color(0xFF0B6E79)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0FA3B1).withOpacity(0.3),
            blurRadius: 40,
            spreadRadius: 2,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                ),
              ),

              const Spacer(),

              _priorityBadge(isUrgent),
            ],
          ),

          const SizedBox(height: 20),

          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white.withOpacity(0.15),
            ),
            child: CircleAvatar(
              radius: 55,
              backgroundColor: ColorsTheme.themeColour.withOpacity(0.1),
              backgroundImage:
                  profileImageBase64 != null
                      ? MemoryImage(base64Decode(profileImageBase64))
                      : null,
              child:
                  profileImageBase64 == null
                      ? Icon(
                        Icons.person,
                        size: 50,
                        color: ColorsTheme.themeColour,
                      )
                      : null,
            ),
          ),

          const SizedBox(height: 18),

          Text(
            "${user.name ?? ""}",
            style: TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 10),

          Text(
            "Appointment : ${app.typeOfCare ?? ""}",
            style: TextStyle(
              color: Colors.white.withOpacity(0.7),
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 22),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.12),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.access_time_rounded, color: Colors.white, size: 18),
                SizedBox(width: 10),
                Text(
                  "${CoreUtils.formatDate(app.appointmentTimeFrom ?? DateTime.now())} • ${CoreUtils.formatTime(app.appointmentTimeFrom ?? DateTime.now())}",
                  style: TextStyle(
                    color: Colors.white,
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

  Widget _priorityBadge(bool isUrgent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(30),
        gradient: LinearGradient(
          colors:
              isUrgent
                  ? [const Color(0xFFFF6B6B), const Color(0xFFFF8E53)]
                  : [const Color(0xFF4D96FF), const Color(0xFF0FA3B1)],
        ),
        boxShadow: [
          BoxShadow(
            color:
                isUrgent
                    ? Colors.red.withOpacity(0.45)
                    : Colors.blue.withOpacity(0.35),
            blurRadius: 18,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Text(
        isUrgent ? "URGENT" : "STANDARD",
        style: const TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          letterSpacing: 1,
        ),
      ),
    );
  }

  Widget _glassCard({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
            color: ColorsTheme.elevatedButtonColor,
            //  const Color(0xFF10292E).withOpacity(0.82),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(color: Colors.white.withOpacity(0.6)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                blurRadius: 24,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: child,
        ),
      ),
    );
  }

  Widget _sectionContent({
    required String title,
    required IconData icon,
    required Widget content,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              icon,
              color: const Color.fromARGB(255, 249, 249, 249).withOpacity(0.9),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
        const SizedBox(height: 22),
        content,
      ],
    );
  }

  Widget _infoTile(String title, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: Row(
        children: [
          Expanded(
            child: Text(
              title,
              style: TextStyle(
                color: Colors.white.withOpacity(0.55),
                fontSize: 13,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _bottomBar(Appointment appointment, bool isTamil, String call) {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 26),
      decoration: BoxDecoration(
        color:
        //ColorsTheme.elevatedButtonColor,
        const Color(0xFF0B1F24).withOpacity(0.45),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
      ),
      child: Row(
        children: [
          Expanded(
            child: _actionButton(
              title: "Message",
              icon: Icons.chat_bubble_outline_rounded,
              onTap: () {
                launchUrl(CustomerSupport.whatsAppurl("+91${call}"));
              },
            ),
          ),

          const SizedBox(width: 14),

          Expanded(
            child: _actionButton(
              title: "Call",
              icon: Icons.call_rounded,
              onTap: () {
                CustomerSupport.callDailer("+91${call}");
              },
            ),
          ),

          const SizedBox(width: 14),

          AppointmentStatus.acceptedByNurse.value == appointment.status
              ? SizedBox()
              : Expanded(
                child: _actionButton(
                  title: "Cancel",
                  icon: Icons.cancel,
                  isPrimary: true,
                  onTap:
                      () => _handleCancel(appointment.appointmentId, isTamil),
                ),
              ),
        ],
      ),
    );
  }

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

  Widget _actionButton({
    required String title,
    required IconData icon,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 58,
        decoration: BoxDecoration(
          gradient:
              isPrimary
                  ? const LinearGradient(
                    colors: [Color(0xFF0FA3B1), Color(0xFF59C3C3)],
                  )
                  : null,
          color: isPrimary ? null : Colors.white.withOpacity(0.06),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.06)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 8),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
