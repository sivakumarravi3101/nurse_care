// lib/mappls/views/patient_address_map.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/mapples_config.dart';
import 'package:nurse_care/mappls/provider/mapples_state.dart';
import 'package:nurse_care/mappls/provider/mappls_provider.dart';

class PatientAddressMap extends ConsumerStatefulWidget {
  final LatLng initialLocation;

  const PatientAddressMap({super.key, required this.initialLocation});
  static const String path = "/admin_home_page";
  @override
  ConsumerState<PatientAddressMap> createState() => _PatientAddressMapState();
}

class _PatientAddressMapState extends ConsumerState<PatientAddressMap> {
  // Map controller
  final MapController _mapController = MapController();

  // Currently pinned location
  late LatLng _pinnedLocation;

  // Search controller
  final TextEditingController _searchController = TextEditingController();

  // Search debounce timer
  bool _isSearching = false;

  @override
  void initState() {
    super.initState();
    _pinnedLocation = widget.initialLocation;

    // Initialize Mappls (get access token)
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(mapplsProvider.notifier).initialize();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ✅ When patient taps on map
  void _onMapTapped(TapPosition tapPosition, LatLng location) {
    setState(() {
      _pinnedLocation = location;
    });
  }

  // ✅ Search address
  Future<void> _onSearchChanged(String query) async {
    if (query.length < 3) return;
    if (_isSearching) return;

    _isSearching = true;
    await ref.read(mapplsProvider.notifier).searchAddress(query);
    _isSearching = false;
  }

  // ✅ When patient picks from search results
  void _onPlaceSelected(MapplsPlace place) {
    final location = LatLng(place.lat, place.lng);

    setState(() {
      _pinnedLocation = location;
      _searchController.text = place.placeName;
    });

    // Move map to selected place
    _mapController.move(location, 16.0);

    // Clear search results
    ref.read(mapplsProvider.notifier).clearSearch();
  }

  // ✅ Confirm pinned location
  void _confirmLocation() {
    Navigator.pop(context, _pinnedLocation);
  }

  // ✅ Get tile URL
  String _getTileUrl(String? accessToken) {
    if (accessToken != null && accessToken.isNotEmpty) {
      // ✅ With Bearer Token in URL
      return 'https://apis.mappls.com/advancedmaps/v1'
          '/${MapplsConfig.mapSdkKey}/maptile/gl/gray'
          '/{z}/{x}/{y}.png'
          '?access_token=$accessToken';
    }
    return MapplsConfig.osmTileUrl;
  }

  @override
  Widget build(BuildContext context) {
    final mapplsState = ref.watch(mapplsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Pin Your Location'),
        centerTitle: true,
        actions: [
          TextButton(
            onPressed: _confirmLocation,
            child: const Text(
              'Confirm',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),

      body: Stack(
        children: [
          // ─────────────────────────────────
          // ✅ 1. flutter_map with Mappls Tiles
          // ─────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialLocation,
              initialZoom: 15.0,
              onTap: _onMapTapped,
            ),
            children: [
              // ✅ Mappls Map Tiles
              TileLayer(
                urlTemplate: _getTileUrl(mapplsState.accessToken),
                userAgentPackageName: 'com.example.nurse_care',
                maxZoom: 18,
              ),

              // ✅ Patient Pin Marker
              MarkerLayer(
                markers: [
                  Marker(
                    point: _pinnedLocation,
                    width: 50,
                    height: 50,
                    child: Icon(
                      Icons.location_pin,
                      color: Colors.red,
                      size: 50,
                    ),
                  ),
                ],
              ),
            ],
          ),

          // ─────────────────────────────────
          // ✅ 2. Search Bar on Top of Map
          // ─────────────────────────────────
          Positioned(
            top: 10,
            left: 10,
            right: 10,
            child: Column(
              children: [
                // Search Input
                Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black26,
                        blurRadius: 6,
                        offset: Offset(0, 2),
                      ),
                    ],
                  ),
                  child: TextField(
                    controller: _searchController,
                    onChanged: _onSearchChanged,
                    decoration: InputDecoration(
                      hintText: 'Search address...',
                      prefixIcon: Icon(Icons.search),
                      suffixIcon:
                          _searchController.text.isNotEmpty
                              ? IconButton(
                                icon: Icon(Icons.clear),
                                onPressed: () {
                                  _searchController.clear();
                                  ref
                                      .read(mapplsProvider.notifier)
                                      .clearSearch();
                                },
                              )
                              : null,
                      border: InputBorder.none,
                      contentPadding: EdgeInsets.symmetric(
                        horizontal: 15,
                        vertical: 15,
                      ),
                    ),
                  ),
                ),

                // ─────────────────────────────
                // ✅ Search Results Dropdown
                // ─────────────────────────────
                if (mapplsState.searchResults.isNotEmpty)
                  Container(
                    margin: EdgeInsets.only(top: 5),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black26,
                          blurRadius: 6,
                          offset: Offset(0, 2),
                        ),
                      ],
                    ),
                    constraints: BoxConstraints(maxHeight: 200),
                    child: ListView.separated(
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: mapplsState.searchResults.length,
                      separatorBuilder: (_, __) => Divider(height: 1),
                      itemBuilder: (context, index) {
                        final place = mapplsState.searchResults[index];
                        return ListTile(
                          leading: Icon(Icons.location_on, color: Colors.red),
                          title: Text(
                            place.placeName,
                            style: TextStyle(fontWeight: FontWeight.w600),
                          ),
                          subtitle: Text(
                            place.placeAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                          onTap: () => _onPlaceSelected(place),
                        );
                      },
                    ),
                  ),

                // ─────────────────────────────
                // ✅ Loading Indicator
                // ─────────────────────────────
                if (mapplsState.isLoading)
                  Container(
                    margin: EdgeInsets.only(top: 5),
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                        SizedBox(width: 10),
                        Text('Searching...'),
                      ],
                    ),
                  ),
              ],
            ),
          ),

          // ─────────────────────────────────
          // ✅ 3. Bottom Confirm Card
          // ─────────────────────────────────
          Positioned(
            bottom: 20,
            left: 10,
            right: 10,
            child: Container(
              padding: EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2),
                  ),
                ],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Info Text
                  Row(
                    children: [
                      Icon(Icons.info_outline, size: 16, color: Colors.grey),
                      SizedBox(width: 5),
                      Text(
                        'Tap on map to move pin',
                        style: TextStyle(color: Colors.grey, fontSize: 12),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),

                  // Coordinates
                  Text(
                    'Lat: ${_pinnedLocation.latitude.toStringAsFixed(6)}'
                    '  Lng: ${_pinnedLocation.longitude.toStringAsFixed(6)}',
                    style: TextStyle(fontSize: 12, color: Colors.black54),
                  ),
                  SizedBox(height: 10),

                  // Confirm Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: _confirmLocation,
                      icon: Icon(Icons.check_circle),
                      label: Text(
                        'Confirm This Location',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
