import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:latlong2/latlong.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment_address_model.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/extension/gender_extension.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart'; // Ensure this is imported
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/view/address_sheet.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/navigate_map/provider/pharmacy_provider.dart';
import 'package:nurse_care/navigate_map/view/location_picker_screen.dart';
import 'package:nurse_care/profile/enums/gender_enum.dart';
import 'package:nurse_care/profile/enums/selected_edit_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/profile/screen/saved_patient_address.dart';
import 'package:nurse_care/utils/core_utils.dart';

class Address {
  String street;
  String city;
  String state;
  String country;
  String pincode;
  Address({
    required this.street,
    required this.city,
    required this.state,
    required this.country,
    required this.pincode,
  });
}

class UserForm extends ConsumerStatefulWidget {
  final AppUser? userDetails;
  final SelectedEditEnum? edit;

  static const String path = '/user_form';

  const UserForm({super.key, this.userDetails, this.edit});

  @override
  ConsumerState<UserForm> createState() => _SettingScreenState();
}

class _SettingScreenState extends ConsumerState<UserForm> {
  Gender? selectedGender;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _bloodGroupController = TextEditingController();
  final TextEditingController _addressController = TextEditingController();
  final TextEditingController _stateController = TextEditingController();
  final TextEditingController _pincodeController = TextEditingController();
  final TextEditingController _cityController = TextEditingController();
  final TextEditingController _countryController = TextEditingController();
  final TextEditingController _emergencyContactName = TextEditingController();
  final TextEditingController _emergencyContact = TextEditingController();
  bool locationLoading = false;
  DateTime? selectedStartDate;
  bool fakeloading = false;
  String titleName = '';
  @override
  void initState() {
    final gender = GenderValue.fromValue(widget.userDetails?.gender ?? 0);
    super.initState();
    final isTamil = ref.read(languageProvider);
    // if (isTamil) {
    //   return pageBasedConversion(
    //     widget.edit ?? SelectedEditEnum.personalDetails,
    //     widget.userDetails ?? AppUser(),
    //     gender,
    //   );
    // }
    Future.microtask(() async {
      await ref.read(appointmentProvider.notifier).getPatientAddress();
    });
    _nameController.text = widget.userDetails?.name ?? '';
    _bloodGroupController.text = widget.userDetails?.bloodGroup ?? '';
    _emailController.text = widget.userDetails?.email ?? '';
    _phoneController.text = widget.userDetails?.phone ?? "";
    _ageController.text = widget.userDetails?.age ?? '';
    selectedGender = gender;
    selectedStartDate = widget.userDetails?.dob;
    _addressController.text = widget.userDetails?.addressLine1 ?? '';
    _cityController.text = widget.userDetails?.city ?? '';
    _stateController.text = widget.userDetails?.state ?? '';
    _countryController.text = widget.userDetails?.country ?? '';
    _emergencyContact.text = widget.userDetails?.emergencyContactPhone ?? "";
    _emergencyContactName.text = widget.userDetails?.emergencyContactName ?? "";
    _pincodeController.text = widget.userDetails?.pincode ?? "";
  }

  convertEtoT(String value) {
    final asyncName = ref.read(profileNameProvider(value));
    return asyncName.value ?? "";
  }

  pageBasedConversion(SelectedEditEnum page, AppUser user, Gender gender) {
    if (SelectedEditEnum.emergencyContact == page) {
      final crisisContact = user.emergencyContactName ?? "";
      final data = convertEtoT(crisisContact);
      _emergencyContact.text = widget.userDetails?.emergencyContactPhone ?? "";
      _emergencyContactName.text = data;
      titleName = 'பெயரரை';
      return;
    } else if (SelectedEditEnum.personalDetails == page) {
      final value = user.name.toString();

      final data = convertEtoT(value);
      _nameController.text = data;
      _bloodGroupController.text = widget.userDetails?.bloodGroup ?? '';
      _emailController.text = widget.userDetails?.email ?? '';
      _phoneController.text = widget.userDetails?.phone ?? "";
      _ageController.text = widget.userDetails?.age ?? '';
      selectedGender = gender;
      selectedStartDate = widget.userDetails?.dob;
      titleName = 'பெயரரை';
      return;
    } else if (SelectedEditEnum.personalAddress == page) {
      final address = convertEtoT(user.addressLine1 ?? "");
      final city = convertEtoT(user.city ?? "");
      final state = convertEtoT(user.state ?? "");
      final country = convertEtoT(user.country ?? "");
      _addressController.text = address ?? '';
      _cityController.text = city ?? '';
      _stateController.text = state ?? '';
      _countryController.text = country;
      _pincodeController.text = widget.userDetails?.pincode ?? "";
      titleName = 'முகவரியை';
      return;
    } else {
      return;
    }
  }

  void _showNewAddressDialog(
    BuildContext context,
    WidgetRef ref,
    String name,
    Address address,
  ) {
    final TextEditingController labelController = TextEditingController(
      text: 'myhouse',
    );
    final TextEditingController nameController = TextEditingController(
      text: name,
    );
    // ADD THIS: Controller for the address search
    final TextEditingController addressSearchController = TextEditingController(
      text:
          '${address.street} ${address.city} ${address.state} ${address.pincode} ${address.country}',
    );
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
                                readOnly: true,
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
                                readOnly: true,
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
                        // TextButton(
                        //   onPressed: () => Navigator.pop(context),
                        //   child: Text(isTamil ? "ரத்து செய்" : "Cancel"),
                        // ),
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
                                  isHomeAddress: true,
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
    final isLoading = ref.watch(userdetailsProvider).isLoading ?? false;
    final isTamil = ref.watch(languageProvider);
    final addressDetail = ref.watch(appointmentProvider).patientAddress;
    // Determine title based on section
    String getTitle() {
      switch (widget.edit) {
        case SelectedEditEnum.personalDetails:
          return isTamil ? "தனிப்பட்ட விவரங்கள்" : "Personal Details";
        case SelectedEditEnum.emergencyContact:
          return isTamil ? "அவசர தொடர்பு" : "Emergency Contact";
        case SelectedEditEnum.personalAddress:
          return isTamil ? "முகவரி விவரங்கள்" : "Address Details";
        default:
          return isTamil ? "சுயவிவரத்தைத் திருத்து" : "Edit Profile";
      }
    }

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF), // Matches Profile background
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leadingWidth: 70,
        leading: Padding(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          child: GestureDetector(
            onTap: () => context.pop(),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 10,
                  ),
                ],
              ),
              child: const Icon(
                Icons.arrow_back_ios_new,
                color: Colors.black,
                size: 18,
              ),
            ),
          ),
        ),
        title: Text(
          getTitle(),
          style: const TextStyle(
            color: Color(0xFF2D3142),
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      isTamil
                          ? Text(
                            "குறிப்பு: ${titleName} ஆங்கிலத்தில் மட்டும் உள்ளிடவும். \n(உங்கள் தாய்மொழியில் தட்டச்சு செய்ய முடியாது)",
                            style: TextStyle(
                              fontSize: 13,
                              color: Colors.redAccent,
                            ),
                          )
                          : SizedBox(),
                      // --- Instruction Banner ---
                      Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: ColorsTheme.themeColour.withOpacity(0.05),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: ColorsTheme.themeColour.withOpacity(0.1),
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              Icons.info_outline,
                              color: ColorsTheme.themeColour,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Text(
                                isTamil
                                    ? "உங்கள் சுகாதார சுயவிவரத்தை தற்போதைய நிலையில் வைத்திருக்க, கீழே உள்ள தகவலைப் புதுப்பிக்கவும்."
                                    : "Update your information below to keep your health profile current.",
                                style: TextStyle(
                                  fontSize: 13,
                                  color: Colors.blueGrey,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 25),

                      // --- The Form Section ---
                      Container(
                        padding: const EdgeInsets.all(20),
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
                        child: _buildEditSection(widget.edit, isTamil),
                      ),
                    ],
                  ),
                ),
              ),

              // --- Save Button at the Bottom ---
              Padding(
                padding: const EdgeInsets.all(20.0),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorsTheme.themeColour,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(18),
                      ),
                      elevation: 0,
                    ),
                    onPressed:
                        isLoading || locationLoading
                            ? null
                            : () async {
                              if (!_formKey.currentState!.validate()) {
                                return;
                              }

                              final appUser = AppUser(
                                createdAt: DateTime.now(),
                                name: _nameController.text.trim(),
                                email: _emailController.text.trim(),
                                phone: _phoneController.text.trim(),
                                gender: selectedGender?.value,
                                dob: selectedStartDate,
                                bloodGroup: _bloodGroupController.text.trim(),
                                addressLine1: _addressController.text.trim(),
                                state: _stateController.text.trim(),
                                pincode: _pincodeController.text.trim(),
                                city: _cityController.text.trim(),
                                country: _countryController.text.trim(),
                                age: _ageController.text.trim(),
                                emergencyContactName:
                                    _emergencyContactName.text.trim(),
                                emergencyContactPhone:
                                    _emergencyContact.text.trim(),
                                isProfileDone: true,
                                role: widget.userDetails?.role,
                                profileImageUrl:
                                    widget.userDetails?.profileImageUrl,
                                location:
                                    widget.userDetails?.location ??
                                    GeoPoint(10, 11),
                              );

                              await ref
                                  .read(userdetailsProvider.notifier)
                                  .updateUserDetails(appUser);

                              setState(() {
                                locationLoading = true;
                              });
                              await LocationService.updateUserLocation();
                              setState(() {
                                locationLoading = false;
                              });
                              CoreUtils.showtoast(
                                context,
                                isTamil
                                    ? "சுயவிவரம் வெற்றிகரமாக புதுப்பிக்கப்பட்டது"
                                    : 'Profile Updated Successfully',
                                Colors.green,
                              );
                              final addressData = Address(
                                street: _addressController.text.trim(),
                                city: _cityController.text.trim(),
                                state: _stateController.text.trim(),
                                country: _countryController.text.trim(),
                                pincode: _pincodeController.text.trim(),
                              );
                              final isAddressSet =
                                  addressDetail?.any(
                                    (add) => add.isHomeAddress == true,
                                  ) ??
                                  false;
                              if (widget.edit ==
                                      SelectedEditEnum.personalAddress &&
                                  !isAddressSet) {
                                return _showNewAddressDialog(
                                  context,
                                  ref,
                                  _nameController.text,
                                  addressData,
                                );
                              } else {
                                context.pop();
                              }
                            },
                    child:
                        isLoading || locationLoading
                            ? CoreUtils.buttonLoader(context)
                            : Text(
                              isTamil
                                  ? "மாற்றங்களைச் சேமிக்கவும்"
                                  : 'Save Changes',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEditSection(SelectedEditEnum? edit, bool isTamil) {
    // Shared spacing between fields
    const double fieldGap = 16.0;

    switch (edit) {
      case SelectedEditEnum.personalDetails:
        return Column(
          children: [
            _fieldLabel(isTamil ? 'முழுப் பெயர்' : "Full Name"),
            Entryfield(hintText: 'e.g. John Doe', controller: _nameController),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? 'மின்னஞ்சல் முகவரி' : "Email Address"),
            Entryfield(
              hintText: 'john@example.com',
              controller: _emailController,
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? 'இரத்தக் குழு' : "Blood Group"),
            Entryfield(hintText: 'e.g. O+', controller: _bloodGroupController),
            const SizedBox(height: fieldGap),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel(isTamil ? "வயது" : "Age"),
                      Entryfield(hintText: '25', controller: _ageController),
                    ],
                  ),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _fieldLabel(isTamil ? 'பாலினம்' : "Gender"),
                      CategoryList(
                        isTamil: isTamil,
                        value: selectedGender,
                        hintText: 'Select',
                        fieldImage: Media.genderIcon,
                        data: Gender.values,
                        onChanged:
                            (value) => setState(() => selectedGender = value),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? 'பிறந்த தேதி' : "Date of Birth"),
            Calender(
              radius: 12,
              startDate: DateTime(1900),
              endDate: DateTime.now(),
              onDateSelected:
                  (date) => setState(() => selectedStartDate = date),
              selectedDate: selectedStartDate,
            ),
          ],
        );

      case SelectedEditEnum.emergencyContact:
        return Column(
          children: [
            _fieldLabel(isTamil ? 'தொடர்பு பெயர்' : "Contact Name"),
            Entryfield(
              hintText:
                  isTamil
                      ? 'முதன்மை அவசர தொடர்பு'
                      : 'Primary emergency contact',
              controller: _emergencyContactName,
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return isTamil
                      ? 'தயவுசெய்து இந்த புலங்களை நிரப்பவும்'
                      : "please fill this fields";
                }
              },
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? 'தொலைபேசி எண்' : "Phone Number"),
            Entryfield(
              hintText: '1234567890',
              controller: _emergencyContact,
              keyBoardtype: TextInputType.phone,
              inputFormatters: [LengthLimitingTextInputFormatter(10)],
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return isTamil
                      ? 'தயவுசெய்து இந்த புலங்களை நிரப்பவும்'
                      : "please fill this fields";
                }
                if (value.isNotEmpty && value.length < 10) {
                  return isTamil
                      ? "சரியான ஃபோன் எண்ணை உள்ளிடவும்\n(குறைந்தது அந்த எண்ணின் மதிப்பு 10 இலக்கமாக இருக்க வேண்டும்)"
                      : "enter a valid phone number\n(atleast the number should be value of 10digits)";
                }
              },
            ),
          ],
        );

      case SelectedEditEnum.personalAddress:
        return Column(
          children: [
            _fieldLabel(isTamil ? "தெரு முகவரி" : "Street Address"),
            Entryfield(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s /]')),
              ],
              hintText: isTamil ? "வீடு முகவரி" : 'House/Street',
              controller: _addressController,
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return "please fill this fields";
                }

                return null;
              },
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? "நகரம்" : "City"),
            Entryfield(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
              ],
              hintText: isTamil ? "நகரம்" : 'City',
              controller: _cityController,
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return isTamil
                      ? 'தயவுசெய்து இந்த புலங்களை நிரப்பவும்'
                      : "please fill this fields";
                }
              },
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? "மாநிலம்" : "State / Province"),
            Entryfield(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
              ],
              hintText: isTamil ? "மாநிலம்" : 'State',
              controller: _stateController,
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return isTamil
                      ? 'தயவுசெய்து இந்த புலங்களை நிரப்பவும்'
                      : "please fill this fields";
                }
              },
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? "பின்கோடு" : "Pincode / Postalcode"),
            Entryfield(
              keyBoardtype: TextInputType.phone,
              inputFormatters: [],
              hintText: isTamil ? "பின்கோடு" : 'pincode',
              controller: _pincodeController,
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return isTamil
                      ? 'தயவுசெய்து இந்த புலங்களை நிரப்பவும்'
                      : "please fill this fields";
                }
              },
            ),
            const SizedBox(height: fieldGap),
            _fieldLabel(isTamil ? "நாடு" : "Country"),
            Entryfield(
              inputFormatters: [
                FilteringTextInputFormatter.allow(RegExp(r'[a-zA-Z0-9\s]')),
              ],
              hintText: isTamil ? "நாடு" : 'Country',
              controller: _countryController,
              validator: (p0) {
                final value = p0 ?? "";
                if (value.isEmpty) {
                  return isTamil
                      ? 'தயவுசெய்து இந்த புலங்களை நிரப்பவும்'
                      : "please fill this fields";
                }
              },
            ),
          ],
        );

      default:
        return const SizedBox.shrink();
    }
  }

  // Small helper for consistent field labels
  Widget _fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, left: 4),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          label,
          style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.blueGrey,
          ),
        ),
      ),
    );
  }
}
