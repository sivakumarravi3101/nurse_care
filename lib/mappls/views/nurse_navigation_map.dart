// lib/mappls/views/nurse_navigation_map.dart

import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/mapples_config.dart';
import 'package:nurse_care/mappls/provider/mappls_provider.dart';

class NurseNavigationMap extends ConsumerStatefulWidget {
  final LatLng patientLocation;
  final String patientName;
  final String patientAddress;

  const NurseNavigationMap({
    super.key,
    required this.patientLocation,
    required this.patientName,
    required this.patientAddress,
  });

  @override
  ConsumerState<NurseNavigationMap> createState() => _NurseNavigationMapState();
}

class _NurseNavigationMapState extends ConsumerState<NurseNavigationMap> {
  // Map controller
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      // ✅ Initialize to get access token
      await ref.read(mapplsProvider.notifier).initialize();

      // ✅ Set patient location
      ref
          .read(mapplsProvider.notifier)
          .setPatientLocation(widget.patientLocation);

      // ✅ Get nurse current location
      await ref.read(mapplsProvider.notifier).getNurseCurrentLocation();
    });
  }

  // ✅ Get Route Button
  Future<void> _getRoute() async {
    await ref.read(mapplsProvider.notifier).getRouteToPatient();

    // After route is fetched fit map
    final mapplsState = ref.read(mapplsProvider);
    if (mapplsState.routePoints.isNotEmpty) {
      _fitMapToRoute(mapplsState.routePoints);
    }
  }

  // ✅ Fit Map to Show Full Route
  void _fitMapToRoute(List<LatLng> routePoints) {
    if (routePoints.isEmpty) return;

    double minLat = routePoints
        .map((p) => p.latitude)
        .reduce((a, b) => a < b ? a : b);
    double maxLat = routePoints
        .map((p) => p.latitude)
        .reduce((a, b) => a > b ? a : b);
    double minLng = routePoints
        .map((p) => p.longitude)
        .reduce((a, b) => a < b ? a : b);
    double maxLng = routePoints
        .map((p) => p.longitude)
        .reduce((a, b) => a > b ? a : b);

    _mapController.fitCamera(
      CameraFit.bounds(
        bounds: LatLngBounds(LatLng(minLat, minLng), LatLng(maxLat, maxLng)),
        padding: EdgeInsets.fromLTRB(50, 100, 50, 250),
      ),
    );
  }

  // ✅ Get Tile URL
  String _getTileUrl(String? accessToken) {
    if (accessToken != null && accessToken.isNotEmpty) {
      return 'https://apis.mappls.com/advancedmaps/v1'
          '/${MapplsConfig.mapSdkKey}/maptile/gl/gray'
          '/{z}/{x}/{y}.png';
    }
    return MapplsConfig.osmTileUrl;
  }

  @override
  Widget build(BuildContext context) {
    final mapplsState = ref.watch(mapplsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text('Navigate to ${widget.patientName}'),
        centerTitle: true,
      ),

      body: Stack(
        children: [
          // ─────────────────────────────────
          // ✅ 1. flutter_map with Mappls Tiles
          // ─────────────────────────────────
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.patientLocation,
              initialZoom: 13.0,
            ),
            children: [
              // ✅ Mappls Map Tiles
              TileLayer(
                urlTemplate: _getTileUrl(mapplsState.accessToken),
                userAgentPackageName: 'com.example.nurse_care',
                maxZoom: 18,
              ),

              // ✅ Route Polyline
              // (Shows after Get Route is pressed)
              if (mapplsState.routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: mapplsState.routePoints,
                      strokeWidth: 5.0,
                      color: Colors.blue.shade700,
                    ),
                  ],
                ),

              // ✅ Markers Layer
              MarkerLayer(
                markers: [
                  // Patient Marker (Red)
                  Marker(
                    point: widget.patientLocation,
                    width: 60,
                    height: 60,
                    child: Column(
                      children: [
                        Icon(Icons.location_pin, color: Colors.red, size: 40),
                        Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.red,
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            widget.patientName,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8,
                              fontWeight: FontWeight.bold,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // Nurse Marker (Blue)
                  // Shows after location is fetched
                  if (mapplsState.nurseCurrentLocation != null)
                    Marker(
                      point: mapplsState.nurseCurrentLocation!,
                      width: 60,
                      height: 60,
                      child: Column(
                        children: [
                          Icon(Icons.navigation, color: Colors.blue, size: 40),
                          Container(
                            padding: EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.blue,
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              'You',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 8,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ],
          ),

          // ─────────────────────────────────
          // ✅ 2. Loading Overlay
          // ─────────────────────────────────
          if (mapplsState.isLoading)
            Container(
              color: Colors.black26,
              child: Center(
                child: Container(
                  padding: EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 10),
                      Text('Please wait...'),
                    ],
                  ),
                ),
              ),
            ),

          // ─────────────────────────────────
          // ✅ 3. Error Message
          // ─────────────────────────────────
          if (mapplsState.errorMessage != null)
            Positioned(
              top: 10,
              left: 10,
              right: 10,
              child: Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.red),
                ),
                child: Row(
                  children: [
                    Icon(Icons.error, color: Colors.red),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        mapplsState.errorMessage!,
                        style: TextStyle(color: Colors.red),
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.close),
                      onPressed:
                          () => ref.read(mapplsProvider.notifier).clearError(),
                    ),
                  ],
                ),
              ),
            ),

          // ─────────────────────────────────
          // ✅ 4. Bottom Info Card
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ✅ Patient Info
                  Row(
                    children: [
                      Icon(
                        Icons.person_pin_circle,
                        color: Colors.red,
                        size: 30,
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              widget.patientName,
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              widget.patientAddress,
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),

                  // ✅ Distance & ETA
                  if (mapplsState.distanceInKm != null &&
                      mapplsState.etaInMinutes != null) ...[
                    SizedBox(height: 12),
                    Divider(height: 1),
                    SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        // Distance
                        Column(
                          children: [
                            Icon(Icons.straighten, color: Colors.blue),
                            SizedBox(height: 4),
                            Text(
                              '${mapplsState.distanceInKm!.toStringAsFixed(1)} km',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'Distance',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),

                        // Divider
                        Container(
                          height: 40,
                          width: 1,
                          color: Colors.grey.shade300,
                        ),

                        // ETA
                        Column(
                          children: [
                            Icon(Icons.access_time, color: Colors.green),
                            SizedBox(height: 4),
                            Text(
                              '${mapplsState.etaInMinutes} mins',
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            Text(
                              'ETA',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ],

                  SizedBox(height: 12),

                  // ✅ Get Route Button
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: mapplsState.isLoading ? null : _getRoute,
                      icon: Icon(Icons.directions),
                      label: Text(
                        mapplsState.routePoints.isEmpty
                            ? 'Get Route'
                            : 'Refresh Route',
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
