import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
// import 'package:mappls_gl/mappls_gl.dart' as mappls;
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment_address_model.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/mappls/provider/mappls_provider.dart';
import 'package:nurse_care/mappls/views/patient_address_map.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/navigate_map/provider/pharmacy_provider.dart';
import 'package:nurse_care/navigate_map/view/location_picker_screen.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';

class AddressSelectorSheet extends ConsumerWidget {
  final Function(AddressModel) onAddressSelected;

  const AddressSelectorSheet({super.key, required this.onAddressSelected});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final addressState = ref.watch(appointmentProvider);
    final userProfile = ref.watch(userdetailsProvider).updateUser;
    final isTamil = ref.watch(languageProvider);
    final initialladdress =
        addressState.patientAddress?.map((e) {
          if (e.isHomeAddress == true) {
            return AddressModel(
              id: e.id,
              label: e.label,
              fullAddress: e.fullAddress,
              lat: e.lat,
              lng: e.lng,
              isHomeAddress: e.isHomeAddress,
              patientName: e.patientName,
            );
          }
        }).first;
    // 1. Get saved addresses
    List<AddressModel> list =
        addressState.patientAddress
            ?.where((e) => e.isHomeAddress == false)
            .toList() ??
        [];

    // 2. Fallback: If list is empty, create one from Profile
    if (list.isEmpty && userProfile != null) {
      list = [
        // AddressModel(
        //   id: "profile_default",
        //   label: "Home (Profile)",
        //   fullAddress: userProfile.addressLine1 ?? "No address in profile",
        //   lat: userProfile.location?.latitude ?? 0.0,
        //   lng: userProfile.location?.longitude ?? 0.0,
        //   patientName: userProfile.name ?? "Me",
        // ),
      ];
    }

    return Container(
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  overflow: TextOverflow.ellipsis,
                  isTamil
                      ? "சேவை இருப்பிடத்தைத் தேர்ந்தெடுக்கவும்"
                      : "Select Service Location",
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
              Tooltip(
                message:
                    isTamil
                        ? "உங்கள் முகவரியை மாற்ற கிளிக் செய்யவும்"
                        : "click to swap your address",
                child: IconButton(
                  onPressed: () {
                    final addr = AddressModel(
                      id: initialladdress?.id ?? "",
                      label: "Home (Profile)",
                      fullAddress:
                          initialladdress?.fullAddress ??
                          "No address in profile",
                      lat: initialladdress?.lat ?? 0.0,
                      lng: initialladdress?.lng ?? 0.0,
                      patientName: initialladdress?.patientName ?? "Me",
                      isHomeAddress: initialladdress?.isHomeAddress ?? false,
                    );
                    onAddressSelected(addr);
                  },
                  icon: Icon(
                    Icons.replay_circle_filled,
                    color: ColorsTheme.themeColour,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),

          if (list.isEmpty)
            const Center(child: Text(""))
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: list.length,
                itemBuilder: (context, index) {
                  final addr = list[index];
                  final label = ref.watch(profileNameProvider(addr.label));
                  return ListTile(
                    leading: const Icon(Icons.home_outlined),
                    title: Text(isTamil ? label.value ?? "" : addr.label),
                    subtitle: Text(addr.fullAddress),
                    onTap: () => onAddressSelected(addr),
                  );
                },
              ),
            ),

          list.isEmpty ? SizedBox() : Divider(),

          // ADD NEW ADDRESS BUTTON (The "Grandma Home" trigger)
          ListTile(
            leading: Icon(
              Icons.add_location_alt_outlined,
              color: ColorsTheme.themeColour,
            ),
            title: Text(
              isTamil ? "புதிய இடத்தைச் சேர்க்கவும்" : "Add New Location",
              style: TextStyle(
                color: ColorsTheme.themeColour,
                fontWeight: FontWeight.bold,
              ),
            ),
            subtitle: Text(
              isTamil
                  ? "லேபிள் (எ.கா. பாட்டியின் வீடு)"
                  : "e.g., Grandma's Home, Office",
            ),
            onTap: () {
              // Trigger your search dialog here
              _showNewAddressDialog(context, ref, isTamil);
            },
          ),
        ],
      ),
    );
  }

  // This opens the dialog to enter a new name (like Grandma) and Address
  void _showNewAddressDialog(
    BuildContext context,
    WidgetRef ref,
    bool isTamil,
  ) {
    final TextEditingController labelController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    // ADD THIS: Controller for the address search
    final TextEditingController addressSearchController =
        TextEditingController();
    FocusNode namefocus = FocusNode();
    FocusNode lablefocus = FocusNode();
    FocusNode addressfocus = FocusNode();
    final _formKey = GlobalKey<FormState>();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder:
          (context) => Consumer(
            builder: (context, ref, child) {
              //  final isLoadingApp =
              //       ref.watch(appointmentProvider).isLoading ?? false;
              final isLoadingMap =
                  ref.watch(pharmacyMapProvider).isLoading ?? false;
              final totalLoading = isLoadingMap;
              return Stack(
                children: [
                  AlertDialog(
                    title: Text(
                      isTamil ? "இருப்பிட விவரங்கள்" : "Location Details",
                    ),
                    content: Form(
                      key: _formKey,
                      child: SingleChildScrollView(
                        // Added to prevent overflow
                        child: Column(
                          spacing: 20,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Entryfield(
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z0-9\s /]'),
                                ),
                              ],
                              initialFocusNode: lablefocus,
                              nextFocusNode: namefocus,
                              controller: labelController,
                              labelText:
                                  isTamil
                                      ? "லேபிள் (எ.கா. பாட்டியின் வீடு)"
                                      : "Label (e.g. Grandma's Home)",
                              validator:
                                  (v) =>
                                      (v == null || v.isEmpty)
                                          ? isTamil
                                              ? "இந்த பகுதியை நிரப்பவும்"
                                              : "Field required"
                                          : null,
                            ),
                            Entryfield(
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z0-9\s /]'),
                                ),
                              ],
                              initialFocusNode: namefocus,
                              nextFocusNode: addressfocus,
                              controller: nameController,
                              labelText:
                                  isTamil ? "பயனர் பெயர்" : "Patient Name",
                              validator:
                                  (v) =>
                                      (v == null || v.isEmpty)
                                          ? isTamil
                                              ? "இந்த பகுதியை நிரப்பவும்"
                                              : "Field required"
                                          : null,
                            ),
                            // ADD THIS: The search field for Nominatim
                            Entryfield(
                              inputFormatters: [
                                FilteringTextInputFormatter.allow(
                                  RegExp(r'[a-zA-Z0-9\s /]'),
                                ),
                              ],
                              initialFocusNode: addressfocus,
                              controller: addressSearchController,
                              labelText:
                                  isTamil
                                      ? "முகவரியைத் தேடுங்கள் (தெரு நகரம் பின்கோடு)"
                                      : "Search Address (Street, City, Pincode)",
                              hintText:
                                  isTamil
                                      ? "துல்லியத்திற்கு முழு முகவரியை உள்ளிடவும்"
                                      : "Enter full address for accuracy",
                              maxLines: 2,
                              validator:
                                  (v) =>
                                      (v == null || v.isEmpty)
                                          ? isTamil
                                              ? "இந்த பகுதியை நிரப்பவும்"
                                              : "Please enter an address"
                                          : null,
                            ),
                            Text(
                              isTamil
                                  ? " குறிப்பு: பின்கோடை உள்ளிடவும் மறக்காமல் உள்ளிடவும்"
                                  : "Note:please enter the pincode don't forget to enter",
                              style: TextStyle(
                                color: Colors.redAccent,
                                fontSize: 11.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: Text(isTamil ? "ரத்து செய்" : "Cancel"),
                      ),
                      ElevatedButton(
                        onPressed: () async {
                          if (!_formKey.currentState!.validate()) return;

                          // 1. Get approximate location from Nominatim
                          final searchResult = await ref
                              .read(pharmacyMapProvider.notifier)
                              .searchLocation(addressSearchController.text);

                          if (searchResult != null) {
                            // 2. Jump to the Map Picker Screen
                            final LatLng? exactLocation = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder:
                                    (context) => LocationPickerScreen(
                                      initialLocation: LatLng(
                                        searchResult['lat'],
                                        searchResult['lon'],
                                      ),
                                    ),
                              ),
                            );

                            if (exactLocation != null) {
                              // 3. Create the model with EXACT geopoint
                              final newAddr = AddressModel(
                                id:
                                    DateTime.now().millisecondsSinceEpoch
                                        .toString(),
                                label: labelController.text,
                                patientName: nameController.text,
                                fullAddress: searchResult['display_name'],
                                lat: exactLocation.latitude,
                                lng: exactLocation.longitude,
                                isHomeAddress: false,
                              );

                              await ref
                                  .read(appointmentProvider.notifier)
                                  .savePatientAddress(newAddr);

                              Navigator.pop(context);
                              onAddressSelected(newAddr);
                            }
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  isTamil
                                      ? 'இடம் கண்டுபிடிக்கவில்லை. மீண்டும் முயற்சிக்கவும்.'
                                      : 'No location found. '
                                          'Please try a different address.',
                                ),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        },
                        child: Text(
                          isTamil
                              ? "வரைபடத்தில் கண்டுபிடிக்கவும்"
                              : "Find on Map",
                          style: TextStyles.elevatedButtonTextStyle,
                        ),
                      ),
                    ],
                  ),
                  if (totalLoading)
                    Container(
                      color: Colors.white, // Slightly transparent white
                      child: Center(
                        child: AppLoader(animation: Media.locaionPingLoader),
                      ),
                    ),
                ],
              );
            },
          ),
    );
  }
}
