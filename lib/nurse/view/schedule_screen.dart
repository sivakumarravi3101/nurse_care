import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/navigate_map/view/pharmacy_map_screen.dart';
import 'package:nurse_care/navigate_map/view/route_map_screen.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/nurse/view/home_view.dart';
import 'package:nurse_care/nurse/view/patient_doc_view.dart';
import 'package:nurse_care/utils/core_utils.dart';
import 'package:table_calendar/table_calendar.dart';

class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});
  static const String path = "/schedule_screen";

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  DateTime? isDate;
  bool? isDateSelected;
  DateTime _focusedDay = DateTime.now();
  DateTime get focusedDay => _focusedDay;
  DateTime? _selectedDay;
  DateTime? get selectedDay => _selectedDay;

  void selectDay(DateTime selected, DateTime focused) {
    _selectedDay = selected;
    _focusedDay = focused;
    setState(() {});
  }

  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref
          .read(appointmentProvider.notifier)
          .loadNurseDashboard(_auth.currentUser?.uid ?? "");
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final today = DateTime.now();
      selectDay(today, today);
      isDate = null;
      isDateSelected = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final effectiveSelectedDay = selectedDay ?? DateTime.now();
    final state = ref.watch(appointmentProvider);
    final appointments = state.nurseAccepted ?? [];
    final patientDetails = state.patients;
    final Map<DateTime, List<Appointment>> events = {};
    final isLoading = state.isLoading ?? false;
    for (var appt in appointments) {
      if (appt.status == AppointmentStatus.acceptedByNurse.value) {
        final date = DateTime(
          appt.appointmentTimeFrom!.year,
          appt.appointmentTimeFrom!.month,
          appt.appointmentTimeFrom!.day,
        );

        events.putIfAbsent(date, () => []);
        events[date]!.add(appt);
      }
    }

    final selectedAppointments =
        appointments.where((a) {
          return a.status == AppointmentStatus.acceptedByNurse.value &&
              isSameDay(a.appointmentTimeFrom, effectiveSelectedDay);
        }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('My Schedule')),
      // floatingActionButton: ElevatedButton(
      //   style: ElevatedButton.styleFrom(
      //     backgroundColor: Colors.blueAccent,
      //     minimumSize: Size(60, 60),
      //     shape: CircleBorder(),
      //   ),
      //   onPressed: () async {
      //     final data = await LocationService.getCurrentPosition();

      //     context.push(
      //       PharmacyMapScreen.path,
      //       extra: {
      //         "pharmacy": LatLng(data?.latitude ?? 0.0, data?.longitude ?? 0.0),
      //         "radius": double.tryParse("20000" ?? ""),
      //       },
      //     );
      //   },
      //   child: Icon(Icons.local_pharmacy_rounded, color: Colors.white),
      // ),
      body:
          isLoading
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Center(child: AppLoader(animation: Media.loader))],
              )
              : SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${_getMonthName(focusedDay.month)} ${focusedDay.year}',
                        style: Theme.of(
                          context,
                        ).textTheme.headlineMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey[800],
                        ),
                      ),
                      const SizedBox(height: 16),
                      // Simple Calendar Grid (Mock)
                      TableCalendar(
                        rowHeight: 36,
                        daysOfWeekHeight: 20,
                        headerStyle: HeaderStyle(titleCentered: true),
                        firstDay: DateTime.utc(2000, 1, 1),
                        lastDay: DateTime.utc(2100, 12, 31),
                        focusedDay: focusedDay,
                        selectedDayPredicate:
                            (day) => isSameDay(effectiveSelectedDay, day),
                        onDaySelected: (selected, focused) {
                          selectDay(selected, focused);

                          if (selected.day != null) {
                            isDate = selected;
                            isDateSelected = true;
                          }
                        },

                        availableCalendarFormats: const {
                          CalendarFormat.month: 'Month',
                        },

                        calendarStyle: const CalendarStyle(markersMaxCount: 3),

                        calendarBuilders: CalendarBuilders(
                          markerBuilder: (context, day, _) {
                            final eventOnDay =
                                events[DateTime(
                                  day.year,
                                  day.month,
                                  day.day,
                                )] ??
                                [];

                            if (eventOnDay.isEmpty) return null;

                            final List<Widget> markers =
                                eventOnDay.take(3).map((e) {
                                  return Container(
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 1,
                                    ),
                                    width: 6,
                                    height: 6,
                                    decoration: const BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.blue,
                                    ),
                                  );
                                }).toList();

                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: markers,
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 32),
                      Text(
                        selectedDay != null
                            ? 'Appointments on ${selectedDay!.day}/${selectedDay!.month}'
                            : 'Today\'s Appointments',
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey[700],
                        ),
                      ),
                      const Divider(),

                      // Today's accepted appointments
                      ...selectedAppointments.map((appointment) {
                        final patientData =
                            patientDetails?[appointment.patientId];

                        return InkWell(
                          onTap: () async {
                            // final result = await ref
                            //     .read(appointmentProvider.notifier)
                            //     .pateintMedDocuAccess(
                            //       appointment.appointmentId,
                            //     );
                            //if (result != false) {
                            context.push(
                              PatientDocView.path,
                              extra: {
                                "patientDoc": patientData,
                                "appntId": appointment.appointmentId,
                              },
                            );
                            return;
                            //} else {
                            //   return CoreUtils.showtoast(
                            //     context,
                            //     "Patient Don't give access to see their document",
                            //     Colors.red,
                            //   );
                            // }
                          },
                          child: _buildScheduleTile(
                            context,
                            appointment,
                            patientData ?? AppUser(),
                          ),
                        );
                      }).toList(),

                      if (selectedAppointments
                          .where(
                            (a) =>
                                a.status ==
                                AppointmentStatus.acceptedByNurse.value,
                          )
                          .isEmpty)
                        // CoreUtils.buildInfoPlaceholder(
                        //   'No accepted appointments for today.',
                        //   Icons.event_available,
                        // ),
                        if (selectedAppointments.isEmpty)
                          CoreUtils.buildInfoPlaceholder(
                            'No appointments for this ${selectedDay?.day}/${selectedDay?.month}/${selectedDay?.year}.',
                            Icons.event_available,
                          ),
                    ],
                  ),
                ),
              ),
    );
  }

  // Helper for Calendar Grid (Simplified)
  // Helper for Appointment Tile
  Widget _buildScheduleTile(
    BuildContext context,
    Appointment appointment,
    AppUser patientData,
  ) {
    // String formatDateTime(DateTime dt) {
    //   return DateFormat("dd MMM  hh:mm a").format(dt);
    // }

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 6),
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(12.0),
        child: Row(
          children: [
            // const Icon(Icons.check_circle, color: Colors.green, size: 28),
            //  const SizedBox(width: 16),

            // Text Section
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    patientData.name ?? "",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${CoreUtils.formatDate(appointment.appointmentTimeFrom ?? DateTime.now())}•${CoreUtils.formatTime(appointment.appointmentTimeFrom ?? DateTime.now())}  TO \n${CoreUtils.formatDate(appointment.appointmentEndDate ?? DateTime.now())}•${CoreUtils.formatTime(appointment.appointmentTimeEnd ?? DateTime.now())}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),

            // Button
            ElevatedButton.icon(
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
                          user: patientData,
                        ),
                  ),
                );
              },
              icon: const Icon(Icons.directions, size: 18),
              label: const Text('Navigate'),
              style: ElevatedButton.styleFrom(
                minimumSize: Size(10, 30),
                backgroundColor: Colors.blue,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getMonthName(int month) {
    const names = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month];
  }
}
