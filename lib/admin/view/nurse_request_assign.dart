// import 'dart:ui';
// import 'package:firebase_auth/firebase_auth.dart';
// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:intl/intl.dart';
// import 'package:nurse_care/appointment/model/appointment.dart';
// import 'package:nurse_care/appointment/provider/appointment_provider.dart';
// import 'package:nurse_care/auth/models/user.dart';
// import 'package:nurse_care/core/common/widgets/app_loader.dart';
// import 'package:nurse_care/core/extension/context_extension.dart';
// import 'package:nurse_care/core/helper/fcm_v1_service.dart';
// import 'package:nurse_care/core/res/media.dart';
// import 'package:nurse_care/core/style/colors.dart';
// import 'package:nurse_care/core/style/text.dart';
// import 'package:nurse_care/nurse/enum/status_enum.dart';
// import 'package:nurse_care/profile/provider/user_details_provider.dart';
// import 'package:nurse_care/utils/core_utils.dart';

// class RequestDetailAssignNurseScreen extends ConsumerStatefulWidget {
//   final AppUser? userData;
//   final Appointment? appointment;
//   final String appointmentId;

//   const RequestDetailAssignNurseScreen({
//     super.key,
//     this.appointment,
//     this.userData,
//     required this.appointmentId,
//   });
//   static const String path = "/assign_request_nurse";

//   static const brandColor = Color.fromARGB(209, 6, 127, 140);

//   @override
//   ConsumerState<RequestDetailAssignNurseScreen> createState() =>
//       _RequestDetailAssignNurseScreenState();
// }

// class _RequestDetailAssignNurseScreenState
//     extends ConsumerState<RequestDetailAssignNurseScreen> {
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     Future.microtask(() async {
//       await ref.read(userdetailsProvider.notifier).getListOfNurses();
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(appointmentProvider);
//     final nurses = ref.watch(userdetailsProvider).nurses;
//     final appointment = state.appointmentList?.firstWhere(
//       (a) => a.appointmentId == widget.appointmentId,
//     );
//     final isLoading = state.isLoading ?? false;
//     print("appointment id is ${widget.appointment?.appointmentId}");
//     final theme = Theme.of(context);
//     return Scaffold(
//       backgroundColor: Color.fromARGB(209, 30, 125, 135),
//       appBar: AppBar(
//         title: const Text('Request Details'),
//         centerTitle: true,
//         backgroundColor: const Color.fromARGB(209, 30, 125, 135),
//       ),
//       body:
//           isLoading
//               ? Center(child: AppLoader(animation: Media.loader))
//               : Container(
//                 height: context.height,
//                 decoration: const BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       RequestDetailAssignNurseScreen.brandColor,
//                       Color(0xFF0F172A),
//                     ],
//                   ),
//                 ),
//                 child: SingleChildScrollView(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       _RequestDetailsCard(theme, appointment, widget.userData),
//                       const SizedBox(height: 28),
//                       Text(
//                         'Available Nurses',
//                         style: theme.textTheme.titleLarge?.copyWith(
//                           color: Colors.white,
//                           fontWeight: FontWeight.w600,
//                         ),
//                       ),
//                       const SizedBox(height: 12),
//                       _NurseList(widget.appointment, nurses),
//                       const SizedBox(height: 140),
//                     ],
//                   ),
//                 ),
//               ),
//     );
//   }
// }

// /* -------------------- Request Details -------------------- */

// class _RequestDetailsCard extends StatelessWidget {
//   final ThemeData theme;
//   final AppUser? userData;
//   final Appointment? appointment;
//   const _RequestDetailsCard(this.theme, this.appointment, this.userData);
//   String formatDateTime(DateTime dt) {
//     return DateFormat("dd MMM  hh:mm a").format(dt);
//   }

//   @override
//   Widget build(BuildContext context) {
//     return ClipRRect(
//       borderRadius: BorderRadius.circular(20),
//       child: BackdropFilter(
//         filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
//         child: Container(
//           decoration: BoxDecoration(
//             color: Colors.white.withOpacity(0.18),
//             borderRadius: BorderRadius.circular(20),
//             border: Border.all(color: Colors.white.withOpacity(0.25)),
//           ),
//           padding: const EdgeInsets.all(18),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               _DetailRow(
//                 label: 'Patient Name / Case ID',
//                 value: userData?.name ?? "",
//               ),
//               _DetailRow(
//                 label: 'Care Type',
//                 value: appointment?.typeOfCare ?? "",
//               ),
//               _DetailRow(
//                 label: 'Time',
//                 value: formatDateTime(
//                   appointment?.appointmentTimeFrom ?? DateTime.now(),
//                 ),
//               ),
//               _DetailRow(label: 'Urgency', value: appointment?.priority ?? ""),
//               Container(
//                 width: context.width,
//                 child: _DetailRow(
//                   label: 'Notes',
//                   value: appointment?.problemDescription ?? "Not Given",
//                   isLast: true,
//                 ),
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }

// class _DetailRow extends StatelessWidget {
//   final String label;
//   final String value;
//   final bool isLast;

//   const _DetailRow({
//     required this.label,
//     required this.value,
//     this.isLast = false,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: EdgeInsets.only(bottom: isLast ? 0 : 14),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Text(
//             label,
//             style: TextStyle(
//               color: Colors.white.withOpacity(0.65),
//               fontSize: 12,
//               fontWeight: FontWeight.w500,
//             ),
//           ),
//           const SizedBox(height: 6),
//           Text(
//             value,
//             style: const TextStyle(
//               color: Colors.white,
//               fontSize: 15,
//               fontWeight: FontWeight.w600,
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// /* -------------------- Nurse List -------------------- */

// class _NurseList extends ConsumerStatefulWidget {
//   final Appointment? appointment;
//   final List<AppUser>? nurses;
//   const _NurseList(this.appointment, this.nurses);

//   @override
//   ConsumerState<_NurseList> createState() => _NurseListState();
// }

// class _NurseListState extends ConsumerState<_NurseList> {
//   final FirebaseAuth _auth = FirebaseAuth.instance;

//   @override
//   void initState() {
//     super.initState();
//   }

//   /// Nurses currently working on an accepted appointment
//   Set<String> _getBusyNurseIds(List<Appointment>? appointments) {
//     if (appointments == null) return {};

//     return appointments
//         .where(
//           (a) =>
//               a.nurseId != null &&
//               a.status == AppointmentStatus.acceptedByNurse.value,
//         )
//         .map((a) => a.nurseId!)
//         .toSet();
//   }

//   /// Nurses who are assigned but haven't accepted/rejected yet
//   Set<String> _getPendingNurseIds(List<Appointment>? appointments) {
//     if (appointments == null) return {};

//     final now = DateTime.now();

//     return appointments
//         .where(
//           (a) =>
//               a.assignedNurseId != null &&
//               a.status == AppointmentStatus.assignedByAdmin.value &&
//               a.expiresAt != null &&
//               a.expiresAt!.isAfter(now),
//         )
//         .map((a) => a.assignedNurseId!)
//         .toSet();
//   }

//   @override
//   Widget build(BuildContext context) {
//     final appointmentState = ref.watch(appointmentProvider);
//     final isLoading = appointmentState.isLoading ?? false;
//     final userLoading = ref.watch(userdetailsProvider).isLoading ?? false;
//     final busyNurseIds = _getBusyNurseIds(appointmentState.appointmentList);
//     final pendingNurseIds = _getPendingNurseIds(
//       appointmentState.appointmentList,
//     );

//     /// 🔑 FILTER AT DATA LEVEL — ONLY FREE NURSES
//     final freeNurses =
//         widget.nurses?.where((nurse) {
//           if (nurse.specialization != widget.appointment?.typeOfCare) {
//             return false;
//           }

//           final isBusy = busyNurseIds.contains(nurse.id);
//           final isPending = pendingNurseIds.contains(nurse.id);

//           return nurse.isAvailable == true && !isBusy && !isPending;
//         }).toList();
//     if (isLoading || userLoading) {
//       return Center(child: AppLoader(animation: Media.loader));
//     }

//     /// EMPTY STATE
//     if (freeNurses == null || freeNurses.isEmpty) {
//       return Column(
//         mainAxisAlignment: MainAxisAlignment.center,
//         children: const [
//           SizedBox(height: 120),
//           Center(
//             child: Text(
//               "No free nurses available right now",
//               style: TextStyle(
//                 fontSize: 16,
//                 fontWeight: FontWeight.w300,
//                 color: Colors.white70,
//                 fontFamily: 'Poppins',
//               ),
//               textAlign: TextAlign.center,
//             ),
//           ),
//         ],
//       );
//     }

//     /// FREE NURSES LIST
//     return isLoading || userLoading
//         ? Center(child: AppLoader(animation: Media.loader))
//         : Column(
//           children:
//               freeNurses.map((nurse) {
//                 return Padding(
//                   padding: const EdgeInsets.only(bottom: 20),
//                   child: ClipRRect(
//                     borderRadius: BorderRadius.circular(18),
//                     child: BackdropFilter(
//                       filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//                       child: Container(
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.15),
//                           borderRadius: BorderRadius.circular(18),
//                           border: Border.all(
//                             color: Colors.white.withOpacity(0.25),
//                           ),
//                         ),
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 16,
//                           vertical: 20,
//                         ),
//                         child: Row(
//                           children: [
//                             /// Nurse Info
//                             Expanded(
//                               child: Column(
//                                 crossAxisAlignment: CrossAxisAlignment.start,
//                                 children: [
//                                   Text(
//                                     nurse.name ?? "",
//                                     style: const TextStyle(
//                                       color: Colors.white,
//                                       fontSize: 15,
//                                       fontWeight: FontWeight.w600,
//                                     ),
//                                   ),
//                                   const SizedBox(height: 4),
//                                   const Text(
//                                     'Available',
//                                     style: TextStyle(
//                                       color: Colors.greenAccent,
//                                       fontSize: 13,
//                                       fontWeight: FontWeight.w500,
//                                     ),
//                                   ),
//                                 ],
//                               ),
//                             ),

//                             /// Assign Button
//                             FilledButton(
//                               style: FilledButton.styleFrom(
//                                 backgroundColor: Colors.white.withOpacity(0.9),
//                                 foregroundColor:
//                                     RequestDetailAssignNurseScreen.brandColor,
//                               ),
//                               onPressed:
//                                   isLoading
//                                       ? null
//                                       : () async {
//                                         await ref
//                                             .read(appointmentProvider.notifier)
//                                             .assignNurseByAdmin(
//                                               appointmentId:
//                                                   widget
//                                                       .appointment!
//                                                       .appointmentId!,
//                                               adminId:
//                                                   _auth.currentUser?.uid ?? "",
//                                               nurseId: nurse.id!,
//                                               priority:
//                                                   widget
//                                                       .appointment
//                                                       ?.priority ??
//                                                   "",
//                                             );
//                                         final data =
//                                             await FCMV1Service.sendNotification(
//                                               targetToken:
//                                                   nurse.deviceToken ?? "",
//                                               title:
//                                                   "Appointment Send By Admin",
//                                               body:
//                                                   "The Admin send a request to you Mr/Mrs./Ms ${nurse.name}",
//                                               data: {
//                                                 "bookingId":
//                                                     widget
//                                                         .appointment
//                                                         ?.appointmentId,
//                                                 "type":
//                                                     AppointmentStatus
//                                                         .assignedByAdmin
//                                                         .value,
//                                               },
//                                             );
//                                         if (data != "SUCCESS") {
//                                           CoreUtils.showtoast(
//                                             context,
//                                             "Request send.Please tell nurse to turn off and turn on isavailable switch",
//                                             Colors.orangeAccent,
//                                             seconds: 5,
//                                           );
//                                         }

//                                         ///handle mounted///
//                                         ////  need to do pushnotification here //
//                                         if (!mounted) {
//                                           return;
//                                         }
//                                         if (data == "SUCCESS") {
//                                           CoreUtils.showtoast(
//                                             context,
//                                             "Assigned Successfully",
//                                             Colors.green,
//                                           );
//                                           return;
//                                         } else {
//                                           CoreUtils.showtoast(
//                                             context,
//                                             "Something went wrong please retry.",
//                                             Colors.red,
//                                           );
//                                         }
//                                       },
//                               child: const Text('Assign'),
//                             ),
//                           ],
//                         ),
//                       ),
//                     ),
//                   ),
//                 );
//               }).toList(),
//         );
//   }
// }

import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/fcm_v1_service.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';
import 'package:nurse_care/utils/customer_support.dart';

class RequestDetailAssignNurseScreen extends ConsumerStatefulWidget {
  final AppUser? userData;
  final Appointment? appointment;
  final String appointmentId;

  const RequestDetailAssignNurseScreen({
    super.key,
    this.appointment,
    this.userData,
    required this.appointmentId,
  });

  static const String path = "/assign_request_nurse";
  static const brandColor = Color.fromARGB(209, 6, 127, 140);

  @override
  ConsumerState<RequestDetailAssignNurseScreen> createState() =>
      _RequestDetailAssignNurseScreenState();
}

class _RequestDetailAssignNurseScreenState
    extends ConsumerState<RequestDetailAssignNurseScreen> {
  static const _gradientColors = [Color(0xFF067F8C), Color(0xFF0F172A)];

  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(userdetailsProvider.notifier).getListOfNurses();
      await ref
          .read(appointmentProvider.notifier)
          .getAppointmentsForIsBusyCheck();
    });
  }

  Future<void> _handleCancel(String appointmentId, bool isTamil) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            title: Text(
              isTamil ? "கோரிக்கையை ரத்து செய்யவா?" : "Cancel Request?",
              style: TextStyle(color: Colors.white),
            ),
            content: Text(
              style: TextStyle(color: Colors.white70),
              isTamil
                  ? "இது உங்கள் அப்பாயிண்ட்மெண்ட் கோரிக்கையை நிரந்தரமாக அகற்றும்."
                  : "This will remove your appointment request permanently.",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: Text(
                  isTamil ? "திரும்பி செல்" : "Go Back",
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: Text(
                  isTamil ? "நீக்குவதை உறுதிப்படுத்தவும்" : "Confirm Delete",
                  style: TextStyle(color: Color(0xFFEF4444)),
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
        // ref.invalidate(
        //   patientAppointmentsProvider(_auth.currentUser?.uid ?? ""),
        // );

        if (mounted) {
          CoreUtils.showtoast(
            context,
            isTamil
                ? "அப்பாயிண்ட்மெண்ட் கோரிக்கை வெற்றிகரமாக நீக்கப்பட்டது"
                : "Appointment request deleted successfully.",
            Colors.green,
          );
          context.pop(
            ref.refresh(appointmentProvider.notifier).getAppointmentsForAdmin(),
          );
        }
      } catch (e) {
        debugPrint("Error deleting appointment: $e");
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentProvider);
    final nurses = ref.watch(userdetailsProvider).nurses;
    final isLoading = state.isLoading ?? false;
    final userLoading = ref.watch(userdetailsProvider).isLoading ?? false;
    final allActive = state.isBusyCheckApp ?? [];
    // get fresh appointment from provider state
    final appointment = state.appointmentList?.firstWhere(
      (a) => a.appointmentId == widget.appointmentId,
      orElse: () => widget.appointment!,
    );

    final status = AppointmentStatusX.fromValue(appointment?.status ?? '');

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        actions: [
          IconButton(
            onPressed:
                () => _handleCancel(appointment?.appointmentId ?? "", false),
            icon: Icon(Icons.delete, color: Colors.red),
          ),
        ],
        title: const Text(
          'Request Details',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF067F8C),
        elevation: 0,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: _gradientColors,
          ),
        ),
        child:
            isLoading || userLoading
                ? const Center(child: AppLoader(animation: Media.loader))
                : RefreshIndicator(
                  color: const Color(0xFF067F8C),
                  backgroundColor: Colors.white,
                  onRefresh: () async {
                    await ref
                        .read(appointmentProvider.notifier)
                        .getAppointmentsForAdmin();
                    await ref
                        .read(userdetailsProvider.notifier)
                        .getListOfNurses();
                  },
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        _RequestDetailsCard(
                          appointment: appointment,
                          userData: widget.userData,
                          status: status,
                        ),
                        const SizedBox(height: 24),

                        // section header
                        Row(
                          children: [
                            const Icon(
                              Icons.people_alt_outlined,
                              color: Colors.white70,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            const Text(
                              'Available Nurses',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const Spacer(),
                            // excluded count hint
                            if ((appointment?.excludedNurseIds ?? [])
                                .isNotEmpty)
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: const Color(
                                    0xFFEF4444,
                                  ).withOpacity(0.15),
                                  borderRadius: BorderRadius.circular(999),
                                  border: Border.all(
                                    color: const Color(
                                      0xFFEF4444,
                                    ).withOpacity(0.35),
                                  ),
                                ),
                                child: Text(
                                  '${appointment!.excludedNurseIds!.length} rejected',
                                  style: const TextStyle(
                                    color: Color(0xFFEF4444),
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),

                        _NurseList(
                          appointment: appointment,
                          nurses: nurses,
                          isBusyAppointments: allActive,
                        ),

                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
      ),
    );
  }
}

// ─── Request Details Card ────────────────────────────────────────────────────

class _RequestDetailsCard extends StatelessWidget {
  final Appointment? appointment;
  final AppUser? userData;
  final AppointmentStatus status;

  const _RequestDetailsCard({
    required this.appointment,
    required this.userData,
    required this.status,
  });

  String _formatDateTime(DateTime dt) {
    return DateFormat("dd MMM yyyy · hh:mm a").format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final isUrgent = appointment?.priority == 'Urgent';
    final nurseResponse = appointment?.nurseResponse ?? "";
    final isNurseCancelled =
        appointment?.status == AppointmentStatus.rejectedByNurse.value &&
        nurseResponse.isNotEmpty;
    return ClipRRect(
      borderRadius: BorderRadius.circular(22),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
        child: Container(
          width: double.infinity,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(22),
            border: Border.all(
              color:
                  isUrgent
                      ? const Color(0xFFF97316).withOpacity(0.45)
                      : Colors.white.withOpacity(0.18),
            ),
            boxShadow:
                isUrgent
                    ? [
                      BoxShadow(
                        color: const Color(0xFFF97316).withOpacity(0.10),
                        blurRadius: 14,
                        offset: const Offset(0, 6),
                      ),
                    ]
                    : [],
          ),
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // top row: patient name + status badge
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // patient icon
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.10),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.white.withOpacity(0.12)),
                    ),
                    child: const Icon(
                      Icons.person_rounded,
                      color: Colors.white70,
                      size: 24,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          userData?.name ?? 'Unknown Patient',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          appointment?.typeOfCare ?? 'General',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white60,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  ),
                  InkWell(
                    onTap: () {
                      CustomerSupport.callDailer("+91${userData?.phone ?? ""}");
                    },
                    child: Container(
                      width: 24,
                      height: 24,
                      decoration: BoxDecoration(
                        color: Colors.amber,
                        shape: BoxShape.circle,
                        // borderRadius: BorderRadius.circular(50)
                      ),
                      child: Icon(Icons.call, color: Colors.white, size: 14),
                    ),
                  ),

                  const SizedBox(width: 10),
                  _StatusBadge(status: status),
                ],
              ),

              const SizedBox(height: 16),

              Divider(color: Colors.white.withOpacity(0.10), height: 1),

              const SizedBox(height: 16),

              // details grid
              _InfoRow(
                icon: Icons.access_time_rounded,
                label: 'Scheduled',
                value: _formatDateTime(
                  appointment?.appointmentTimeFrom ?? DateTime.now(),
                ),
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.priority_high_rounded,
                label: 'Priority',
                value: appointment?.priority ?? 'Normal',
                valueColor: isUrgent ? const Color(0xFFF97316) : Colors.white,
              ),
              const SizedBox(height: 12),
              _InfoRow(
                icon: Icons.description_outlined,
                label: 'Notes',
                value: appointment?.problemDescription ?? 'Not Given',
                maxLines: 3,
              ),
              isNurseCancelled ? SizedBox(height: 8) : SizedBox(),
              isNurseCancelled
                  ? _InfoRow(
                    icon: Icons.description_outlined,
                    label: 'Cancel Reason By Nurse',
                    value: appointment?.nurseResponse ?? 'Not Given',
                    maxLines: 3,
                    isNurseCancel: isNurseCancelled,
                  )
                  : SizedBox(),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Info Row ────────────────────────────────────────────────────────────────

class _InfoRow extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color? valueColor;
  final int maxLines;
  final bool isNurseCancel;
  const _InfoRow({
    required this.icon,
    required this.label,
    required this.value,
    this.valueColor,
    this.maxLines = 1,
    this.isNurseCancel = false,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(
          icon,
          color: isNurseCancel ? Colors.red : Colors.white38,
          size: 16,
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: TextStyle(
                  color:
                      isNurseCancel
                          ? Colors.red
                          : Colors.white.withOpacity(0.50),
                  fontSize: isNurseCancel ? 14 : 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                maxLines: maxLines,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: valueColor ?? Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
        // isNurseCancel
        //     ? InkWell(
        //       onTap: () {
        //         CustomerSupport.callDailer("+91${""}");
        //       },
        //       child: Container(
        //         width: 24,
        //         height: 24,
        //         decoration: BoxDecoration(
        //           color: Colors.amber,
        //           shape: BoxShape.circle,
        //           // borderRadius: BorderRadius.circular(50)
        //         ),
        //         child: Icon(Icons.call, color: Colors.white, size: 14),
        //       ),
        //     )
        //     : SizedBox(),
      ],
    );
  }
}

// ─── Status Badge ────────────────────────────────────────────────────────────

class _StatusBadge extends StatelessWidget {
  final AppointmentStatus status;

  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AppointmentStatus.created => ('Pending', const Color(0xFFFBBF24)),
      AppointmentStatus.assignedByAdmin => (
        'Assigned',
        const Color(0xFF38BDF8),
      ),
      AppointmentStatus.acceptedByNurse => ('On Duty', const Color(0xFF22C55E)),
      AppointmentStatus.rejectedByNurse => (
        'Nurse Rejected',
        const Color(0xFFEF4444),
      ),
      AppointmentStatus.completed => ('Completed', const Color(0xFF10B981)),
      _ => ('Unknown', Colors.white38),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Nurse List ──────────────────────────────────────────────────────────────

class _NurseList extends ConsumerStatefulWidget {
  final Appointment? appointment;
  final List<AppUser>? nurses;
  final List<Appointment> isBusyAppointments;
  const _NurseList({
    required this.appointment,
    required this.nurses,
    required this.isBusyAppointments,
  });

  @override
  ConsumerState<_NurseList> createState() => _NurseListState();
}

class _NurseListState extends ConsumerState<_NurseList> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  String? _assigningNurseId;

  Set<String> _getBusyNurseIds(
    List<Appointment>? appointments,
    Appointment? currentAppointment,
  ) {
    if (appointments == null) return {};
    if (currentAppointment == null) return {};

    final newStart = currentAppointment.appointmentTimeFrom;
    final newEnd = currentAppointment.appointmentTimeEnd;

    // if new appointment has no time set, fall back to blocking all busy nurses
    if (newStart == null) {
      return appointments
          .where(
            (a) =>
                a.nurseId != null &&
                a.status == AppointmentStatus.acceptedByNurse.value,
          )
          .map((a) => a.nurseId!)
          .toSet();
    }

    return appointments
        .where((a) {
          // must be accepted
          if (a.nurseId == null) return false;
          if (a.status != AppointmentStatus.acceptedByNurse.value) return false;

          // skip if same appointment
          if (a.appointmentId == currentAppointment.appointmentId) return false;

          final existingStart = a.appointmentTimeFrom;
          final existingEnd = a.appointmentTimeEnd;

          // if existing appointment has no time, treat as busy to be safe
          if (existingStart == null) return true;

          // check overlap
          // overlap happens when:
          // new starts before existing ends AND new ends after existing starts
          final effectiveNewEnd =
              newEnd ?? newStart.add(const Duration(hours: 2));
          final effectiveExistingEnd =
              existingEnd ?? existingStart.add(const Duration(hours: 2));

          final overlaps =
              newStart.isBefore(effectiveExistingEnd) &&
              effectiveNewEnd.isAfter(existingStart);

          return overlaps;
        })
        .map((a) => a.nurseId!)
        .toSet();
  }

  Set<String> _getPendingNurseIds(
    List<Appointment>? appointments,
    Appointment? currentAppointment,
  ) {
    if (appointments == null) return {};
    if (currentAppointment == null) return {};

    final now = DateTime.now();
    final newStart = currentAppointment.appointmentTimeFrom;
    final newEnd = currentAppointment.appointmentTimeEnd;

    return appointments
        .where((a) {
          // must be assigned and not expired
          if (a.assignedNurseId == null) return false;
          if (a.status != AppointmentStatus.assignedByAdmin.value) return false;
          if (a.expiresAt == null || a.expiresAt!.isBefore(now)) return false;

          // skip same appointment
          if (a.appointmentId == currentAppointment.appointmentId) return false;

          // if no time on new appointment, block all pending nurses
          if (newStart == null) return true;

          final existingStart = a.appointmentTimeFrom;
          final existingEnd = a.appointmentTimeEnd;

          if (existingStart == null) return true;

          final effectiveNewEnd =
              newEnd ?? newStart.add(const Duration(hours: 2));
          final effectiveExistingEnd =
              existingEnd ?? existingStart.add(const Duration(hours: 2));

          final overlaps =
              newStart.isBefore(effectiveExistingEnd) &&
              effectiveNewEnd.isAfter(existingStart);

          return overlaps;
        })
        .map((a) => a.assignedNurseId!)
        .toSet();
  }

  /// Nurses currently working on an accepted appointment
  // Set<String> _getBusyNurseIds(List<Appointment>? appointments) {
  //   if (appointments == null) return {};

  //   return appointments
  //       .where(
  //         (a) =>
  //             a.nurseId != null &&
  //             a.status == AppointmentStatus.acceptedByNurse.value,
  //       )
  //       .map((a) => a.nurseId!)
  //       .toSet();
  // }

  // /// Nurses who are assigned but haven't accepted/rejected yet
  // Set<String> _getPendingNurseIds(List<Appointment>? appointments) {
  //   if (appointments == null) return {};

  //   final now = DateTime.now();

  //   return appointments
  //       .where(
  //         (a) =>
  //             a.assignedNurseId != null &&
  //             a.status == AppointmentStatus.assignedByAdmin.value &&
  //             a.expiresAt != null &&
  //             a.expiresAt!.isAfter(now),
  //       )
  //       .map((a) => a.assignedNurseId!)
  //       .toSet();
  // }
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    // Future.microtask(() async {
    //   await ref
    //       .read(appointmentProvider.notifier)
    //       .getAppointmentsForIsBusyCheck();
    // });
  }

  @override
  Widget build(BuildContext context) {
    final appointmentState = ref.watch(appointmentProvider);
    final isLoading = appointmentState.isLoading ?? false;
    final userLoading = ref.watch(userdetailsProvider).isLoading ?? false;
    final busyNurseIds = _getBusyNurseIds(
      widget.isBusyAppointments,
      widget.appointment,
    );
    final pendingNurseIds = _getPendingNurseIds(
      widget.isBusyAppointments,
      widget.appointment,
    );

    // excluded nurses for THIS appointment
    final excludedIds = widget.appointment?.excludedNurseIds ?? [];

    // get excluded nurse details for showing rejected section
    final excludedNurses =
        widget.nurses
            ?.where((nurse) => excludedIds.contains(nurse.id))
            .toList();

    /// FILTER — only free, matching, not excluded nurses
    final freeNurses =
        widget.nurses?.where((nurse) {
          // must match specialization
          if (nurse.specialization != widget.appointment?.typeOfCare) {
            return false;
          }

          final isBusy = busyNurseIds.contains(nurse.id);
          final isPending = pendingNurseIds.contains(nurse.id);
          final isExcluded = excludedIds.contains(nurse.id);

          return nurse.isAvailable == true &&
              !isBusy &&
              !isPending &&
              !isExcluded;
        }).toList();

    if (isLoading || userLoading) {
      return const Center(child: AppLoader(animation: Media.loader));
    }

    final hasFreerNurses = freeNurses != null && freeNurses.isNotEmpty;
    final hasExcluded = excludedNurses != null && excludedNurses.isNotEmpty;

    if (!hasFreerNurses && !hasExcluded) {
      return _buildEmptyState();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // free nurses
        if (hasFreerNurses)
          ...freeNurses.map((nurse) {
            final isAssigning = _assigningNurseId == nurse.id;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _NurseCard(
                nurse: nurse,
                isAssigning: isAssigning,
                onAssign: () => _handleAssign(nurse),
              ),
            );
          }),

        // excluded / rejected nurses section
        if (hasExcluded) ...[
          const SizedBox(height: 16),
          Row(
            children: [
              Icon(
                Icons.block_rounded,
                color: Colors.white.withOpacity(0.35),
                size: 16,
              ),
              const SizedBox(width: 6),
              Text(
                'Rejected This Request',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.40),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ...excludedNurses.map((nurse) {
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _RejectedNurseCard(
                nurse: nurse,
                appointment: widget.appointment,
              ),
            );
          }),
        ],
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const SizedBox(height: 80),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.10),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.person_off_outlined,
              size: 48,
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Nurses Available',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'No free nurses match this care type right now.\nPlease try again later.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.50),
              fontSize: 13,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _handleAssign(AppUser nurse) async {
    setState(() => _assigningNurseId = nurse.id);

    try {
      await ref
          .read(appointmentProvider.notifier)
          .assignNurseByAdmin(
            appointmentId: widget.appointment!.appointmentId!,
            adminId: _auth.currentUser?.uid ?? "",
            nurseId: nurse.id!,
            priority: widget.appointment?.priority ?? "",
          );

      final data = await FCMV1Service.sendNotification(
        targetToken: nurse.deviceToken ?? "",
        title: "Appointment Send By Admin",
        body: "The Admin send a request to you Mr/Mrs./Ms ${nurse.name}",
        data: {
          "bookingId": widget.appointment?.appointmentId,
          "type": AppointmentStatus.assignedByAdmin.value,
        },
      );

      // refresh appointment list so UI updates
      await ref.read(appointmentProvider.notifier).getAppointmentsForAdmin();

      if (!mounted) return;

      if (data == "SUCCESS") {
        CoreUtils.showtoast(
          context,
          "Assigned Successfully to ${nurse.name}",
          Colors.green,
        );
      } else {
        CoreUtils.showtoast(
          context,
          "Request sent. Please tell nurse to turn off and turn on isavailable switch",
          Colors.orangeAccent,
          seconds: 5,
        );
      }
    } catch (e) {
      if (!mounted) return;
      CoreUtils.showtoast(
        context,
        "Something went wrong. Please retry.",
        Colors.red,
      );
    } finally {
      if (mounted) {
        setState(() => _assigningNurseId = null);
      }
    }
  }
}

// ─── Nurse Card (Available) ──────────────────────────────────────────────────

class _NurseCard extends StatelessWidget {
  final AppUser nurse;
  final bool isAssigning;
  final VoidCallback onAssign;

  const _NurseCard({
    required this.nurse,
    required this.isAssigning,
    required this.onAssign,
  });

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.10),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.18)),
          ),
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // nurse avatar
              Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: const Color(0xFF22C55E).withOpacity(0.15),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: const Color(0xFF22C55E).withOpacity(0.35),
                  ),
                ),
                child: const Icon(
                  Icons.person_rounded,
                  color: Color(0xFF22C55E),
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),

              // nurse info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nurse.name ?? 'Unknown',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),

                    // specialization + experience row
                    Row(
                      children: [
                        Icon(
                          Icons.medical_services_outlined,
                          color: Colors.white.withOpacity(0.45),
                          size: 13,
                        ),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            nurse.specialization ?? 'General',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.60),
                              fontSize: 12,
                            ),
                          ),
                        ),
                        if (nurse.experienceYears != null &&
                            nurse.experienceYears.toString().isNotEmpty) ...[
                          Text(
                            '  ·  ',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.30),
                              fontSize: 12,
                            ),
                          ),
                          Icon(
                            Icons.work_outline_rounded,
                            color: Colors.white.withOpacity(0.45),
                            size: 13,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            '${nurse.experienceYears} exp',
                            style: TextStyle(
                              color: Colors.white.withOpacity(0.60),
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 4),

                    // available badge
                    Row(
                      children: [
                        Container(
                          width: 7,
                          height: 7,
                          decoration: const BoxDecoration(
                            color: Color(0xFF22C55E),
                            shape: BoxShape.circle,
                          ),
                        ),
                        const SizedBox(width: 5),
                        const Text(
                          'Available',
                          style: TextStyle(
                            color: Color(0xFF22C55E),
                            fontSize: 12,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 12),
                        InkWell(
                          onTap: () {
                            CustomerSupport.callDailer(
                              "+91${nurse.phone ?? ""}",
                            );
                          },
                          child: Container(
                            width: 24,
                            height: 24,
                            decoration: BoxDecoration(
                              color: Colors.amber,
                              shape: BoxShape.circle,
                              // borderRadius: BorderRadius.circular(50)
                            ),
                            child: Icon(
                              Icons.call,
                              color: Colors.white,
                              size: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(width: 10),

              // assign button
              SizedBox(
                height: 40,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white.withOpacity(0.90),
                    foregroundColor: const Color(0xFF067F8C),
                    padding: const EdgeInsets.symmetric(horizontal: 18),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  onPressed: isAssigning ? null : onAssign,
                  child:
                      isAssigning
                          ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Color(0xFF067F8C),
                            ),
                          )
                          : const Text(
                            'Assign',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              fontSize: 13,
                            ),
                          ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ─── Rejected Nurse Card ─────────────────────────────────────────────────────

class _RejectedNurseCard extends ConsumerStatefulWidget {
  final AppUser nurse;
  final Appointment? appointment;

  const _RejectedNurseCard({required this.nurse, required this.appointment});

  @override
  ConsumerState<_RejectedNurseCard> createState() => _RejectedNurseCardState();
}

class _RejectedNurseCardState extends ConsumerState<_RejectedNurseCard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  bool _isReassigning = false;

  Future<void> _handleReassign() async {
    // show confirmation dialog first
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text(
              'Reassign Nurse?',
              style: TextStyle(color: Colors.white),
            ),
            content: Text(
              '${widget.nurse.name} previously rejected this request.\n\nAre you sure you want to reassign them?',
              style: const TextStyle(color: Colors.white70, height: 1.5),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Yes, Reassign',
                  style: TextStyle(color: Color(0xFF38BDF8)),
                ),
              ),
            ],
          ),
    );

    if (confirm != true) return;

    setState(() => _isReassigning = true);

    try {
      await ref
          .read(appointmentProvider.notifier)
          .overrideAndReassignNurse(
            appointmentId: widget.appointment!.appointmentId!,
            adminId: _auth.currentUser?.uid ?? '',
            nurseId: widget.nurse.id!,
            priority: widget.appointment?.priority ?? '',
          );

      // send FCM to nurse
      final fcmResult = await FCMV1Service.sendNotification(
        targetToken: widget.nurse.deviceToken ?? '',
        title: 'Appointment Reassigned',
        body: 'Admin has reassigned you to this appointment. Please review.',
        data: {
          'bookingId': widget.appointment?.appointmentId,
          'type': AppointmentStatus.assignedByAdmin.value,
        },
      );

      // refresh list
      await ref.read(appointmentProvider.notifier).getAppointmentsForAdmin();

      if (!mounted) return;

      if (fcmResult == 'SUCCESS') {
        CoreUtils.showtoast(
          context,
          '${widget.nurse.name} reassigned successfully.',
          Colors.green,
        );
      } else {
        CoreUtils.showtoast(
          context,
          'Reassigned. Please inform nurse manually.',
          Colors.orangeAccent,
          seconds: 5,
        );
      }
    } catch (e) {
      if (!mounted) return;
      CoreUtils.showtoast(
        context,
        'Something went wrong. Please retry.',
        Colors.red,
      );
    } finally {
      if (mounted) setState(() => _isReassigning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: const Color(0xFFEF4444).withOpacity(0.06),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: const Color(0xFFEF4444).withOpacity(0.18),
            ),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              // nurse icon
              Container(
                width: 38,
                height: 38,
                decoration: BoxDecoration(
                  color: const Color(0xFFEF4444).withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.person_off_rounded,
                  color: Color(0xFFEF4444),
                  size: 20,
                ),
              ),
              const SizedBox(width: 12),

              // nurse info
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.nurse.name ?? 'Unknown',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: Colors.white.withOpacity(0.60),
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (widget.nurse.specialization != null)
                      Text(
                        widget.nurse.specialization!,
                        style: TextStyle(
                          color: Colors.white.withOpacity(0.35),
                          fontSize: 12,
                        ),
                      ),
                  ],
                ),
              ),
              InkWell(
                onTap: () {
                  CustomerSupport.callDailer("+91${widget.nurse.phone ?? ""}");
                },
                child: Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    color: Colors.amber,
                    shape: BoxShape.circle,
                    // borderRadius: BorderRadius.circular(50)
                  ),
                  child: Icon(Icons.call, color: Colors.white, size: 14),
                ),
              ),
              const SizedBox(width: 8),

              // rejected label + reassign button column
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  // rejected badge
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: const Color(0xFFEF4444).withOpacity(0.30),
                      ),
                    ),
                    child: const Text(
                      'Rejected',
                      style: TextStyle(
                        color: Color(0xFFEF4444),
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),

                  const SizedBox(height: 6),

                  // reassign button
                  SizedBox(
                    height: 32,
                    child: TextButton(
                      style: TextButton.styleFrom(
                        foregroundColor: const Color(0xFF38BDF8),
                        backgroundColor: const Color(
                          0xFF38BDF8,
                        ).withOpacity(0.10),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 0,
                        ),
                        minimumSize: Size.zero,
                        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide(
                            color: const Color(0xFF38BDF8).withOpacity(0.25),
                          ),
                        ),
                      ),
                      onPressed: _isReassigning ? null : _handleReassign,
                      child:
                          _isReassigning
                              ? const SizedBox(
                                width: 14,
                                height: 14,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Color(0xFF38BDF8),
                                ),
                              )
                              : const Text(
                                'Reassign',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.w700,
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
