import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/cloudinary_upload/constant/cloudinary_const.dart';
import 'package:nurse_care/navigate_map/model/pharmacy_model.dart';

class NearbyPharmacyService {
  Future<List<Pharmacy>> fetchNearbyPharmacies(
    LatLng center,
    double radius,
  ) async {
    final query = '''
[out:json];
(
  node["amenity"="pharmacy"](around:$radius,${center.latitude},${center.longitude});
  way["amenity"="pharmacy"](around:$radius,${center.latitude},${center.longitude});
  relation["amenity"="pharmacy"](around:$radius,${center.latitude},${center.longitude});

  node["shop"="chemist"](around:$radius,${center.latitude},${center.longitude});
  way["shop"="chemist"](around:$radius,${center.latitude},${center.longitude});

  node["shop"="medical"](around:$radius,${center.latitude},${center.longitude});
  way["shop"="medical"](around:$radius,${center.latitude},${center.longitude});

  node["healthcare"="pharmacy"](around:$radius,${center.latitude},${center.longitude});
  way["healthcare"="pharmacy"](around:$radius,${center.latitude},${center.longitude});
);
out center;
''';

    print("the final quer is $query");
    final response = await http.post(
      Uri.parse(CloudinaryConst.pharmacy_route),
      body: {"data": query},
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to load pharmacies");
    }
    print("the response ccode is ${response.statusCode}");

    final data = jsonDecode(response.body);
    final elements = data["elements"] as List;

    return elements
        .map((e) {
          final lat = e["lat"] ?? e["center"]?["lat"];
          final lon = e["lon"] ?? e["center"]?["lon"];

          if (lat == null || lon == null) return null;

          return Pharmacy(
            name: e["tags"]?["name"] ?? "Pharmacy",
            location: LatLng(lat, lon),
          );
        })
        .whereType<Pharmacy>()
        .toList();
  }

  Future<Map<String, dynamic>?> searchAddress(String query) async {
    // 1. CLEANING PHASE: Remove "noise" that confuses Nominatim
    String cleanedQuery =
        query
            // Remove "Door No", "No:", "D.No" etc.
            .replaceAll(
              RegExp(
                r'(?:door\s*no|d\.?no|no\.?)\s*[:.-]?\s*\d*\w*',
                caseSensitive: false,
              ),
              '',
            )
            // Remove common road prefixes that are often mapped differently
            .replaceAll(
              RegExp(r'National Highway\s*\d*[A-Z]*', caseSensitive: false),
              '',
            )
            .replaceAll(RegExp(r'NH\s*\d*[A-Z]*', caseSensitive: false), '')
            // Replace multiple commas or dots with a single space
            .replaceAll(RegExp(r'[.,]{2,}'), ' ')
            // Replace multiple spaces with a single space
            .replaceAll(RegExp(r'\s+'), ' ')
            .trim();

    // Try fetching the specific cleaned address first
    var result = await _fetchFromNominatim(cleanedQuery);

    // 2. FALLBACK PHASE: If specific fails, try a broader search (Village + Pincode)
    if (result == null) {
      debugPrint("Specific search failed, trying fallback...");

      // Attempt to extract the last two parts (e.g., "Varichikudy 609609")
      List<String> parts = cleanedQuery.split(' ');
      if (parts.length > 1) {
        String fallback =
            "${parts[parts.length - 2]} ${parts[parts.length - 1]}";
        result = await _fetchFromNominatim(fallback);
      }
    }

    return result;
  }

  // Separate the API call to keep the logic clean
  Future<Map<String, dynamic>?> _fetchFromNominatim(String searchKey) async {
    final url = Uri.https('nominatim.openstreetmap.org', '/search', {
      'q': searchKey,
      'format': 'json',
      'limit': '1',
      'addressdetails': '1',
      'countrycodes': 'in', // Keep search restricted to India
    });

    try {
      final response = await http.get(
        url,
        headers: {
          'User-Agent': 'NurseCareApp_Personal_Project', // Unique User-Agent
          'Accept-Language': 'en',
        },
      );

      if (response.statusCode == 200) {
        final List data = json.decode(response.body);
        if (data.isNotEmpty) {
          return {
            'lat': double.parse(data[0]['lat']),
            'lon': double.parse(data[0]['lon']),
            'display_name': data[0]['display_name'],
          };
        }
      }
    } catch (e) {
      debugPrint("Nominatim error for $searchKey: $e");
    }
    return null;
  }
}
