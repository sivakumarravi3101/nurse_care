import 'dart:convert';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/gender_extension.dart';
import 'package:nurse_care/core/helper/fcm_v1_service.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/profile/screen/pdf_viewer.dart';
import 'package:nurse_care/utils/core_utils.dart';
import 'package:nurse_care/utils/customer_support.dart';
import '../../auth/models/user.dart';

class PatientDocView extends ConsumerStatefulWidget {
  final AppUser? pateintDetails;
  final String appntId;
  const PatientDocView({super.key, this.pateintDetails, required this.appntId});
  static const String path = "/patient_medical_doc";

  @override
  ConsumerState<PatientDocView> createState() => _PatientDocViewState();
}

class _PatientDocViewState extends ConsumerState<PatientDocView> {
  bool isDocAccess = false;
  FirebaseAuth _auth = FirebaseAuth.instance;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() async {
      final result = await ref
          .read(appointmentProvider.notifier)
          .pateintMedDocuAccess(widget.appntId);
      isDocAccess = result;
      await ref.read(userdetailsProvider.notifier).getUserAdminInfo();
      await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentProvider);
    final isAccessDoc = state.isDocAccess;
    final isLoading = state.isLoading ?? false;
    final user = ref.watch(userdetailsProvider);
    final admin = user.admin;
    final userDetail = user.updateUser;
    if (isLoading) {
      return const Scaffold(
        body: Center(child: AppLoader(animation: Media.loader)),
      );
    }
    return Scaffold(
      appBar: AppBar(
        title: Text(
          "Patient Details",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: ColorsTheme.themeColour,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            _headerCard(widget.pateintDetails ?? AppUser()),
            const SizedBox(height: 20),
            isAccessDoc
                ? _allergyCard(widget.pateintDetails ?? AppUser())
                : SizedBox(),
            const SizedBox(height: 20),
            isAccessDoc
                ? _medicationCard(widget.pateintDetails ?? AppUser())
                : _buildEmptyState(context),
            const SizedBox(height: 20),
            isAccessDoc
                ? _documentCard(context, widget.pateintDetails ?? AppUser())
                : SizedBox(),
            SizedBox(height: 28),
            ElevatedButton(
              onPressed: () async {
                final resultString = await CoreUtils.showStringInputDialog(
                  context: context,
                  title: "Cancel Appointment",
                  hintText: "Why are you cancel this appointment?",
                  onSave: (value) async {
                    await ref
                        .read(appointmentProvider.notifier)
                        .cancelRequestByNurse(
                          response: value,
                          appntId: widget.appntId,
                          nurseId: _auth.currentUser!.uid,
                        );
                  },
                );
                final result = resultString ?? "";
                if (result.isEmpty || result == null) {
                  CoreUtils.showtoast(
                    context,
                    "Appointment Cancel is Failed Contact Admin",
                    Colors.red,
                  );
                } else {
                  context.pop();
                  CoreUtils.showtoast(
                    context,
                    "Appointment Cancelled",
                    Colors.green,
                  );
                  await FCMV1Service.sendNotification(
                    targetToken: admin?.deviceToken ?? "",
                    title: "Appointment Cancelled",
                    body:
                        "Nurse ${userDetail?.name ?? ""} suddenly canceled the request",
                    data: {
                      "bookingId": widget.appntId,
                      "type": AppointmentStatus.rejectedByNurse.value,
                    },
                  );
                }
              },
              child: Text(
                "Cancel Appointment",
                style: TextStyles.elevatedButtonTextStyle,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------

  Widget _buildEmptyState(BuildContext context) {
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
                Icons.dangerous_rounded,
                size: 80,
                color: Colors.redAccent,
              ),
            ),
            const SizedBox(height: 24),

            Text(
              "No Access 🚫!",
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              "You don't have Access Details. Client doesn't share their Documents and medical details .",
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 15, color: Colors.grey, height: 1.5),
            ),
            const SizedBox(height: 32),
            // Action button to go back or book
            OutlinedButton.icon(
              onPressed: () {
                context.pop();
              },
              icon: const Icon(Icons.arrow_back),
              label: Text("Go Back"),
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

  Widget _headerCard(AppUser patient) {
    final profileImageBase64 = patient.profileImageUrl;
    final avatarRadius = 40.0;
    return Card(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            CircleAvatar(
              radius: avatarRadius,
              backgroundColor: Colors.white,
              child: ClipOval(
                child:
                    profileImageBase64 != null
                        ? Image.memory(
                          base64Decode(profileImageBase64),
                          fit: BoxFit.cover,
                          width: avatarRadius * 2,
                          height: avatarRadius * 2,
                        )
                        : Icon(Icons.person, size: 20),
              ),
            ),
            const SizedBox(width: 16),

            // DETAILS
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    " ${patient.name ?? ""}  🩸${patient.bloodGroup}",
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text("Age: ${patient.age ?? '-'}"),
                  Text(
                    "Gender: ${GenderValue.fromValue(patient.gender ?? 0).name ?? '-'}",
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Icon(Icons.phone, color: Colors.blue, size: 18),
                      const SizedBox(width: 6),
                      GestureDetector(
                        onTap: () {
                          CustomerSupport.callDailer(
                            "+91${patient.phone ?? ""}",
                          );
                        },
                        child: Text(patient.phone ?? "-"),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  Widget _allergyCard(AppUser patient) {
    return _sectionCard(
      title: "Allergies",
      icon: Icons.warning_amber_rounded,
      color: Colors.redAccent,
      children:
          patient.allergies == null || patient.allergies!.isEmpty
              ? [_emptyText("No allergies listed")]
              : patient.allergies!.map((a) => _bulletItem(a)).toList(),
    );
  }

  // ----------------------------------------------------------
  Widget _medicationCard(AppUser patient) {
    return _sectionCard(
      title: "Current Medications",
      icon: Icons.medication,
      color: Colors.green,
      children:
          patient.currentMedications == null ||
                  patient.currentMedications!.isEmpty
              ? [_emptyText("No current medications")]
              : patient.currentMedications!.map((m) => _bulletItem(m)).toList(),
    );
  }

  // ----------------------------------------------------------
  Widget _documentCard(BuildContext context, AppUser patient) {
    final docs = patient.medicalHistory ?? [];

    return _sectionCard(
      title: "Medical Documents",
      icon: Icons.picture_as_pdf,
      color: Colors.blue,
      children:
          docs.isEmpty
              ? [
                const Text(
                  "No medical documents uploaded",
                  style: TextStyle(color: Colors.grey),
                ),
              ]
              : docs.map((doc) {
                return ListTile(
                  leading: const Icon(
                    Icons.insert_drive_file,
                    color: Colors.blue,
                  ),
                  title: Text(doc.displayName ?? "Document"),
                  subtitle: Text("Tap to open"),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder:
                            (_) => PdfPreviewPage(
                              pdfUrl: doc.url ?? "",
                              title: doc.displayName ?? "Document",
                            ),
                      ),
                    );
                  },
                );
              }).toList(),
    );
  }

  // ----------------------------------------------------------
  Widget _sectionCard({
    required String title,
    required IconData icon,
    required Color color,
    required List<Widget> children,
  }) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: color, size: 22),
                const SizedBox(width: 8),
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.blueGrey.shade800,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ...children,
          ],
        ),
      ),
    );
  }

  // ----------------------------------------------------------
  Widget _bulletItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(
              color: Colors.blue,
              borderRadius: BorderRadius.circular(20),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(child: Text(text, style: TextStyle(fontSize: 15))),
        ],
      ),
    );
  }

  Widget _emptyText(String text) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          color: Colors.grey[600],
          fontStyle: FontStyle.italic,
        ),
      ),
    );
  }
}
