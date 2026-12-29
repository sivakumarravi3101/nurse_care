class AdminDashboardData {
  final int newRequests;
  final int assigned;
  final int onDuty;
  final int rejectedByNurse;
  final int completed;
  final int cancelled;
  final int totalNurses;
  final int totalPatients;
  final Map<String, int> careTypeBreakdown;
  final List<RecentAppointmentItem> recentAppointments;

  const AdminDashboardData({
    required this.newRequests,
    required this.assigned,
    required this.onDuty,
    required this.rejectedByNurse,
    required this.completed,
    required this.cancelled,
    required this.totalNurses,
    required this.totalPatients,
    required this.careTypeBreakdown,
    required this.recentAppointments,
  });

  int get totalAppointments =>
      newRequests + assigned + onDuty + rejectedByNurse + completed + cancelled;

  factory AdminDashboardData.empty() => AdminDashboardData(
    newRequests: 0,
    assigned: 0,
    onDuty: 0,
    rejectedByNurse: 0,
    completed: 0,
    cancelled: 0,
    totalNurses: 0,
    totalPatients: 0,
    careTypeBreakdown: {},
    recentAppointments: [],
  );
}

class RecentAppointmentItem {
  final String appointmentId;
  final String patientName;
  final String typeOfCare;
  final String status;
  final DateTime createdAt;

  const RecentAppointmentItem({
    required this.appointmentId,
    required this.patientName,
    required this.typeOfCare,
    required this.status,
    required this.createdAt,
  });
}
