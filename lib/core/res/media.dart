abstract class Media {
  static const String basePath = 'assets/images';
  static const String iconBasePath = 'assets/images/icon';
  static const String lottieBasePath = 'assets/lottie';

  static const String nurse_1 = '$basePath/nurse1.png';
  static const String nurse_2 = '$basePath/nurse2.png';
  static const String nurse_3 = '$basePath/nurse3.png';
  static const String nurseNotFound = '$basePath/broken-image.png';

  static const String themeIcon = "$basePath/icon/stethoscope1.ico";
  static const String genderIcon = "$basePath/gender.png";
  static const String patientIcon = "$basePath/icon/patient.ico";

  ///nav bar images
  static const String homeUnselect = '$iconBasePath/home_unselect.ico';
  static const String homeSelect = '$iconBasePath/home_select.ico';
  static const String appointmentSelect =
      '$iconBasePath/appointment_select.ico';
  static const String appointmentUnselect = '$iconBasePath/appointment.ico';
  static const String favSelect = '$iconBasePath/healthy_select.ico';
  static const String favUnSelect = '$iconBasePath/healthy.ico';
  static const String nurseProfileUnselect = '$iconBasePath/nurse_profile.ico';
  static const String nurseProfileSelect =
      '$iconBasePath/nurse_profile_select.ico';
  static const String assignmentSelect =
      '$iconBasePath/assignment_selected.ico';
  static const String assignmentUnSelect = '$iconBasePath/assignment.ico';
  static const String patientProfileUnselect =
      '$iconBasePath/male-and-female-unselect.ico';
  static const String patientProfileSelect =
      '$iconBasePath/male-and-female-select.ico';
  //loader animation
  static const String noInternet = '$lottieBasePath/no_internet.json';
  static const String loader = '$lottieBasePath/medical_loader.json';
  static const String buttonLoader = '$lottieBasePath/electrocardiogram.json';
  static const String locaionPingLoader =
      '$lottieBasePath/Map_pin_location.json';
  static const String nurseOntheWay = '$lottieBasePath/Delivery.json';
  static const String nurseAssign = '$lottieBasePath/find_nurse.json';
  static const String requestRecieve = '$lottieBasePath/Message _received.json';
}
