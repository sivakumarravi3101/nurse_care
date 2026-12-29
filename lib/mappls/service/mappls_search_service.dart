// lib/mappls/services/mappls_search_service.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/mapples_config.dart';
import 'package:nurse_care/mappls/provider/mapples_state.dart';

class MapplsSearchService {
  // ✅ Get Access Token
  Future<String?> getAccessToken() async {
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
      } else {
        debugPrint('Token Error: ${response.body}');
        return null;
      }
    } catch (e) {
      debugPrint('Token Exception: $e');
      return null;
    }
  }

  // ✅ Search Address
  // Future<List<MapplsPlace>> searchAddress(String query) async {
  //   try {
  //     final token = await getAccessToken();
  //     if (token == null) return [];

  //     final response = await http.get(
  //       Uri.parse(
  //         '${MapplsConfig.searchBaseUrl}'
  //         '?query=${Uri.encodeComponent(query)}'
  //         '&region=IND'
  //         '&pod=CITY'
  //         '&bridge=true'
  //         '&tokenizeAddress=true',
  //       ),
  //       headers: {'Authorization': 'bearer $token'},
  //     );

  //     if (response.statusCode == 200) {
  //       final data = json.decode(response.body);
  //       final List suggestions = data['suggestedLocations'] ?? [];
  //       final topResults = suggestions.take(3).toList();
  //       // ✅ Get eLoc for each result
  //       // then fetch lat/lng for first result
  //       List<MapplsPlace> places = [];

  //       for (var place in topResults) {
  //         final eLoc = place['eLoc'] ?? '';

  //         // ✅ Get lat/lng from eLoc
  //         final latLng = await _getLatLngFromEloc(eLoc: eLoc, token: token);

  //         places.add(
  //           MapplsPlace(
  //             placeName: place['placeName'] ?? '',
  //             placeAddress: place['placeAddress'] ?? '',
  //             eLoc: eLoc,
  //             lat: latLng?.latitude ?? 0.0,
  //             lng: latLng?.longitude ?? 0.0,
  //           ),
  //         );
  //       }

  //       return places;
  //     }
  //     return [];
  //   } catch (e) {
  //     debugPrint('Search Exception: $e');
  //     return [];
  //   }
  // }\

  Future<List<MapplsPlace>> searchAddress(String query) async {
    try {
      final token = await getAccessToken();
      if (token == null) return [];

      // ✅ Use Autosuggest API instead
      // This returns lat/lng directly!
      final response = await http.get(
        Uri.parse(
          'https://atlas.mappls.com/api/places'
          '/search/json'
          '?query=${Uri.encodeComponent(query)}'
          '&region=IND'
          '&includePOI=true',
        ),
        headers: {'Authorization': 'bearer $token'},
      );

      debugPrint('Search Response: ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // Try different response keys
        final List suggestions =
            data['suggestedLocations'] ??
            data['results'] ??
            data['places'] ??
            [];

        debugPrint('Total results: ${suggestions.length}');

        if (suggestions.isNotEmpty) {
          debugPrint('First result keys:');
          (suggestions[0] as Map).forEach((k, v) {
            debugPrint('  $k: $v');
          });
        }

        return suggestions.take(5).map((place) {
          // Try all possible lat/lng field names
          final lat =
              double.tryParse(
                place['latitude']?.toString() ??
                    place['lat']?.toString() ??
                    place['y']?.toString() ??
                    '0',
              ) ??
              0.0;

          final lng =
              double.tryParse(
                place['longitude']?.toString() ??
                    place['lng']?.toString() ??
                    place['x']?.toString() ??
                    '0',
              ) ??
              0.0;

          return MapplsPlace(
            placeName: place['placeName'] ?? place['name'] ?? '',
            placeAddress: place['placeAddress'] ?? place['address'] ?? '',
            eLoc: place['eLoc'] ?? '',
            lat: lat,
            lng: lng,
          );
        }).toList();
      }
      return [];
    } catch (e) {
      debugPrint('Search Exception: $e');
      return [];
    }
  }

  // ✅ Step 2: Convert eLoc → lat/lng
  Future<LatLng?> _getLatLngFromEloc({
    required String eLoc,
    required String token,
  }) async {
    try {
      // ✅ Try Option 1: Place Detail API
      final response = await http.get(
        Uri.parse(
          'https://atlas.mappls.com/api/places/geocode'
          '?address=$eLoc',
        ),
        headers: {
          'Authorization': 'bearer $token',
          'Content-Type': 'application/json',
        },
      );

      debugPrint('eLoc Response ($eLoc): ${response.body}');

      if (response.statusCode == 200) {
        final data = json.decode(response.body);

        // ✅ Try copResults first
        if (data['copResults'] != null) {
          final result = data['copResults'];
          final lat =
              double.tryParse(result['latitude']?.toString() ?? '0') ?? 0.0;
          final lng =
              double.tryParse(result['longitude']?.toString() ?? '0') ?? 0.0;
          debugPrint('Got coords: $lat, $lng');
          return LatLng(lat, lng);
        }

        // ✅ Try results array
        if (data['results'] != null && data['results'].isNotEmpty) {
          final result = data['results'][0];
          final lat =
              double.tryParse(result['latitude']?.toString() ?? '0') ?? 0.0;
          final lng =
              double.tryParse(result['longitude']?.toString() ?? '0') ?? 0.0;
          debugPrint('Got coords: $lat, $lng');
          return LatLng(lat, lng);
        }
      }

      // ✅ Try Option 2: Reverse with eLoc directly
      final response2 = await http.get(
        Uri.parse(
          'https://atlas.mappls.com/api/places/'
          'geocode?eLoc=$eLoc&region=IND',
        ),
        headers: {'Authorization': 'bearer $token'},
      );

      debugPrint('eLoc Option2 ($eLoc): ${response2.body}');

      return null;
    } catch (e) {
      debugPrint('eLoc Exception: $e');
      return null;
    }
  }
}
