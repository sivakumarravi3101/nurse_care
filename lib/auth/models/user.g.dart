// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'user.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AppUser _$AppUserFromJson(Map<String, dynamic> json) => AppUser(
  id: json['id'] as String?,
  name: json['name'] as String?,
  email: json['email'] as String?,
  phone: json['phone'] as String?,
  createdAt:
      json['createdAt'] == null
          ? null
          : DateTime.parse(json['createdAt'] as String),
  gender: (json['gender'] as num?)?.toInt(),
  dob: json['dob'] == null ? null : DateTime.parse(json['dob'] as String),
  role: json['role'] as String?,
  isProfileDone: json['isProfileDone'] as bool? ?? false,
  allergies:
      (json['allergies'] as List<dynamic>?)?.map((e) => e as String).toList(),
  bloodGroup: json['bloodGroup'] as String?,
  city: json['city'] as String?,
  country: json['country'] as String?,
  currentMedications:
      (json['currentMedications'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
  emergencyContactName: json['emergencyContactName'] as String?,
  emergencyContactPhone: json['emergencyContactPhone'] as String?,
  addressLine1: json['addressLine1'] as String?,
  medicalHistory:
      (json['medicalHistory'] as List<dynamic>?)
          ?.map((e) => MedicalHistory.fromJson(e as Map<String, dynamic>))
          .toList(),
  profileImageUrl: json['profileImageUrl'] as String?,
  state: json['state'] as String?,
  age: json['age'] as String?,
  deviceToken: json['deviceToken'] as String?,
  isAvailable: json['isAvailable'] as bool?,
  location: const GeoPointConverter().fromJson(json['location']),
  rating: (json['rating'] as num?)?.toDouble(),
  totalRatings: (json['totalRatings'] as num?)?.toDouble(),
  lastLocationUpdatedAt:
      json['lastLocationUpdatedAt'] == null
          ? null
          : (json['lastLocationUpdatedAt'] as Timestamp).toDate(),

  availableDays:
      (json['availableDays'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList(),
  baseFee: (json['baseFee'] as num?)?.toDouble(),
  certificateUrl:
      (json['certificateUrl'] as List<dynamic>?)
          ?.map((e) => NurseCertificates.fromJson(e as Map<String, dynamic>))
          .toList(),
  experienceYears: (json['experienceYears'] as num?)?.toInt(),
  homeVisitAvailable: json['homeVisitAvailable'] as bool?,
  idProofUrl:
      (json['idProof'] as List<dynamic>?)
          ?.map((e) => NurseCertificates.fromJson(e as Map<String, dynamic>))
          .toList(),

  licenseNumber: json['licenseNumber'] as String?,
  qualification: json['qualification'] as String?,
  specialization: json['specialization'] as String?,
  verified: json['verified'] as bool?,
  visitFeePerKm: (json['visitFeePerKm'] as num?)?.toDouble(),
  workingHoursEnd: json['workingHoursEnd'] as String?,
  workingHoursStart: json['workingHoursStart'] as String?,
  serviceRadius: json['serviceRadius'] as String?,
  pincode: json['pincode'] as String?,
);

Map<String, dynamic> _$AppUserToJson(AppUser instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'email': instance.email,
  'phone': instance.phone,
  'createdAt': instance.createdAt?.toIso8601String(),
  'dob': instance.dob?.toIso8601String(),
  'gender': instance.gender,
  'role': instance.role,
  'isProfileDone': instance.isProfileDone,
  'addressLine1': instance.addressLine1,
  'state': instance.state,
  'city': instance.city,
  'country': instance.country,
  'emergencyContactName': instance.emergencyContactName,
  'emergencyContactPhone': instance.emergencyContactPhone,
  'medicalHistory': instance.medicalHistory?.map((e) => e.toJson()).toList(),
  'currentMedications': instance.currentMedications,
  'profileImageUrl': instance.profileImageUrl,
  'bloodGroup': instance.bloodGroup,
  'allergies': instance.allergies,
  'age': instance.age,
  'location': const GeoPointConverter().toJson(instance.location),
  'lastLocationUpdatedAt': instance.lastLocationUpdatedAt?.toIso8601String(),
  'deviceToken': instance.deviceToken,
  'isAvailable': instance.isAvailable,
  'rating': instance.rating,
  'totalRatings': instance.totalRatings,
  'qualification': instance.qualification,
  'experienceYears': instance.experienceYears,
  'specialization': instance.specialization,
  'licenseNumber': instance.licenseNumber,
  'verified': instance.verified,
  'workingHoursStart': instance.workingHoursStart,
  'workingHoursEnd': instance.workingHoursEnd,
  'availableDays': instance.availableDays,
  'baseFee': instance.baseFee,
  'visitFeePerKm': instance.visitFeePerKm,
  'homeVisitAvailable': instance.homeVisitAvailable,
  'certificateUrl': instance.certificateUrl,
  'idProof': instance.idProofUrl,
  "serviceRadius": instance.serviceRadius,
  "pincode": instance.pincode,
};

MedicalHistory _$MedicalHistoryFromJson(Map<String, dynamic> json) =>
    MedicalHistory(
      displayName: json['displayName'] as String?,
      url: json['url'] as String?,
      pId: json['public_id'] as String?,
      format: json['format'] as String?,
    );
Map<String, dynamic> _$MedicalHistoryToJson(MedicalHistory instance) =>
    <String, dynamic>{
      'displayName': instance.displayName,
      'url': instance.url,
      'public_id': instance.pId,
      'format': instance.format,
    };

NurseCertificates _$NurseCertificatesFromJson(Map<String, dynamic> json) =>
    NurseCertificates(
      displayName: json['displayName'] as String?,
      url: json['url'] as String?,
      pId: json['public_id'] as String?,
      format: json['format'] as String?,
    );

Map<String, dynamic> _$NurseCertificatesToJson(NurseCertificates instance) =>
    <String, dynamic>{
      'displayName': instance.displayName,
      'url': instance.url,
      'public_id': instance.pId,
      'format': instance.format,
    };
