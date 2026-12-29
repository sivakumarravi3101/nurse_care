import 'package:cloud_firestore/cloud_firestore.dart';

class Appointment {
  final String appointmentId;
  final String patientId;
  final String? nurseId;
  final String status;
  final String? typeOfCare;
  final DateTime? appointmentTimeFrom;
  final DateTime? appointmentTimeEnd;
  final DateTime createdAt;
  final GeoPoint patientLocation;
  final GeoPoint nurseLocation;
  final String? notes;
  final DateTime? appointmentStartDate;
  final DateTime? appointmentEndDate;
  final bool? isAccessDocument;
  final String? problemDescription;
  final String? priority;
  final String? adminId; // Admin who assigned the nurse
  final String? assignedNurseId; // Nurse chosen by admin (before accept)
  final DateTime? assignedAt; // When admin assigned nurse
  final List<String>? excludedNurseIds;
  final DateTime? nurseRespondedAt; // Accept / reject timestamp
  final String? nurseResponse; // 'accepted' | 'rejected'
  final DateTime? expiresAt; // auto-release time

  final bool? isLocked; // First-accept lock
  final bool? isDeleted;
  final bool? isViewed;

  Appointment({
    required this.appointmentId,
    required this.patientId,
    required this.nurseId,
    required this.status,
    required this.appointmentTimeFrom,
    this.appointmentTimeEnd,
    required this.createdAt,
    required this.patientLocation,
    required this.nurseLocation,
    this.notes,
    this.appointmentEndDate,
    this.appointmentStartDate,
    this.isAccessDocument,
    this.problemDescription,
    this.priority,
    this.assignedNurseId,
    this.assignedAt,
    this.nurseRespondedAt,
    this.nurseResponse,
    this.isLocked,
    this.adminId,
    this.typeOfCare,
    this.expiresAt,
    this.isDeleted,
    this.isViewed,
    this.excludedNurseIds,
  });
  // Add this getter to your Appointment class
  double get durationHours {
    if (appointmentTimeFrom == null || appointmentTimeEnd == null) {
      return 0.0; // Default to 1 hour if end time isn't set, or return 0.0
    }
    // Calculate difference in minutes and convert to hours
    final difference = appointmentTimeEnd!.difference(appointmentTimeFrom!);
    return difference.inSeconds / 3600.0;
  }

  /// Convert Firestore → Model
  factory Appointment.fromMap(Map<String, dynamic> map, String docId) {
    return Appointment(
      appointmentId: docId,
      patientId: map['patientId'],
      nurseId: map['nurseId'] as String?,
      status: map['status'],
      appointmentTimeFrom:
          map['appointmentTime'] != null
              ? (map['appointmentTime'] as Timestamp).toDate()
              : null,
      appointmentTimeEnd:
          map['appointmentTimeEnd'] != null
              ? (map['appointmentTimeEnd'] as Timestamp).toDate()
              : null,
      createdAt: (map['createdAt'] as Timestamp).toDate(),
      patientLocation: map['patientLocation'],
      nurseLocation: map['nurseLocation'],
      typeOfCare: map['typeofCare'] as String?,
      notes: map['notes'],
      appointmentStartDate: (map['appointmentStartDate'] as Timestamp).toDate(),
      appointmentEndDate: (map['appointmentEndDate'] as Timestamp).toDate(),
      isAccessDocument: map['isAccessDocument'] as bool?,
      problemDescription: map['problemDescription'] as String?,
      priority: map['priority'] as String?,
      adminId: map['adminId'],
      assignedNurseId: map['assignedNurseId'],
      assignedAt:
          map['assignedAt'] != null
              ? (map['assignedAt'] as Timestamp).toDate()
              : null,
      excludedNurseIds:
          (map['excludedNurseIds'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList(),
      nurseResponse: map['nurseResponse'],
      nurseRespondedAt:
          map['nurseRespondedAt'] != null
              ? (map['nurseRespondedAt'] as Timestamp).toDate()
              : null,

      isLocked: map['isLocked'] ?? false,
      expiresAt:
          map['expiresAt'] != null
              ? (map['expiresAt'] as Timestamp).toDate()
              : null,
      isDeleted: map['isDeleted'] as bool?,
      isViewed: map['isViewed'] as bool?,
    );
  }

  /// Convert Model → Firestore
  Map<String, dynamic> toMap() {
    return {
      "patientId": patientId,
      "nurseId": nurseId,
      "status": status,
      "appointmentTime": appointmentTimeFrom,
      "createdAt": createdAt,
      "patientLocation": patientLocation,
      "nurseLocation": nurseLocation,
      "notes": notes,
      "appointmentStartDate": appointmentStartDate,
      "appointmentEndDate": appointmentEndDate,
      "appointmentTimeEnd": appointmentTimeEnd,
      "isAccessDocument": isAccessDocument,
      "problemDescription": problemDescription,
      "priority": priority,
      "adminId": adminId,
      "assignedNurseId": assignedNurseId,
      "assignedAt": assignedAt,
      "nurseResponse": nurseResponse,
      "nurseRespondedAt": nurseRespondedAt,
      "isLocked": isLocked,
      "typeofCare": typeOfCare,
      "expiresAt": expiresAt,
      "isDeleted": false,
      "isViewed": false,
      if (excludedNurseIds != null) 'excludedNurseIds': excludedNurseIds,
    };
  }

  Appointment copyWith({
    String? appointmentId,
    String? patientId,
    String? adminId,
    String? nurseId,
    String? assignedNurseId,
    DateTime? assignedAt,
    DateTime? expiresAt,
    DateTime? nurseRespondedAt,
    String? nurseResponse,
    String? status,
    String? priority,
    bool? isLocked,
    String? typeOfCare,
    DateTime? appointmentTimeFrom,
    String? problemDescription,
    bool? isDeleted,
    bool? isViewed,
    List<String>? excludedNurseIds,
  }) {
    return Appointment(
      appointmentId: appointmentId ?? this.appointmentId,
      patientId: patientId ?? this.patientId,
      adminId: adminId ?? this.adminId,
      nurseId: nurseId ?? this.nurseId,
      assignedNurseId: assignedNurseId ?? this.assignedNurseId,
      assignedAt: assignedAt ?? this.assignedAt,
      expiresAt: expiresAt ?? this.expiresAt,
      nurseRespondedAt: nurseRespondedAt ?? this.nurseRespondedAt,
      nurseResponse: nurseResponse ?? this.nurseResponse,
      status: status ?? this.status,
      priority: priority ?? this.priority,
      isLocked: isLocked ?? this.isLocked,
      typeOfCare: typeOfCare ?? this.typeOfCare,
      appointmentTimeFrom: appointmentTimeFrom ?? this.appointmentTimeFrom,
      problemDescription: problemDescription ?? this.problemDescription,
      createdAt: createdAt ?? this.createdAt,
      nurseLocation: nurseLocation ?? this.nurseLocation,
      patientLocation: patientLocation ?? this.patientLocation,
      isDeleted: isDeleted ?? this.isDeleted,
      isViewed: isViewed ?? this.isViewed,
      excludedNurseIds: excludedNurseIds ?? this.excludedNurseIds,
    );
  }
}
