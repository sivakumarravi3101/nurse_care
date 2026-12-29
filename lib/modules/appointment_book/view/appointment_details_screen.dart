import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/constant/priority.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';

class AppointmentDetailsScreen extends ConsumerStatefulWidget {
  final String appointmentId;

  const AppointmentDetailsScreen({super.key, required this.appointmentId});
  static const path = "/appointment_details";

  @override
  ConsumerState<AppointmentDetailsScreen> createState() =>
      _AppointmentDetailsScreenState();
}

class _AppointmentDetailsScreenState
    extends ConsumerState<AppointmentDetailsScreen> {
  AppUser? userdata;
  String? patientId;
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() async {
      final data = await ref
          .read(appointmentProvider.notifier)
          .getAppointmentById(widget.appointmentId);
      patientId = data.patientId;
      await ref.read(userdetailsProvider.notifier).getPatientById(data.nurseId);
      getPatientDetails();
    });
  }

  Future<void> getPatientDetails() async {
    try {
      final data = await ref
          .read(userdetailsProvider.notifier)
          .getPatientById(patientId);
      userdata = data;
    } catch (e) {
      debugPrint(
        "error occur on appointment details screen user get details$e",
      );
    }
  }

  String formatDateTime(DateTime dt) {
    return DateFormat("dd MMM  hh:mm a").format(dt);
  }

  String calculateDifferenceInMinutes(DateTime startDate, DateTime endDate) {
    Duration difference = endDate.difference(startDate);
    if (difference.inMinutes < 60) {
      return "${difference.inMinutes}minutes";
    }
    if (difference.inHours > 0) {
      return "${difference.inHours}hour";
    }
    if (difference.inDays != 0) {
      return "${difference.inDays}Days";
    }
    return "$difference";
  }

  @override
  Widget build(BuildContext context) {
    final nurseState = ref.watch(userdetailsProvider);
    final appointmentState = ref.watch(appointmentProvider);
    final nurseData = nurseState.updateUser;
    final appointmentDetails = appointmentState.appointment;

    final appointmentDate = formatDateTime(
      appointmentDetails?.appointmentTimeFrom ?? DateTime.now(),
    );
    final appointmentDuration = calculateDifferenceInMinutes(
      appointmentDetails?.appointmentTimeFrom ?? DateTime.now(),
      appointmentDetails?.appointmentTimeEnd ?? DateTime.now(),
    );
    final status = AppointmentStatusX.fromValue(
      appointmentDetails?.status ?? "",
    );
    // In a real app, you'd fetch the specific appointment by ID from your provider
    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FA),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => context.pop(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20),
        child: Column(
          children: [
            Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: Color(0xFFE8F5E9),
                child:
                    status.value == AppointmentStatus.acceptedByNurse.value
                        ? Icon(
                          Icons.check_circle,
                          color: Colors.green,
                          size: 50,
                        )
                        : Icon(Icons.cancel, color: Colors.red, size: 50),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              status.value == AppointmentStatus.acceptedByNurse.value
                  ? "Booking Approved"
                  : "Booking Declined",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            Text(
              status.value == AppointmentStatus.acceptedByNurse.value
                  ? "Your Appointment has been Confirmed successfully"
                  : "Unfortunately, the nurse cannot make it",
              style: TextStyle(color: Colors.grey),
            ),
            const SizedBox(height: 24),

            _buildSectionCard("Visit Summary", [
              _buildInfoRow(
                Icons.person_outline,
                "Dr. ${nurseData?.name ?? ""}",
                "${nurseData?.qualification ?? "Nurse-"} ",
              ),
              _buildInfoRow(
                Icons.access_time,
                appointmentDate, ////need to check the appointment data in notification is mandatory now /////
                appointmentDuration,
              ),
              _buildInfoRow(
                Icons.pending,
                "Status",
                "${appointmentDetails?.status.toUpperCase()}",
                IsColor: true,
                status: status.value,

                //"${userdata?.city ?? ""}",
              ),
            ]),
            // REPLACE your current "Services Provided" section with this:
            _buildSectionCard("Service Details", [
              Row(
                children: [
                  Icon(
                    appointmentDetails?.priority == Priority.Urgent.name
                        ? Icons.bolt
                        : Icons.schedule,
                    color:
                        appointmentDetails?.priority == Priority.Urgent.name
                            ? Colors.red
                            // : appointmentDetails?.priority == Priority.Fast.name
                            // ? Colors.orangeAccent
                            : Colors.blue,
                    size: 20,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    "Priority: ${appointmentDetails?.priority ?? Priority.Standard.name}",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color:
                          appointmentDetails?.priority == Priority.Urgent.name
                              ? Colors.red
                              // : appointmentDetails?.priority ==
                              //     Priority.Fast.name
                              // ? Colors.orangeAccent
                              : Colors.blue,
                    ),
                  ),
                ],
              ),
              const Divider(height: 24),
              const Text(
                "Patient's Description:",
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                appointmentDetails?.problemDescription ??
                    "No additional details provided.",
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.4,
                  color: Colors.black87,
                ),
              ),
            ]),

            _buildSectionCard("Next Steps", [
              if (status.value == AppointmentStatus.acceptedByNurse.value) ...[
                _buildNextStepRow(
                  "Have your ID and latest medical reports ready for the nurse.",
                ),
                _buildNextStepRow(
                  "Ensure a clean, well-lit space is available for the visit.",
                ),
                _buildNextStepRow(
                  "Keep your phone nearby; the nurse will call upon arrival.",
                ),
              ] else ...[
                _buildNextStepRow(
                  "Browse other top-rated nurses available in your area.",
                ),
                _buildNextStepRow(
                  "Ensure your location and time settings are correct.",
                ),
                _buildNextStepRow(
                  "Contact support if you need help finding a nurse urgently.",
                ),
              ],
            ]),

            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (status.value == AppointmentStatus.acceptedByNurse.value) {
                  // Trigger a phone call for V1
                } else {
                  context.go(AdminHomeScreen.path); // Find another nurse
                }
              },
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
                backgroundColor:
                    status.value == AppointmentStatus.acceptedByNurse.value
                        ? ColorsTheme.elevatedButtonColor
                        : Colors.grey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(30),
                ),
              ),
              child: Center(
                child: Text(
                  status.value == AppointmentStatus.acceptedByNurse.value
                      ? "Proceed To checkout"
                      : "Back to Home",
                  style: TextStyle(color: Colors.white, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionCard(String title, List<Widget> children) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 12),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String title,
    String sub, {
    bool IsColor = false,
    String status = "",
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Icon(icon, color: Colors.grey, size: 20),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: Colors.grey,
                ),
              ),
              Text(
                sub,
                style: TextStyle(
                  color:
                      IsColor
                          ? status == AppointmentStatus.acceptedByNurse.value
                              ? Colors.green
                              : Colors.red
                          : null,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildServiceRow(String title, bool completed) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(title),
          if (completed)
            const Icon(Icons.check_circle, color: Colors.green, size: 18),
        ],
      ),
    );
  }

  Widget _buildNextStepRow(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.radio_button_off, color: Colors.orange, size: 18),
          const SizedBox(width: 8),
          Expanded(child: Text(text, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }
}
