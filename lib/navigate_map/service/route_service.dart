import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/cloudinary_upload/constant/cloudinary_const.dart';

class RouteService {
  // ---------------------------------------------------------
  // 🔵 1. Get RAW response (for parsing steps + coordinates)
  // ---------------------------------------------------------
  static Future<Map<String, dynamic>> getRouteRaw({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {
    final url =
        "https://api.openrouteservice.org/v2/directions/driving-car?api_key=${CloudinaryConst.apiKey}"
        "&start=$startLng,$startLat&end=$endLng,$endLat";

    final response = await http.get(Uri.parse(url));

    if (response.statusCode != 200) {
      print("ROUTING ERROR: ${response.body}");
      return {};
    }

    return jsonDecode(response.body);
  }

  // ---------------------------------------------------------
  // 🔵 2. Parse coordinates from RAW route
  // ---------------------------------------------------------
  static List<LatLng> parseCoordinates(Map<String, dynamic> data) {
    if (data.isEmpty) return [];

    final geometry = data["features"][0]["geometry"]["coordinates"] as List;

    return geometry.map((c) => LatLng(c[1], c[0])).toList();
  }

  // ---------------------------------------------------------
  // 🔵 3. Parse instructions from RAW route
  // ---------------------------------------------------------
  static List<String> parseInstructions(Map<String, dynamic> data) {
    if (data.isEmpty) return [];

    final steps =
        data["features"][0]["properties"]["segments"][0]["steps"] as List;

    return steps.map((s) => s["instruction"].toString()).toList();
  }

  // ---------------------------------------------------------
  // 🔵 4. Simple method (if you only need coordinates)
  // ---------------------------------------------------------
  static Future<List<LatLng>> getRoute({
    required double startLat,
    required double startLng,
    required double endLat,
    required double endLng,
  }) async {
    final data = await getRouteRaw(
      startLat: startLat,
      startLng: startLng,
      endLat: endLat,
      endLng: endLng,
    );

    return parseCoordinates(data);
  }
}
