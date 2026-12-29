import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/navigate_map/model/pharmacy_model.dart';
import 'package:nurse_care/navigate_map/service/pharmacy_route_service.dart';

class PharmacyMapState {
  final bool? isLoading;
  final String error;
  final List<Pharmacy> pharmacy;
  final Map<String, dynamic>? searchedAddress;
  PharmacyMapState({
    this.error = '',
    this.isLoading,
    this.pharmacy = const [],
    this.searchedAddress,
  });
  PharmacyMapState copyWith({
    bool? isLoading,
    String? error,
    List<Pharmacy>? pharmacy,
    Map<String, dynamic>? searchedAddress,
  }) {
    return PharmacyMapState(
      isLoading: isLoading ?? this.isLoading,
      error: error ?? this.error,
      pharmacy: pharmacy ?? this.pharmacy,
      searchedAddress: searchedAddress ?? this.searchedAddress,
    );
  }
}

class PharmacyProvider extends StateNotifier<PharmacyMapState> {
  final NearbyPharmacyService _service;
  PharmacyProvider(this._service) : super(PharmacyMapState());

  Future<List<Pharmacy>> getNearByPharmacy(LatLng center, double radius) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      final data = await _service.fetchNearbyPharmacies(center, radius);
      state = state.copyWith(isLoading: false, error: null, pharmacy: data);
      return data;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      debugPrint("error occur on mapscreen service $e");
      return [];
    }
  }

  Future<Map<String, dynamic>?> searchLocation(String query) async {
    state = state.copyWith(isLoading: true, error: null);
    try {
      // Assuming searchAddress is moved to your NearbyPharmacyService
      final result = await _service.searchAddress(query);
      await Future.delayed(Duration(seconds: 3));
      state = state.copyWith(isLoading: false, searchedAddress: result);
      return result;
    } catch (e) {
      state = state.copyWith(isLoading: false, error: e.toString());
      return null;
    }
  }
}

final pharmacyMapProvider =
    StateNotifierProvider<PharmacyProvider, PharmacyMapState>((ref) {
      final _service = NearbyPharmacyService();
      return PharmacyProvider(_service);
    });
