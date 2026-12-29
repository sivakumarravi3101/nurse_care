// lib/mappls/services/smart_search_service.dart

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';

class SmartSearchResult {
  final String placeName;
  final String placeAddress;
  final double lat;
  final double lng;
  final String source; // 'mappls' or 'osm'

  SmartSearchResult({
    required this.placeName,
    required this.placeAddress,
    required this.lat,
    required this.lng,
    required this.source,
  });
}

class SmartSearchService {
  // ✅ Main Search Method
  // Tries Mappls eLoc → then OSM Nominatim
  Future<SmartSearchResult?> searchLocation(String query) async {
    debugPrint('Searching: $query');

    // ✅ Try Nominatim (OSM) - Most Reliable
    final osmResult = await _searchNominatim(query);
    if (osmResult != null) {
      debugPrint('OSM Result found: ${osmResult.lat}, ${osmResult.lng}');
      return osmResult;
    }

    debugPrint('No results found for: $query');
    return null;
  }

  // ✅ OSM Nominatim Search
  // Works well for most Indian addresses
  Future<SmartSearchResult?> _searchNominatim(String query) async {
    try {
      final response = await http.get(
        Uri.parse(
          'https://nominatim.openstreetmap.org/search'
          '?q=${Uri.encodeComponent(query)}'
          '&format=json'
          '&limit=5'
          '&countrycodes=in' // India only ✅
          '&addressdetails=1',
        ),
        headers: {'User-Agent': 'NurseCareApp/1.0'},
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);

        debugPrint('OSM Results: ${data.length}');
        if (data.isNotEmpty) {
          debugPrint('OSM First: ${data[0]}');
        }

        if (data.isNotEmpty) {
          final first = data[0];
          return SmartSearchResult(
            placeName: first['display_name']?.split(',').first ?? query,
            placeAddress: first['display_name'] ?? '',
            lat: double.tryParse(first['lat']?.toString() ?? '0') ?? 0.0,
            lng: double.tryParse(first['lon']?.toString() ?? '0') ?? 0.0,
            source: 'osm',
          );
        }
      }
      return null;
    } catch (e) {
      debugPrint('Nominatim Exception: $e');
      return null;
    }
  }
}
