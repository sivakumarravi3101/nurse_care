import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

abstract class TextStyles {
  static const TextStyle onboardingHeading = TextStyle(
    fontSize: 24,
    color: Color.fromRGBO(65, 165, 175, 1),
    fontWeight: FontWeight.w600,
    fontFamily: 'Inter',
  );
  static const TextStyle onboardingContents = TextStyle(
    fontSize: 12.8,
    fontWeight: FontWeight.w200,
    color: Colors.black,
    fontFamily: 'Poppins',
  );
  static const TextStyle entryFieldHintTextStyle = TextStyle(
    color: Colors.grey,
    fontWeight: FontWeight.bold,
    fontSize: 12,
    fontFamily: 'Inter',
  );
  static const TextStyle commonHeading = TextStyle(
    color: Colors.black,
    fontFamily: 'Inter',
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle elevatedButtonTextStyle = TextStyle(
    color: Colors.white,
    fontFamily: 'Poppins',
    fontSize: 16,
    fontWeight: FontWeight.w500,
  );
  static const TextStyle toastText = TextStyle(
    color: Colors.white,
    fontFamily: 'Lato',
    fontSize: 14,
    fontWeight: FontWeight.w300,
  );
  static const TextStyle commonTitleStyle = TextStyle(
    color: Colors.white,
    fontFamily: 'Inter',
    fontWeight: FontWeight.w700,
    fontSize: 22,
  );
  static const TextStyle profileName = TextStyle(
    color: Colors.white,
    fontFamily: 'Lato',
    fontSize: 24,
    fontWeight: FontWeight.w600,
  );
  static const TextStyle profiledetails = TextStyle(
    color: Colors.black,
    fontFamily: 'Inter',
    fontSize: 22,
    fontWeight: FontWeight.bold,
  );
  static const TextStyle profiledetailsValue = TextStyle(
    color: Colors.black,
    fontFamily: 'Inter',
    fontSize: 16,
    fontWeight: FontWeight.w200,
  );
  static const TextStyle profileCardTitle = TextStyle(
    fontSize: 16,
    fontFamily: 'Lato',
    fontWeight: FontWeight.w500,
    color: Colors.deepOrangeAccent,
  );
  static const TextStyle medicalHistoryCardTitle = TextStyle(
    fontSize: 20,
    fontFamily: 'Lato',
    fontWeight: FontWeight.w500,
    color: Colors.deepOrangeAccent,
  );
}
