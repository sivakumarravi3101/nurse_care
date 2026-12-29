import 'dart:math';

import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class LocationService {
  /// Checks for location permission and returns the current position.
  static Future<Position?> getCurrentPosition() async {
    // 1. Check if GPS is actually turned on
    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) {
      debugPrint('❌ Location services are disabled.');
      await Geolocator.openLocationSettings();
      return null;
    }

    // 2. Check Permissions (Always do this)
    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) {
        debugPrint('❌ Location permissions are denied.');
        return null;
      }
    }

    if (permission == LocationPermission.deniedForever) {
      debugPrint('❌ Location permissions are permanently denied.');
      return null;
    }

    // 3. Get the position with a fallback for Android 12 "Approximate" users
    try {
      return await Geolocator.getCurrentPosition(
        // Changed to 'medium' to support both Precise and Approximate selections
        desiredAccuracy: LocationAccuracy.medium,
        timeLimit: const Duration(
          seconds: 8,
        ), // Increased slightly for slower GPS locks
      );
    } catch (e) {
      debugPrint("Error fetching location: $e");

      // Last resort: Try getting the last known position if current fails
      return await Geolocator.getLastKnownPosition();
    }
  }

  /// Updates the current user's location in Firestore
  static Future<void> updateUserLocation() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;
      if (uid == null) {
        debugPrint('⚠️ No user logged in.');
        return;
      }

      final position = await getCurrentPosition();
      if (position == null) {
        debugPrint('⚠️ Could not get location.');
        return;
      }

      await FirebaseFirestore.instance.collection('users').doc(uid).update({
        'location': GeoPoint(position.latitude, position.longitude),
        'lastLocationUpdatedAt': FieldValue.serverTimestamp(),
      });

      debugPrint(
        '✅ Location updated: (${position.latitude}, ${position.longitude})',
      );
    } catch (e) {
      debugPrint('❌ Error updating location: $e');
    }
  }

  /// Continuously updates location every [intervalSeconds] while app is active.
  /// (optional, use carefully to avoid battery drain)
  static Stream<Position> listenToLocationChanges({
    int intervalSeconds = 30,
  }) async* {
    await Geolocator.requestPermission();

    yield* Geolocator.getPositionStream(
      locationSettings: LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 10, // only emit if user moved >10m
      ),
    );
  }
}

class LocationUtils {
  static double calculateDistanceKm(
    double lat1,
    double lon1,
    double lat2,
    double lon2,
  ) {
    const double R = 6371;
    double dLat = _deg2rad(lat2 - lat1);
    double dLon = _deg2rad(lon2 - lon1);
    double a =
        sin(dLat / 2) * sin(dLat / 2) +
        cos(_deg2rad(lat1)) *
            cos(_deg2rad(lat2)) *
            sin(dLon / 2) *
            sin(dLon / 2);
    double c = 2 * atan2(sqrt(a), sqrt(1 - a));
    double distance = R * c;
    return distance;
  }

  static double _deg2rad(double deg) => deg * (pi / 180.0);
}
