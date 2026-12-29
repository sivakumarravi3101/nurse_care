import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:json_annotation/json_annotation.dart';

class GeoPointConverter implements JsonConverter<GeoPoint?, dynamic> {
  const GeoPointConverter();

  @override
  GeoPoint? fromJson(dynamic json) {
    if (json is GeoPoint) return json;

    if (json is Map<String, dynamic>) {
      return GeoPoint(json['latitude'], json['longitude']);
    }

    return null;
  }

  @override
  dynamic toJson(GeoPoint? value) {
    if (value == null) return null;
    return {'latitude': value.latitude, 'longitude': value.longitude};
  }
}
