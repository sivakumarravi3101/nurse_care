import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment_address_model.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/navigate_map/provider/pharmacy_provider.dart';
import 'package:nurse_care/navigate_map/view/location_picker_screen.dart';
import 'package:nurse_care/utils/core_utils.dart';

class AddressFormSheet extends ConsumerStatefulWidget {
  final AddressModel? existingAddress;

  const AddressFormSheet({super.key, this.existingAddress});

  @override
  ConsumerState<AddressFormSheet> createState() => _AddressFormSheetState();
}

class _AddressFormSheetState extends ConsumerState<AddressFormSheet> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _labelController;
  late TextEditingController _addressDisplayController;

  double? _selectedLat;
  double? _selectedLng;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.existingAddress?.patientName,
    );
    _labelController = TextEditingController(
      text: widget.existingAddress?.label,
    );
    _addressDisplayController = TextEditingController(
      text: widget.existingAddress?.fullAddress,
    );
    _selectedLat = widget.existingAddress?.lat;
    _selectedLng = widget.existingAddress?.lng;
  }

  Future<void> _handleLocationChange() async {
    final isTamil = ref.watch(languageProvider);
    // 1. Search (using current text or asking user for a new search)
    final searchResult = await ref
        .read(pharmacyMapProvider.notifier)
        .searchLocation(_addressDisplayController.text);
    debugPrint(" the value of the searchresult is $searchResult");
    if (searchResult != null && mounted) {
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
        setState(() {
          _selectedLat = exactLocation.latitude;
          _selectedLng = exactLocation.longitude;
          _addressDisplayController.text = searchResult['display_name'];
        });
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
  }

  void _saveData() async {
    if (!_formKey.currentState!.validate()) return;
    if (_selectedLat == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Please select a location on the map")),
      );
      return;
    }

    final data = AddressModel(
      id:
          widget.existingAddress?.id ??
          DateTime.now().millisecondsSinceEpoch.toString(),
      label: _labelController.text,
      patientName: _nameController.text,
      fullAddress: _addressDisplayController.text,
      lat: _selectedLat!,
      lng: _selectedLng!,
      isHomeAddress: false,
    );

    if (widget.existingAddress == null) {
      await ref.read(appointmentProvider.notifier).savePatientAddress(data);
    } else {
      // Logic fix: Call your update method here
      await ref.read(appointmentProvider.notifier).updatePatientAddress(data);
    }

    if (mounted) Navigator.pop(context);
  }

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

    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom, // Handles keyboard
        left: 20,
        right: 20,
        top: 20,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              widget.existingAddress == null
                  ? "Add New Location"
                  : "Edit Location",
              style: Theme.of(
                context,
              ).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(
                labelText: "Patient Name",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 15),
            TextFormField(
              controller: _labelController,
              decoration: InputDecoration(
                labelText: "Label (e.g., Home, Office)",
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // Modern Address Card
            InkWell(
              onTap: _handleLocationChange,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.withOpacity(0.05),
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.withOpacity(0.2)),
                ),
                child: Row(
                  children: [
                    const Icon(Icons.map_outlined, color: Colors.blue),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        _addressDisplayController.text.isEmpty
                            ? "Tap to select address"
                            : _addressDisplayController.text,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Colors.black87,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const Icon(
                      Icons.edit_location_alt,
                      size: 20,
                      color: Colors.blue,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 25),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _saveData,
              child: Text(
                widget.existingAddress == null
                    ? "Save Address"
                    : "Update Changes",
                style: TextStyles.elevatedButtonTextStyle,
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}

class ManageAddressesPage extends ConsumerStatefulWidget {
  const ManageAddressesPage({super.key});

  @override
  ConsumerState<ManageAddressesPage> createState() =>
      _ManageAddressesPageState();
}

class _ManageAddressesPageState extends ConsumerState<ManageAddressesPage> {
  @override
  void initState() {
    super.initState();
    Future.microtask(
      () => ref.read(appointmentProvider.notifier).getPatientAddress(),
    );
  }

  void _showNewAddressDialog(BuildContext context, WidgetRef ref) {
    final TextEditingController labelController = TextEditingController();
    final TextEditingController nameController = TextEditingController();
    // ADD THIS: Controller for the address search
    final TextEditingController addressSearchController =
        TextEditingController();
    FocusNode namefocus = FocusNode();
    FocusNode lablefocus = FocusNode();
    FocusNode addressfocus = FocusNode();

    final _formKey = GlobalKey<FormState>();
    final isLoadingApp = ref.watch(appointmentProvider).isLoading ?? false;
    final isLoading = ref.watch(pharmacyMapProvider).isLoading ?? false;
    final isTamil = ref.watch(languageProvider);
    if (isLoading || isLoadingApp)
      Scaffold(
        backgroundColor: Colors.white,
        body: SafeArea(
          child: Center(child: AppLoader(animation: Media.locaionPingLoader)),
        ),
      );
    else
      showDialog(
        context: context,
        barrierDismissible: false,
        builder:
            (context) => Consumer(
              builder: (context, ref, child) {
                final isLoadingApp =
                    ref.watch(appointmentProvider).isLoading ?? false;
                final isLoadingMap =
                    ref.watch(pharmacyMapProvider).isLoading ?? false;
                final totalLoading = isLoadingApp || isLoadingMap;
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
                              final LatLng? exactLocation =
                                  await Navigator.push(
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
                                // 3. NOW create the model with the EXACT geopoint
                                final newAddr = AddressModel(
                                  id:
                                      DateTime.now().millisecondsSinceEpoch
                                          .toString(),
                                  label: labelController.text,
                                  patientName: nameController.text,
                                  fullAddress: searchResult['display_name'],
                                  lat:
                                      exactLocation
                                          .latitude, // Precise 10.9909257
                                  lng:
                                      exactLocation
                                          .longitude, // Precise 79.828678
                                  isHomeAddress: false,
                                );

                                await ref
                                    .read(appointmentProvider.notifier)
                                    .savePatientAddress(newAddr);
                                Navigator.pop(context); // Close dialog
                                //onAddressSelected(newAddr);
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
                          child:
                              totalLoading
                                  ? SizedBox(
                                    height: 50,
                                    width: context.width,
                                    child: CoreUtils.buttonLoader(context),
                                  )
                                  : Text(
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

  @override
  Widget build(BuildContext context) {
    final addressState = ref.watch(appointmentProvider);
    final list = addressState.patientAddress ?? [];
    final mapState = ref.watch(pharmacyMapProvider);
    final isTamil = ref.watch(languageProvider);

    // Checking both loading states
    final bool isGlobalLoading =
        (addressState.isLoading ?? false) || (mapState.isLoading ?? false);

    return Scaffold(
      // backgroundColor: Colors.white,
      appBar: AppBar(
        titleSpacing: 24,
        title: Text(isTamil ? "சேமிக்கப்பட்ட இடங்கள்" : "Saved Locations"),
        elevation: 0,
        actionsPadding: EdgeInsets.symmetric(horizontal: 20),
        actions: [
          Tooltip(
            message:
                isTamil ? "புதிய இடத்தைச் சேர்க்கவும்" : "Add new location",
            child: IconButton(
              onPressed: () async {
                _showNewAddressDialog(context, ref);
              },
              icon: Icon(
                Icons.add_location_alt_rounded,
                color: ColorsTheme.themeColour,
              ),
            ),
          ),
        ],
      ),
      body:
          list.isEmpty
              ? Center(
                child: Text(
                  isTamil
                      ? "இதுவரை சேமிக்கப்பட்ட முகவரிகள் இல்லை."
                      : "No saved addresses yet.",
                ),
              )
              : ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: list.length,
                separatorBuilder:
                    (context, index) => const SizedBox(height: 12),
                itemBuilder: (context, index) {
                  final address = list[index];
                  final label = ref.watch(profileNameProvider(address.label));
                  final name = ref.watch(
                    profileNameProvider(address.patientName),
                  );
                  return Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(24),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withOpacity(0.03),
                          blurRadius: 20,
                          offset: const Offset(0, 10),
                        ),
                      ],
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                      leading: CircleAvatar(
                        backgroundColor: Colors.blue.shade50,
                        child: const Icon(
                          Icons.location_on,
                          color: Colors.blue,
                        ),
                      ),
                      title: Text(
                        isTamil ? label.value ?? "" : address.label,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isTamil ? name.value ?? "" : address.patientName,
                            style: TextStyle(color: Colors.grey.shade700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            address.fullAddress,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12,
                              color: Colors.grey.shade500,
                            ),
                          ),
                        ],
                      ),
                      onTap: () {
                        showModalBottomSheet(
                          isScrollControlled: true,
                          context: context,
                          shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(
                              top: Radius.circular(20),
                            ),
                          ),
                          builder:
                              (_) => AddressFormSheet(existingAddress: address),
                        );
                      },
                      trailing: IconButton(
                        icon: Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        onPressed: () => _confirmDelete(address.id, isTamil),
                      ),
                    ),
                  );
                },
              ),
    );
  }

  void _confirmDelete(String id, bool isTamil) {
    showDialog(
      context: context,
      builder:
          (context) => AlertDialog(
            title: Text(isTamil ? "முகவரியை நீக்கவா?" : "Delete Address?"),
            content: Text(
              isTamil
                  ? "சேமிக்கப்பட்ட இந்த இருப்பிடத்தை நிச்சயமாக அகற்ற விரும்புகிறீர்களா?"
                  : "Are you sure you want to remove this saved location?",
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text(isTamil ? "ரத்து செய்" : "Cancel"),
              ),
              ElevatedButton(
                // style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                onPressed: () {
                  ref
                      .read(appointmentProvider.notifier)
                      .deletePatientAddress(id);
                  Navigator.pop(context);
                },
                child: Text(
                  isTamil ? "நீக்கு" : "Delete",
                  style: TextStyles.elevatedButtonTextStyle,
                ),
              ),
            ],
          ),
    );
  }
}
