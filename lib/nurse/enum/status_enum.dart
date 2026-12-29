enum AppointmentStatus {
  created,
  assignedByAdmin,
  acceptedByNurse,
  rejectedByNurse,
  completed,
  cancelled, // add this new one
}

extension AppointmentStatusX on AppointmentStatus {
  String get value {
    switch (this) {
      case AppointmentStatus.created:
        return 'created';
      case AppointmentStatus.assignedByAdmin:
        return 'assigned_by_admin';
      case AppointmentStatus.acceptedByNurse:
        return 'accepted_by_nurse';
      case AppointmentStatus.rejectedByNurse:
        return 'rejected_by_nurse';
      case AppointmentStatus.completed:
        return 'completed';
      case AppointmentStatus.cancelled:
        return 'cancelled';
    }
  }

  static AppointmentStatus fromValue(String value) {
    switch (value) {
      case 'assigned_by_admin':
        return AppointmentStatus.assignedByAdmin;
      case 'accepted_by_nurse':
        return AppointmentStatus.acceptedByNurse;
      case 'rejected_by_nurse':
        return AppointmentStatus.rejectedByNurse;
      case 'completed':
        return AppointmentStatus.completed;
      case 'cancelled':
        return AppointmentStatus.cancelled;
      default:
        return AppointmentStatus.created;
    }
  }

  /// human readable label
  String get label {
    switch (this) {
      case AppointmentStatus.created:
        return 'New Request';
      case AppointmentStatus.assignedByAdmin:
        return 'Assigned';
      case AppointmentStatus.acceptedByNurse:
        return 'On Duty';
      case AppointmentStatus.rejectedByNurse:
        return 'Rejected by Nurse';
      case AppointmentStatus.completed:
        return 'Completed';
      case AppointmentStatus.cancelled:
        return 'Cancelled';
    }
  }
}
