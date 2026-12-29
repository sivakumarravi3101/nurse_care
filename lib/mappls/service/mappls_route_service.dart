// lib/mappls/services/mappls_route_service.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/mapples_config.dart';

class MapplsRoute {
  final List<LatLng> routePoints;
  final double distanceInKm;
  final int etaInMinutes;

  MapplsRoute({
    required this.routePoints,
    required this.distanceInKm,
    required this.etaInMinutes,
  });
}

class MapplsRouteService {
  // ✅ Get Access Token
  Future<String?> _getAccessToken() async {
    try {
      final response = await http.post(
        Uri.parse(MapplsConfig.authBaseUrl),
        headers: {'Content-Type': 'application/x-www-form-urlencoded'},
        body: {
          'grant_type': 'client_credentials',
          'client_id': MapplsConfig.clientId,
          'client_secret': MapplsConfig.clientSecret,
        },
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        return data['access_token'];
      }
      return null;
    } catch (e) {
      debugPrint('Token Exception: $e');
      return null;
    }
  }

  // ✅ Decode Polyline
  List<LatLng> _decodePolyline(String encoded) {
    List<LatLng> points = [];
    int index = 0;
    int len = encoded.length;
    int lat = 0;
    int lng = 0;

    while (index < len) {
      int b;
      int shift = 0;
      int result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dLat = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lat += dLat;

      shift = 0;
      result = 0;
      do {
        b = encoded.codeUnitAt(index++) - 63;
        result |= (b & 0x1F) << shift;
        shift += 5;
      } while (b >= 0x20);
      int dLng = ((result & 1) != 0 ? ~(result >> 1) : (result >> 1));
      lng += dLng;

      points.add(LatLng(lat / 1E5, lng / 1E5));
    }
    return points;
  }

  // ✅ Get Route
  Future<MapplsRoute?> getRoute({
    required LatLng nurseLocation,
    required LatLng patientLocation,
  }) async {
    try {
      final token = await _getAccessToken();
      if (token == null) return null;

      final url =
          '${MapplsConfig.routeBaseUrl}'
          '/${MapplsConfig.mapSdkKey}/route_adv/driving/'
          '${nurseLocation.longitude},${nurseLocation.latitude}'
          ';'
          '${patientLocation.longitude},${patientLocation.latitude}'
          '?geometries=polyline&overview=full&steps=false';

      final response = await http.get(
        Uri.parse(url),
        headers: {'Authorization': 'bearer $token'},
      );

      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        final routes = data['routes'];
        if (routes == null || routes.isEmpty) return null;

        final route = routes[0];
        final distanceInKm = (route['distance'] ?? 0) / 1000.0;
        final etaInMinutes = ((route['duration'] ?? 0) / 60).round();
        final encodedPolyline = route['geometry'] ?? '';
        final routePoints = _decodePolyline(encodedPolyline);

        return MapplsRoute(
          routePoints: routePoints,
          distanceInKm: distanceInKm,
          etaInMinutes: etaInMinutes,
        );
      }
      return null;
    } catch (e) {
      debugPrint('Route Exception: $e');
      return null;
    }
  }
}
