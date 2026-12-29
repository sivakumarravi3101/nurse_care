// lib/mappls/providers/mappls_state.dart

import 'package:latlong2/latlong.dart';

class MapplsPlace {
  final String placeName;
  final String placeAddress;
  final String eLoc;
  final double lat;
  final double lng;

  MapplsPlace({
    required this.placeName,
    required this.placeAddress,
    required this.lat,
    required this.lng,
    required this.eLoc,
  });
}

class MapplsState {
  // Loading & Error
  final bool isLoading;
  final String? errorMessage;

  // ✅ Access Token for map tiles
  final String? accessToken;

  // Search Results
  final List<MapplsPlace> searchResults;
  final MapplsPlace? selectedPlace;

  // Route
  final List<LatLng> routePoints;
  final double? distanceInKm;
  final int? etaInMinutes;

  // Locations
  final LatLng? patientLocation;
  final LatLng? nurseCurrentLocation;

  // Map Ready
  final bool isMapReady;

  MapplsState({
    this.isLoading = false,
    this.errorMessage,
    this.accessToken,
    this.searchResults = const [],
    this.selectedPlace,
    this.routePoints = const [],
    this.distanceInKm,
    this.etaInMinutes,
    this.patientLocation,
    this.nurseCurrentLocation,
    this.isMapReady = false,
  });

  MapplsState copyWith({
    bool? isLoading,
    String? errorMessage,
    String? accessToken,
    List<MapplsPlace>? searchResults,
    MapplsPlace? selectedPlace,
    List<LatLng>? routePoints,
    double? distanceInKm,
    int? etaInMinutes,
    LatLng? patientLocation,
    LatLng? nurseCurrentLocation,
    bool? isMapReady,
  }) {
    return MapplsState(
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage ?? this.errorMessage,
      accessToken: accessToken ?? this.accessToken,
      searchResults: searchResults ?? this.searchResults,
      selectedPlace: selectedPlace ?? this.selectedPlace,
      routePoints: routePoints ?? this.routePoints,
      distanceInKm: distanceInKm ?? this.distanceInKm,
      etaInMinutes: etaInMinutes ?? this.etaInMinutes,
      patientLocation: patientLocation ?? this.patientLocation,
      nurseCurrentLocation: nurseCurrentLocation ?? this.nurseCurrentLocation,
      isMapReady: isMapReady ?? this.isMapReady,
    );
  }
}
