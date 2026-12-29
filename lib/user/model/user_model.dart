import 'package:flutter/material.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/modules/appointment_book/widgets/nurse_card.dart';

class UserRole {
  final String title;
  final String description;
  final String image;

  UserRole({
    required this.title,
    required this.description,
    required this.image,
  });
}

final roles = [
  UserRole(
    title: 'Nurse',
    description: 'Take care of patients',
    image: Media.nurse_1,
  ),
  UserRole(
    title: 'Patient',
    description: 'Book appointments easily',
    image: Media.nurse_2,
  ),
  UserRole(
    title: 'Doctor',
    description: 'Provide consultation',
    image: Media.nurse_3,
  ),
];
