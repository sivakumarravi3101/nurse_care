// lib/mappls/providers/mappls_provider.dart

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/mappls/provider/mapples_state.dart';
import 'package:nurse_care/mappls/service/mappls_route_service.dart';
import 'package:nurse_care/mappls/service/mappls_search_service.dart';

// ✅ Service Providers
final mapplsSearchServiceProvider = Provider<MapplsSearchService>(
  (ref) => MapplsSearchService(),
);

final mapplsRouteServiceProvider = Provider<MapplsRouteService>(
  (ref) => MapplsRouteService(),
);

// ✅ Main Provider
final mapplsProvider = StateNotifierProvider<MapplsNotifier, MapplsState>(
  (ref) => MapplsNotifier(
    ref.read(mapplsSearchServiceProvider),
    ref.read(mapplsRouteServiceProvider),
  ),
);

class MapplsNotifier extends StateNotifier<MapplsState> {
  final MapplsSearchService _searchService;
  final MapplsRouteService _routeService;

  MapplsNotifier(this._searchService, this._routeService)
    : super(MapplsState());

  // ✅ Initialize - Get Access Token for tiles
  Future<void> initialize() async {
    state = state.copyWith(isLoading: true);
    try {
      final token = await _searchService.getAccessToken();
      state = state.copyWith(isLoading: false, accessToken: token);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ✅ Search Address
  Future<void> searchAddress(String query) async {
    if (query.isEmpty) {
      state = state.copyWith(searchResults: []);
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final results = await _searchService.searchAddress(query);
      state = state.copyWith(isLoading: false, searchResults: results);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ✅ Select Place
  void selectPlace(MapplsPlace place) {
    state = state.copyWith(
      selectedPlace: place,
      searchResults: [],
      patientLocation: LatLng(place.lat, place.lng),
    );
  }

  // ✅ Clear Search
  void clearSearch() {
    state = state.copyWith(searchResults: [], selectedPlace: null);
  }

  // ✅ Get Nurse Location
  Future<void> getNurseCurrentLocation() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      LocationPermission permission = await Geolocator.checkPermission();
      if (permission == LocationPermission.denied) {
        permission = await Geolocator.requestPermission();
      }
      if (permission == LocationPermission.deniedForever) {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Location permission permanently denied.',
        );
        return;
      }

      final position = await Geolocator.getCurrentPosition(
        desiredAccuracy: LocationAccuracy.high,
      );

      state = state.copyWith(
        isLoading: false,
        nurseCurrentLocation: LatLng(position.latitude, position.longitude),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ✅ Set Patient Location
  void setPatientLocation(LatLng location) {
    state = state.copyWith(patientLocation: location);
  }

  // ✅ Get Route
  Future<void> getRouteToPatient() async {
    if (state.nurseCurrentLocation == null || state.patientLocation == null) {
      state = state.copyWith(errorMessage: 'Could not get locations.');
      return;
    }
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final route = await _routeService.getRoute(
        nurseLocation: state.nurseCurrentLocation!,
        patientLocation: state.patientLocation!,
      );
      if (route != null) {
        state = state.copyWith(
          isLoading: false,
          routePoints: route.routePoints,
          distanceInKm: route.distanceInKm,
          etaInMinutes: route.etaInMinutes,
        );
      } else {
        state = state.copyWith(
          isLoading: false,
          errorMessage: 'Could not find route.',
        );
      }
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  // ✅ Map Ready
  void onMapReady() {
    state = state.copyWith(isMapReady: true);
  }

  // ✅ Reset
  void resetState() {
    state = MapplsState();
  }

  // ✅ Clear Error
  void clearError() {
    state = state.copyWith(errorMessage: null);
  }
}
