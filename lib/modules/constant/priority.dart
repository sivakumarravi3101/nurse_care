enum Priority { Urgent, Standard }

extension PriorityValue on Priority {
  String get value {
    switch (this) {
      case Priority.Urgent:
        return "Urgent";
      // case Priority.Fast:
      //   return "Fast";
      case Priority.Standard:
        return "Standard";
    }
  }

  static Priority fromStatus(String value) {
    switch (value) {
      case "Urgent":
        return Priority.Urgent;
      // case "Fast":
      //   return Priority.Fast;
      default:
        return Priority.Standard;
    }
  }
}

extension visitstatus on String {
  String ptoTamil() {
    const map = {"Urgent": 'அவசரம்', "Fast": 'வேகமாக', "Standard": 'பொதுவாக'};
    return map[this] ?? this;
  }
}
