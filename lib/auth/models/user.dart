import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:nurse_care/utils/geopoint_converter.dart';

part 'user.g.dart';

@JsonSerializable(explicitToJson: true)
class AppUser {
  String? id;
  String? name;
  String? email;
  String? phone;
  DateTime? createdAt;
  DateTime? dob;
  int? gender;
  final String? role;
  final bool? isProfileDone;
  final String? addressLine1;
  final String? state;
  final String? city;
  final String? country;
  final String? pincode;
  final String? emergencyContactName;
  final String? emergencyContactPhone;
  final List<MedicalHistory>? medicalHistory;
  final List<String>? currentMedications;
  final String? profileImageUrl;
  final String? bloodGroup;
  final List<String>? allergies;
  final String? age;
  @GeoPointConverter()
  final GeoPoint? location; // <-- ⭐ ADD THIS
  final DateTime? lastLocationUpdatedAt; // optional
  final String? deviceToken; // For FCM notifications
  final bool? isAvailable; // For nurses
  final double? rating; // (optional)
  final double? totalRatings; // (optional)
  final String? qualification;
  final int? experienceYears;
  final String? specialization;
  final String? licenseNumber;
  final String? serviceRadius;
  final bool? verified;

  final String? workingHoursStart;
  final String? workingHoursEnd;
  final List<String>? availableDays;

  final double? baseFee;
  final double? visitFeePerKm;
  final bool? homeVisitAvailable;

  final List<NurseCertificates>? certificateUrl;
  final List<NurseCertificates>? idProofUrl;

  AppUser({
    this.id,
    this.name,
    this.email,
    this.phone,
    this.createdAt,
    this.gender,
    this.dob,
    this.role,
    this.isProfileDone = false,
    this.allergies,
    this.bloodGroup,
    this.city,
    this.country,
    this.currentMedications,
    this.emergencyContactName,
    this.emergencyContactPhone,
    this.addressLine1,
    this.medicalHistory,
    this.profileImageUrl,
    this.state,
    this.age,
    this.deviceToken,
    this.isAvailable,
    this.location,
    this.rating,
    this.totalRatings,
    this.lastLocationUpdatedAt,
    this.availableDays,
    this.baseFee,
    this.certificateUrl,
    this.experienceYears,
    this.homeVisitAvailable,
    this.idProofUrl,
    this.licenseNumber,
    this.qualification,
    this.specialization,
    this.verified,
    this.visitFeePerKm,
    this.workingHoursEnd,
    this.workingHoursStart,
    this.serviceRadius,
    this.pincode,
  });
  factory AppUser.fromJson(Map<String, dynamic> json, String id) =>
      _$AppUserFromJson(json)..id = id;
  Map<String, dynamic> toJson() => _$AppUserToJson(this);
  Map<String, dynamic> registerToJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'createdAt': createdAt?.toIso8601String(),
    'dob': dob?.toIso8601String(),
    'gender': gender,
    "isProfileDone": false,
    "role": "",
    "pincode": "",
    "profileImageUrl": null,
  };
  factory AppUser.fromFirestore(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['name'],
      email: data['email'],
      role: data['role'],
      deviceToken: data['deviceToken'],
      isAvailable: data['isAvailable'],
      rating: (data['rating'] ?? 0).toDouble(),
      totalRatings: (data['totalRatings'] ?? 0).toDouble(),
      experienceYears: data['experienceYears'],
      certificateUrl:
          (data['certificateUrl'] as List<dynamic>?)
              ?.map(
                (e) => NurseCertificates.fromJson(e as Map<String, dynamic>),
              )
              .toList(),
      // Firestore GeoPoint stored directly
      location: data['location'],
      qualification: data['qualification'] as String?,
      specialization: data['specialization'] as String?,
      serviceRadius: data['serviceRadius'] as String?,
      homeVisitAvailable: data['homeVisitAvailable'] as bool?,
      profileImageUrl: data['profileImageUrl'] as String?,
      phone: data['phone'] as String?,
    );
  }
  factory AppUser.fromAdmin(String id, Map<String, dynamic> data) {
    return AppUser(
      id: id,
      name: data['name'],
      email: data['email'],
      role: data['role'],
      deviceToken: data['deviceToken'],
      phone: data['phone'],
    );
  }
}

@JsonSerializable()
class MedicalHistory {
  final String? displayName;
  final String? url;
  final String? pId;
  final String? format;
  MedicalHistory({this.displayName, this.url, this.pId, this.format});
  factory MedicalHistory.fromJson(Map<String, dynamic> json) =>
      _$MedicalHistoryFromJson(json);
  Map<String, dynamic> toJson() => _$MedicalHistoryToJson(this);
}

class NurseCertificates {
  final String? displayName;
  final String? url;
  final String? pId;
  final String? format;
  NurseCertificates({this.displayName, this.url, this.pId, this.format});
  factory NurseCertificates.fromJson(Map<String, dynamic> json) =>
      _$NurseCertificatesFromJson(json);
  Map<String, dynamic> toJson() => _$NurseCertificatesToJson(this);
}

class UserLocation {
  final double latitude;
  final double longitude;

  UserLocation({required this.latitude, required this.longitude});

  factory UserLocation.fromJson(dynamic json) {
    // If it is a GeoPoint from Firestore
    if (json is GeoPoint) {
      return UserLocation(latitude: json.latitude, longitude: json.longitude);
    }

    // If it is a Map {latitude: x, longitude: y}
    return UserLocation(
      latitude: json['latitude'],
      longitude: json['longitude'],
    );
  }

  Map<String, dynamic> toJson() => {
    'latitude': latitude,
    'longitude': longitude,
  };
}
