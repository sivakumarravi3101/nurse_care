import 'package:flutter/material.dart';

class CareType {
  final String title;
  final IconData icon; // Added icon field

  CareType({required this.title, required this.icon});
}

// List<CareType> careType = [
//   CareType(title: 'Nurse Practitioner'),
//   CareType(title: 'Mental health nursing'),
//   CareType(title: 'Nursing care'),
//   CareType(title: 'Cardiac nursing'),
//   CareType(title: 'ER nurse'),
//   CareType(title: 'Labor and Delivery Nurse'),
//   CareType(title: 'Oncology nursing'),
//   CareType(title: 'Registered Nurse'),
//   CareType(title: 'Pediatric nursing'),
//   CareType(title: 'Licensed Practical Nurse'),
//   CareType(title: 'Medical-Surgical Nursing'),
//   CareType(title: 'HomeCare'),
//   CareType(title: 'EdlderlyCare'),
//   CareType(title: 'Public Health Nurse'),
//   CareType(title: 'Critical care nursing'),
// ];
List<CareType> careType = [
  CareType(title: 'Homecare', icon: Icons.home_work_outlined),
  CareType(title: 'Elderlycare', icon: Icons.elderly_outlined),
  CareType(title: 'Generalnursing', icon: Icons.medical_services_outlined),
  CareType(title: 'Post-Operativecare', icon: Icons.bed_outlined),
  CareType(
    title: 'CriticalCare(ICUatHome)',
    icon: Icons.monitor_heart_outlined,
  ),
  CareType(title: 'WoundDressing&Injection', icon: Icons.vaccines_outlined),
  CareType(
    title: 'PhysiotherapySupport',
    icon: Icons.accessibility_new_outlined,
  ),
  CareType(title: 'Maternity&NewBornCare', icon: Icons.child_care_outlined),
  CareType(title: 'Childcare', icon: Icons.child_care_outlined),
];
List<CareType> careTypeTamil = [
  CareType(title: 'வீட்டு பராமரிப்பு', icon: Icons.home_work_outlined),
  CareType(title: 'முதியோர் பராமரிப்பு', icon: Icons.elderly_outlined),
  CareType(title: 'பொது நர்சிங்', icon: Icons.medical_services_outlined),
  CareType(
    title: 'அறுவை சிகிச்சைக்குப் பிந்தைய பராமரிப்பு',
    icon: Icons.bed_outlined,
  ),
  CareType(
    title: "கிரிட்டிகல் கேர்(ICUatHome)",
    icon: Icons.monitor_heart_outlined,
  ),
  CareType(
    title: 'காயம் மற்றும் ஊசி பராமரிப்பு',
    icon: Icons.vaccines_outlined,
  ),
  CareType(
    title: 'பிசியோதெரபி பராமரிப்பு',
    icon: Icons.accessibility_new_outlined,
  ),
  CareType(
    title: 'மகப்பேறு & புதிதாகப் பிறந்த பராமரிப்பு',
    icon: Icons.child_care_outlined,
  ),
  CareType(title: 'குழந்தை பராமரிப்பு', icon: Icons.child_care_outlined),
];
