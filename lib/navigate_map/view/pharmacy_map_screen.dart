import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/navigate_map/model/pharmacy_model.dart';
import 'package:nurse_care/navigate_map/provider/pharmacy_provider.dart';
import 'package:nurse_care/navigate_map/service/pharmacy_route_service.dart';
import 'package:nurse_care/navigate_map/view/route_map_screen.dart';
import 'package:nurse_care/utils/core_utils.dart';

class PharmacyMapScreen extends ConsumerStatefulWidget {
  final LatLng nursePos;
  final double radius;
  static const String path = "/pharmacy_map";
  const PharmacyMapScreen({
    super.key,
    required this.nursePos,
    this.radius = 20000,
  });

  @override
  ConsumerState<PharmacyMapScreen> createState() => _PharmacyMapScreenState();
}

class _PharmacyMapScreenState extends ConsumerState<PharmacyMapScreen> {
  final MapController mapController = MapController();

  LatLng? currentPos;
  List<Pharmacy> pharmacies = [];
  bool loading = true;
  String? kmRadius;
  @override
  void initState() {
    super.initState();
    currentPos = widget.nursePos;
    Future.microtask(() async {
      await loadRealPharmacies();
    });
  }

  Future<void> loadRealPharmacies() async {
    try {
      pharmacies = await ref
          .read(pharmacyMapProvider.notifier)
          .getNearByPharmacy(widget.nursePos, widget.radius);
    } catch (e) {
      debugPrint("Pharmacy fetch error: $e");
    }

    if (mounted) {
      setState(() => loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isLoading = ref.watch(pharmacyMapProvider).isLoading ?? false;
    final state = ref.watch(pharmacyMapProvider);

    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text("Nearby Pharmacies"),
            actions: [
              InkWell(
                onTap:
                    isLoading
                        ? null
                        : () async {
                          final value = await CoreUtils.showStringInputDialog(
                            context: context,
                            title: "Enter the Km Radius",
                            hintText: "Pls Enter the Km value",
                            onSave: (value) {
                              kmRadius = value;
                            },
                          );
                          if (value == null || value.isEmpty) {
                            return;
                          }
                          if (value.isNotEmpty || value != null) {
                            final data =
                                await LocationService.getCurrentPosition();
                            await ref
                                .read(pharmacyMapProvider.notifier)
                                .getNearByPharmacy(
                                  LatLng(
                                    data?.latitude ?? 0.0,
                                    data?.longitude ?? 0.0,
                                  ),
                                  double.tryParse(value.toString()) ?? 5000,
                                );
                          }
                        },
                child: Padding(
                  padding: const EdgeInsets.only(right: 12),
                  child: Row(
                    children: [
                      Text("Radius"),
                      Icon(Icons.radar_sharp, color: ColorsTheme.themeColour),
                    ],
                  ),
                ),
              ),
            ],
          ),

          body:
              state.pharmacy.isEmpty
                  ? Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(
                        child: Text(
                          "\t\t\t\t\t\t\t\tNo Pharamcay found \nPlease apply filter for more range.\n\t\t\t\t\t\t\t\t\t\tAbove Click radius",
                          style: TextStyles.commonHeading,
                        ),
                      ),
                    ],
                  )
                  : isLoading
                  ? Center(
                    child: SizedBox(
                      width: context.width,
                      height: 30,
                      child: CoreUtils.buttonLoader(context),
                    ),
                  )
                  : Stack(
                    children: [
                      FlutterMap(
                        mapController: mapController,
                        options: MapOptions(
                          center: currentPos,
                          zoom: 14,
                          interactiveFlags:
                              InteractiveFlag.all & ~InteractiveFlag.rotate,
                        ),
                        children: [
                          TileLayer(
                            urlTemplate:
                                "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                            userAgentPackageName: 'com.example.nurse_care',
                          ),

                          /// 🔵 Nurse Marker
                          MarkerLayer(
                            markers: [
                              Marker(
                                point: currentPos!,
                                width: 50,
                                height: 50,
                                child: const Icon(
                                  Icons.person_pin_circle,
                                  color: Colors.green,
                                  size: 42,
                                ),
                              ),
                            ],
                          ),

                          /// 🔴 Pharmacy Markers
                          MarkerLayer(
                            markers:
                                pharmacies.map((p) {
                                  return Marker(
                                    point: p.location,
                                    width: 60,
                                    height: 60,
                                    child: GestureDetector(
                                      onTap: () {
                                        showPharmacyDetails(p, AppUser());
                                      },
                                      child: const Icon(
                                        Icons.local_pharmacy,
                                        color: Colors.red,
                                        size: 42,
                                      ),
                                    ),
                                  );
                                }).toList(),
                          ),
                        ],
                      ),
                      Align(
                        alignment: Alignment.topLeft,
                        child: Container(
                          margin: EdgeInsets.symmetric(
                            vertical: 12,
                            horizontal: 12,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.6),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(width: 0.4, color: Colors.grey),
                          ),

                          height: 60,
                          width: context.width * 0.3,
                          child: Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text("Total Count:"),
                                Text("${pharmacies.length}"),
                              ],
                            ),
                          ),
                        ),
                      ),
                      if (loading)
                        Container(
                          color: Colors.white, // Slightly transparent white
                          child: Center(
                            child: AppLoader(
                              animation: Media.locaionPingLoader,
                            ),
                          ),
                        ),
                    ],
                  ),
        ),
      ],
    );
  }

  void showPharmacyDetails(Pharmacy pharmacy, AppUser user) {
    final Distance _distance = const Distance();
    final meters = _distance.as(
      LengthUnit.Meter,
      currentPos!,
      pharmacy.location,
    );

    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (_) => Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  pharmacy.name,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  meters < 1000
                      ? "Distance: ${meters.toStringAsFixed(0)} m"
                      : "Distance: ${(meters / 1000).toStringAsFixed(2)} km",
                  style: const TextStyle(fontSize: 15),
                ),
                const SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () {
                    context.push(
                      RouteMapScreen.path,
                      extra: {
                        "nursePos": currentPos,
                        "patientPos": pharmacy.location,
                        "user": user,
                      },
                    );
                  },
                  child: const Text(
                    "Navigate",
                    style: TextStyles.elevatedButtonTextStyle,
                  ),
                ),
              ],
            ),
          ),
    );
  }
}
