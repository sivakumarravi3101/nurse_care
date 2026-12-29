import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:location/location.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/navigate_map/service/route_service.dart';

class RouteMapScreen extends StatefulWidget {
  final LatLng nursePos;
  final LatLng patientPos;
  final AppUser? user;
  const RouteMapScreen({
    super.key,
    required this.nursePos,
    required this.patientPos,
    this.user,
  });

  static const String path = "/map_route";

  @override
  _RouteMapScreenState createState() => _RouteMapScreenState();
}

class _RouteMapScreenState extends State<RouteMapScreen> {
  final MapController mapController = MapController();
  bool loading = false;
  List<LatLng> routePoints = [];
  List<String> instructions = [];
  LatLng? lastPosition;
  double totalMovedMeters = 0;
  bool hasStartedMoving = false;

  LatLng? currentNursePos;
  LatLng? lastNursePos;

  StreamSubscription<LocationData>? locationSub;
  Timer? smoothTimer;

  bool followMyLocation = true;
  bool arrivalShown = false;

  double distanceToPatient = 0.0;
  final Distance distance = const Distance();

  @override
  void initState() {
    super.initState();
    currentNursePos = widget.nursePos;
    getRoutePoints();
    startLiveLocation();
    print(
      "the patient gepoint ${widget.patientPos.latitude}-${widget.patientPos.longitude} and nurse location ${currentNursePos?.latitude}-${currentNursePos?.longitude}",
    );
  }

  @override
  void dispose() {
    smoothTimer?.cancel();
    locationSub?.cancel();
    super.dispose();
  }

  // ================================================================
  // 🔵 FETCH ROUTE + INSTRUCTIONS
  // ================================================================
  Future<void> getRoutePoints() async {
    setState(() {
      loading = true;
    });
    final data = await RouteService.getRouteRaw(
      startLat: widget.nursePos.latitude,
      startLng: widget.nursePos.longitude,
      endLat: widget.patientPos.latitude,
      endLng: widget.patientPos.longitude,
    );

    final points = RouteService.parseCoordinates(data);
    final dirs = RouteService.parseInstructions(data);

    if (!mounted) return;

    setState(() {
      routePoints = points;
      instructions = dirs;
      loading = false;
    });

    // Fit camera after map loads
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) fitCameraToRoute();
    });
  }

  // ================================================================
  // 🔵 AUTO FIT CAMERA TO SHOW FULL ROUTE
  // ================================================================
  void fitCameraToRoute() {
    if (routePoints.isEmpty) return;

    // 1. Check if the route is effectively a single point
    // (Either only one point exists, or the start and end are identical)
    bool isSinglePoint =
        routePoints.length == 1 ||
        (routePoints.first.latitude == routePoints.last.latitude &&
            routePoints.first.longitude == routePoints.last.longitude);

    if (isSinglePoint) {
      // Just center the map on that one spot
      mapController.move(routePoints.first, 15.0);
      return; // Exit the function here so it doesn't try to calculate bounds
    }

    // 2. If points are different, proceed with your bounds logic
    final bounds = LatLngBounds(routePoints.first, routePoints.last);

    for (var p in routePoints) {
      bounds.extend(p);
    }

    // 3. Use your fitCamera safely
    mapController.fitCamera(
      CameraFit.bounds(bounds: bounds, padding: const EdgeInsets.all(80)),
    );
  }

  // ================================================================
  // 🔵 LIVE LOCATION
  // ================================================================
  void startLiveLocation() async {
    Location location = Location();

    if (!await location.serviceEnabled()) {
      await location.requestService();
    }

    if (await location.hasPermission() == PermissionStatus.denied) {
      await location.requestPermission();
    }

    locationSub = location.onLocationChanged.listen((loc) {
      if (!mounted) return;

      LatLng newPos = LatLng(loc.latitude!, loc.longitude!);

      // movement tracking
      if (lastPosition != null) {
        final moved = distance.as(LengthUnit.Meter, lastPosition!, newPos);

        if (moved > 2) {
          // ignore GPS noise
          totalMovedMeters += moved;
          hasStartedMoving = true;
        }
      }

      lastPosition = newPos;

      // smooth animation
      lastNursePos ??= newPos;
      animateMarker(lastNursePos!, newPos);
      lastNursePos = newPos;

      // distance in METERS (IMPORTANT)
      distanceToPatient = distance.as(
        LengthUnit.Meter,
        newPos,
        widget.patientPos,
      );

      // ARRIVAL CHECK — FINAL & SAFE
      if (hasStartedMoving &&
          totalMovedMeters > 20 && // nurse must have moved
          distanceToPatient <= 10 && // arrived within 10 meters
          !arrivalShown) {
        showArrivalPopup();
      }

      if (followMyLocation) {
        mapController.move(newPos, mapController.camera.zoom);
      }

      updateNextInstruction();

      if (followMyLocation) {
        mapController.move(newPos, mapController.camera.zoom);
      }
    });
  }

  // ================================================================
  // 🔵 SMOOTH MARKER ANIMATION
  // ================================================================
  void animateMarker(LatLng from, LatLng to) {
    const frames = 30;
    const durationMs = 300;

    int currentFrame = 0;

    smoothTimer?.cancel();
    smoothTimer = Timer.periodic(Duration(milliseconds: durationMs ~/ frames), (
      timer,
    ) {
      if (!mounted) {
        timer.cancel();
        return;
      }

      double t = currentFrame / frames;

      setState(() {
        currentNursePos = LatLng(
          from.latitude + (to.latitude - from.latitude) * t,
          from.longitude + (to.longitude - from.longitude) * t,
        );
      });

      currentFrame++;
      if (currentFrame > frames) timer.cancel();
    });
  }

  // ================================================================
  // 🔵 TURN BY TURN UPDATING
  // ================================================================
  void updateNextInstruction() {
    if (instructions.length <= 1) return;

    if (distanceToPatient < 0.15) {
      setState(() {
        instructions.removeAt(0);
      });
    }
  }

  // ================================================================
  // 🔵 ARRIVAL POPUP
  // ================================================================
  void showArrivalPopup() {
    if (arrivalShown || !mounted) return;

    arrivalShown = true;

    showDialog(
      context: context,
      builder:
          (_) => AlertDialog(
            title: const Text("Arrived"),
            content: const Text("You have reached the patient’s location."),
            actions: [
              TextButton(
                onPressed: () {
                  if (mounted) Navigator.pop(context);
                  locationSub?.cancel();
                },
                child: const Text("OK"),
              ),
            ],
          ),
    );
  }

  // ================================================================
  // 🔵 UI
  // ================================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Navigate to ${widget.user?.name ?? "Medical"}"),
        actions: [
          IconButton(
            icon: Icon(
              followMyLocation
                  ? Icons.location_searching
                  : Icons.location_disabled,
            ),
            onPressed: () {
              setState(() {
                followMyLocation = !followMyLocation;
              });
            },
          ),
        ],
      ),

      body: Stack(
        children: [
          FlutterMap(
            mapController: mapController,
            options: MapOptions(
              center: currentNursePos,
              zoom: 15,
              interactiveFlags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
            children: [
              TileLayer(
                subdomains: const ['a', 'b', 'c', 'd'],
                retinaMode: RetinaMode.isHighDensity(context),
                urlTemplate:
                    'https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}',
                maxZoom: 19,
                userAgentPackageName: 'com.example.nurse_care',
              ),
              Opacity(
                opacity: 0.45,
                child: TileLayer(
                  urlTemplate: "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                  userAgentPackageName: 'com.example.nurse_care',
                ),
              ),

              // ROUTE LINE
              if (routePoints.isNotEmpty)
                PolylineLayer(
                  polylines: [
                    Polyline(
                      points: routePoints,
                      strokeWidth: 5,
                      color: Colors.blue,
                    ),
                  ],
                ),

              // MARKERS
              MarkerLayer(
                markers: [
                  Marker(
                    point: currentNursePos ?? widget.nursePos,
                    width: 80,
                    height: 80,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 0.4, color: Colors.grey),
                      ),
                      child: Column(
                        children: [
                          Text("You", style: TextStyles.profiledetails),
                          const Icon(
                            Icons.person_pin_circle,
                            color: Colors.green,
                            size: 42,
                          ),
                        ],
                      ),
                    ),
                  ),
                  Marker(
                    point: widget.patientPos,
                    width: 80,
                    height: 80,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(width: 0.4, color: Colors.grey),
                      ),
                      child: Column(
                        children: [
                          Text("Place", style: TextStyles.profiledetails),
                          const Icon(
                            Icons.location_pin,
                            color: Colors.red,
                            size: 45,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),

          // DISTANCE BOX
          Positioned(
            top: 20,
            left: 15,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    blurRadius: 6,
                    color: Colors.black.withOpacity(0.2),
                  ),
                ],
              ),
              child: Text(
                "Distance: ${(distanceToPatient / 1000).toStringAsFixed(2)} km",
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),

          // TURN BY TURN PANEL
          Positioned(
            bottom: 10,
            left: 10,
            right: 10,
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                boxShadow: [BoxShadow(blurRadius: 8, color: Colors.black26)],
              ),
              child: Text(
                instructions.isEmpty
                    ? "Loading directions..."
                    : instructions.first,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
          if (loading)
            Container(
              color: Colors.white, // Slightly transparent white
              child: Center(
                child: AppLoader(animation: Media.locaionPingLoader),
              ),
            ),
        ],
      ),
    );
  }
}
