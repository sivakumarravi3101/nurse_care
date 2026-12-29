import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/modules/appointment_book/widgets/patient_appointment_details_screen.dart';
import 'package:nurse_care/modules/constant/priority.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';

class PatientAppointmentListPage extends ConsumerStatefulWidget {
  const PatientAppointmentListPage({super.key});
  static const String path = '/p-appointmentList';
  @override
  ConsumerState<PatientAppointmentListPage> createState() =>
      _PatientAppointmentListPageState();

  static Widget _filterChip({required String title, bool selected = false}) {
    return Container(
      margin: const EdgeInsets.only(right: 12),
      padding: const EdgeInsets.symmetric(horizontal: 18),
      decoration: BoxDecoration(
        color: selected ? const Color(0xFF067F8C) : Colors.white,
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: selected ? const Color(0xFF067F8C) : const Color(0xFFE3EEF2),
        ),
      ),
      alignment: Alignment.center,
      child: Text(
        title,
        style: TextStyle(
          color: selected ? Colors.white : const Color(0xFF6B7C93),
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  static Widget _infoRow({required IconData icon, required String title}) {
    return Row(
      children: [
        Icon(icon, size: 18, color: Color(0xFF067F8C)),
        const SizedBox(width: 10),
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: Color(0xFF52667A),
              fontSize: 14,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }
}

class _PatientAppointmentListPageState
    extends ConsumerState<PatientAppointmentListPage> {
  FirebaseAuth _auth = FirebaseAuth.instance;
  TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    Future.microtask(() async {
      ref
          .read(appointmentProvider.notifier)
          .getAppointmentsForPatient(_auth.currentUser!.uid);
    });
    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const primary = Color(0xFF067F8C);
    final state = ref.watch(appointmentProvider);
    final appointments = state.appointmentList;
    final patientDetail = state.patients;
    final searchableAppointments =
        appointments?.where((appt) {
          if (_searchQuery.isNotEmpty) {
            final patient = patientDetail?[appt.patientId];
            final name = patient?.name?.toLowerCase() ?? '';
            final care = appt.typeOfCare?.toLowerCase() ?? '';
            final day = appt.appointmentTimeFrom?.day.toString() ?? '';
            // final month = appt.appointmentTimeFrom?.year.toString() ?? '';
            if (!name.contains(_searchQuery) &&
                !care.contains(_searchQuery) &&
                !day.contains(_searchQuery)) {
              return false;
            }
          }
          return true;
        }).toList();
    return Scaffold(
      backgroundColor: const Color(0xFFF4F8FA),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 10),
              child: Row(
                children: [
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Appointments",
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF102A43),
                          ),
                        ),
                        SizedBox(height: 6),
                        Text(
                          "Manage your scheduled care visits",
                          style: TextStyle(
                            color: Color(0xFF6B7C93),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Container(
                  //   width: 52,
                  //   height: 52,
                  //   decoration: BoxDecoration(
                  //     color: Colors.white,
                  //     borderRadius: BorderRadius.circular(18),
                  //     boxShadow: [
                  //       BoxShadow(
                  //         color: Colors.black.withOpacity(0.04),
                  //         blurRadius: 14,
                  //         offset: const Offset(0, 8),
                  //       ),
                  //     ],
                  //   ),
                  //   child: const Icon(
                  //     Icons.notifications_none_rounded,
                  //     color: primary,
                  //   ),
                  // ),
                ],
              ),
            ),

            /// SEARCH BAR
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Container(
                height: 58,
                padding: const EdgeInsets.symmetric(horizontal: 18),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE3EEF2)),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.03),
                      blurRadius: 10,
                      offset: const Offset(0, 6),
                    ),
                  ],
                ),
                child: Row(
                  children: [
                    Icon(Icons.search_rounded, color: Color(0xFF6B7C93)),
                    SizedBox(width: 12),
                    Expanded(
                      child: TextFormField(
                        controller: _searchController,
                        onChanged: (value) {
                          _searchQuery = value;
                        },
                        decoration: InputDecoration(
                          border: InputBorder.none,
                          hintText: "Search appointments...",
                          hintStyle: TextStyle(color: Color(0xFF9FB3C8)),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 18),

            /// FILTER CHIPS
            // SizedBox(
            //   height: 42,
            //   child: ListView(
            //     scrollDirection: Axis.horizontal,
            // padding: const EdgeInsets.symmetric(horizontal: 20),
            // children: [
            // PatientAppointmentListPage._filterChip(
            //   title: "All",
            //   selected: true,
            //),
            // PatientAppointmentListPage._filterChip(title: "Urgent"),
            // PatientAppointmentListPage._filterChip(title: "Today"),
            // PatientAppointmentListPage._filterChip(title: "Completed"),
            // ],
            //),
            //),

            // const SizedBox(height: 18),

            /// LIST
            Expanded(
              child: ListView.builder(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                itemCount: searchableAppointments?.length,
                itemBuilder: (context, index) {
                  final item = searchableAppointments?[index];
                  final patient = patientDetail;
                  final isUrgent = item?.priority == Priority.Urgent.value;
                  final nurse = ref.read(
                    nurseDetailsProvider(item?.nurseId ?? ""),
                  );
                  return GestureDetector(
                    onTap: () {
                      context.push(
                        PatientAppointmentDetailsPage.path,
                        extra: {"appointmentDetails": item},
                      );
                    },
                    child: Container(
                      margin: const EdgeInsets.only(bottom: 18),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(28),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.04),
                            blurRadius: 18,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Row(
                        children: [
                          /// PRIORITY STRIP
                          Container(
                            width: 8,
                            height: 170,
                            decoration: BoxDecoration(
                              color:
                                  isUrgent ? const Color(0xFFFF6B6B) : primary,
                              borderRadius: const BorderRadius.horizontal(
                                left: Radius.circular(28),
                              ),
                            ),
                          ),

                          Expanded(
                            child: Padding(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  /// TOP ROW
                                  Row(
                                    children: [
                                      // Container(
                                      //   width: 58,
                                      //   height: 58,
                                      //   decoration: BoxDecoration(
                                      //     color: primary.withOpacity(0.1),
                                      //     shape: BoxShape.circle,
                                      //   ),
                                      //   child: const Icon(
                                      //     Icons.person_rounded,
                                      //     color: primary,
                                      //     size: 30,
                                      //   ),
                                      // ),
                                      const Spacer(),

                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 14,
                                          vertical: 8,
                                        ),
                                        decoration: BoxDecoration(
                                          color:
                                              isUrgent
                                                  ? const Color(0xFFFFF1F1)
                                                  : const Color(0xFFEAF7F8),
                                          borderRadius: BorderRadius.circular(
                                            30,
                                          ),
                                        ),
                                        child: Text(
                                          item?.priority ?? "",
                                          style: TextStyle(
                                            color:
                                                isUrgent
                                                    ? const Color(0xFFE05A5A)
                                                    : primary,
                                            fontWeight: FontWeight.w600,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 18),

                                  /// PATIENT NAME
                                  Text(
                                    patient?[item?.patientId]?.name ?? "",
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Color(0xFF102A43),
                                    ),
                                  ),

                                  const SizedBox(height: 8),

                                  /// TIME
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.access_time_rounded,
                                        size: 16,
                                        color: Color(0xFF6B7C93),
                                      ),
                                      const SizedBox(width: 8),
                                      Text(
                                        "${CoreUtils.formatDate(item?.appointmentTimeFrom ?? DateTime.now())} • ${CoreUtils.formatTime(item?.appointmentTimeFrom ?? DateTime.now())}",
                                        style: const TextStyle(
                                          color: Color(0xFF6B7C93),
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),

                                  const SizedBox(height: 16),

                                  /// NURSE
                                  PatientAppointmentListPage._infoRow(
                                    icon: Icons.medical_services_rounded,
                                    title:
                                        "Nurse : ${nurse.value?.name ?? "--"}",
                                  ),

                                  const SizedBox(height: 10),

                                  /// CARE TYPE
                                  PatientAppointmentListPage._infoRow(
                                    icon: Icons.favorite_rounded,
                                    title: item?.typeOfCare ?? "",
                                  ),

                                  const SizedBox(height: 16),

                                  /// BUTTON
                                  Row(
                                    children: [
                                      const Spacer(),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 10,
                                        ),
                                        decoration: BoxDecoration(
                                          color: primary,
                                          borderRadius: BorderRadius.circular(
                                            16,
                                          ),
                                        ),
                                        child: const Row(
                                          children: [
                                            Text(
                                              "View Details",
                                              style: TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            SizedBox(width: 8),
                                            Icon(
                                              Icons.arrow_forward_ios_rounded,
                                              color: Colors.white,
                                              size: 14,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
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
}
