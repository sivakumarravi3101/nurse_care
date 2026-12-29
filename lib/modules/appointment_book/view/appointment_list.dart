// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:nurse_care/appointment/provider/appointment_provider.dart';
// import 'package:nurse_care/core/style/colors.dart';

// class AppointmentListScreen extends ConsumerWidget {
//   const AppointmentListScreen({super.key});

//   @override
//   Widget build(BuildContext context, WidgetRef ref) {
//     // Assuming you have a way to get the current patient ID
//     final patientId = "YOUR_PATIENT_ID"; 
//     final appointmentsAsync = ref.watch(appointmentProvider);

//     return Scaffold(
//       appBar: AppBar(title: const Text("My Appointments")),
//       body: appointmentsAsync.when(
//         data: (appointments) {
//           final patientAppointments = appointments.where((a) => a.patientId == patientId).toList();
          
//           return ListView.builder(
//             padding: const EdgeInsets.all(16),
//             itemCount: patientAppointments.length,
//             itemBuilder: (context, index) {
//               final appointment = patientAppointments[index];
//               return Card(
//                 elevation: 2,
//                 margin: const EdgeInsets.only(bottom: 12),
//                 shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                 child: ListTile(
//                   contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
//                   leading: const CircleAvatar(child: Icon(Icons.calendar_today)),
//                   title: Text("Nurse: ${appointment.nurseName}", style: const TextStyle(fontWeight: FontWeight.bold)),
//                   subtitle: Text("${appointment.date} • ${appointment.time}"),
//                   trailing: Icon(Icons.chevron_right, color: ColorsTheme.themeColour),
//                   onTap: () => context.push('/appointment-details/${appointment.appointmentId}'),
//                 ),
//               );
//             },
//           );
//         },
//         loading: () => const Center(child: CircularProgressIndicator()),
//         error: (e, st) => Center(child: Text("Error loading appointments: $e")),
//       ),
//     );
//   }
// }