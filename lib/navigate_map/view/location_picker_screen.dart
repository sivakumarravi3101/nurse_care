import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/navigate_map/provider/pharmacy_provider.dart';

class LocationPickerScreen extends ConsumerStatefulWidget {
  final LatLng initialLocation;

  const LocationPickerScreen({super.key, required this.initialLocation});

  @override
  ConsumerState<LocationPickerScreen> createState() =>
      _LocationPickerScreenState();
}

class _LocationPickerScreenState extends ConsumerState<LocationPickerScreen> {
  late LatLng _currentCenter;
  final MapController _mapController = MapController();

  @override
  void initState() {
    super.initState();
    _currentCenter = widget.initialLocation;
  }

  @override
  @override
  Widget build(BuildContext context) {
    final isLoadingApp = ref.watch(appointmentProvider).isLoading ?? false;
    final isLoading = ref.watch(pharmacyMapProvider).isLoading ?? false;
    if (isLoading || isLoadingApp)
      return Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(child: AppLoader(animation: Media.locaionPingLoader)),
        ),
      );
    return Scaffold(
      appBar: AppBar(title: const Text("Move Pin to Exact House")),
      body: Stack(
        children: [
          FlutterMap(
            mapController: _mapController,
            options: MapOptions(
              initialCenter: widget.initialLocation,
              initialZoom: 16,
              maxZoom: 19, // Keep it at 19 to match Esri's limit
              onPositionChanged: (position, hasGesture) {
                _currentCenter = position.center ?? LatLng(0, 0);
              },
            ),
            children: [
              // 1. Bottom Layer: Satellite Imagery
              TileLayer(
                subdomains: const ['a', 'b', 'c', 'd'],
                retinaMode: RetinaMode.isHighDensity(context),
                urlTemplate:
                    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                maxZoom: 19,
                userAgentPackageName: 'com.example.nurse_care',
              ),

              // 2. Top Layer: Standard OpenStreetMap (The road lines & labels)
              Opacity(
                opacity: 0.45,
                child: TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.nurse_care',
                  maxZoom: 19,
                  //  tileDisplay: const TileDisplay.fadeIn(startOpacity: 0.5),
                  // Adjust opacity so user can see roofs through the map
                  // opacity: 0.5,
                ),
              ),
            ],
          ),

          // The rest of your Stack (Icon, Button) stays the same
          const Center(
            child: Padding(
              padding: EdgeInsets.only(bottom: 35),
              child: Icon(Icons.location_on, color: Colors.red, size: 50),
            ),
          ),

          Positioned(
            bottom: 20,
            left: 20,
            right: 20,
            child: ElevatedButton(
              onPressed: () => Navigator.pop(context, _currentCenter),
              child: const Text(
                "Confirm This Location",
                style: TextStyles.elevatedButtonTextStyle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
