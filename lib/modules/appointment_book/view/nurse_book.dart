import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/model/appointment_address_model.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/fcm_v1_service.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/helper/review_remainder_notification.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/view/address_sheet.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/modules/constant/document_sharing_accept_model.dart';
import 'package:nurse_care/modules/constant/priority.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';
import 'package:nurse_care/utils/core_utils.dart';

class NurseBooking extends ConsumerStatefulWidget {
  final Appointment? data;
  final String? name;
  final CareType? extra;
  const NurseBooking({super.key, this.data, this.name, this.extra});
  static const String path = "/nurse_book";
  @override
  ConsumerState<NurseBooking> createState() => _NurseBookingState();
}

class _NurseBookingState extends ConsumerState<NurseBooking> {
  DateTime? selectedStartDate;
  DateTime? selectedEndDate;
  TimeOfDay? selectTime;
  TimeOfDay? selectTimeEnd;
  String typeOfCare = '';
  CareType? initialSelectedType;
  bool? iAgree = false;
  String? nurseName;
  String? token;
  String selectedPriority = Priority.Standard.name;
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final _formKey = GlobalKey<FormState>();
  final TextEditingController problemDescriptionCtrl = TextEditingController();
  bool showConsentDetails = false; // Toggle for PageView visibility
  AddressModel? selectedAddress;
  AddressModel? initialladdress;
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(userdetailsProvider.notifier).getUserAdminInfo();
      await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
      await ref.read(appointmentProvider.notifier).getPatientAddress();
      final user = ref.read(userdetailsProvider).updateUser;
      debugPrint("initial address ${initialladdress?.lat}");
      final addressData = ref.read(appointmentProvider).patientAddress ?? [];
      initialladdress = addressData.firstWhere(
        (e) => e.isHomeAddress == true,
        orElse:
            () => AddressModel(
              id: '',
              label: "",
              // Combining your specific fields
              fullAddress: "",

              lat: 0.0,
              lng: 0.0,
              patientName: "",
              isHomeAddress: false,
            ),
      );
      setState(() {
        if (user != null) {
          selectedAddress = initialladdress;
          // AddressModel(
          //   id: initialladdress?.id ?? '',
          //   label: initialladdress?.label ?? "",
          //   // Combining your specific fields
          //   fullAddress: initialladdress?.fullAddress ?? "",

          //   lat: initialladdress?.lat ?? 0.0,
          //   lng: initialladdress?.lng ?? 0.0,
          //   patientName: initialladdress?.patientName ?? "",
          //   isHomeAddress: initialladdress?.isHomeAddress ?? false,
          // );
        }
        initialSelectedType = widget.extra;
        typeOfCare = initialSelectedType?.title ?? '';
      });
    });
    getfcmToken();
    nurseName = widget.data?.patientId ?? "";
    debugPrint("selected address ${selectedAddress}");
  }

  Future<void> getfcmToken() async {
    final tkn = await FirebaseMessaging.instance.getToken();
    token = tkn;
  }

  void _showAddressSelector() {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder:
          (context) => AddressSelectorSheet(
            // This is the widget we discussed earlier
            onAddressSelected: (address) {
              setState(() => selectedAddress = address);
              Navigator.pop(context);
            },
          ),
    );
  }

  final PageController _pageController = PageController();
  int currentPage = 0;
  @override
  Widget build(BuildContext context) {
    final patientId = _auth.currentUser!.uid;
    final userState = ref.watch(userdetailsProvider);
    final isLoading = ref.watch(appointmentProvider).isLoading ?? false;
    final isTamil = ref.watch(languageProvider);
    final userLoading = userState.isLoading ?? false;
    final AdminInfo = userState.admin;
    final appointmentState = ref.watch(appointmentProvider);
    // initialladdress =
    //     appointmentState.patientAddress
    //         ?.map((e) {
    //           if (e.isHomeAddress == true) {
    //             return AddressModel(
    //               id: e.id,
    //               label: e.label,
    //               fullAddress: e.fullAddress,
    //               lat: e.lat,
    //               lng: e.lng,
    //               isHomeAddress: e.isHomeAddress,
    //               patientName: e.patientName,
    //             );
    //           }
    //         })
    //         .toList()
    //         .first;
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,

        title: Text(
          isTamil ? "சந்திப்பை  உருவாக்க" : "Book Appointment",
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        centerTitle: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // 1. Nurse Info Header
                      // _buildNurseCard(userState.updateUser?.name ?? ""),
                      _buildAddressSelectionCard(isTamil),
                      const SizedBox(height: 24),

                      // 2. Schedule Section
                      _sectionLabel(
                        isTamil: isTamil,
                        isTamil
                            ? "அட்டவணையைத் தேர்ந்தெடுக்கவும்"
                            : "Select Schedule",
                      ),
                      const SizedBox(height: 12),
                      _buildSchedulePicker(
                        label:
                            isTamil
                                ? "தொடக்க தேதி & நேரம்"
                                : "Start Date & Time",
                        date: selectedStartDate,
                        time: selectTime,
                        onDateTap: _handleStartDateChanged,
                        onTimeTap: _handleStartTimeChanged,
                      ),
                      // _buildSchedulePicker(
                      //   label:
                      //       isTamil
                      //           ? "தொடக்க தேதி & நேரம்"
                      //           : "Start Date & Time",
                      //   date: selectedStartDate,
                      //   time: selectTime,
                      //   onDateTap:
                      //       (date) => setState(() => selectedStartDate = date),
                      //   onTimeTap: (time) => setState(() => selectTime = time),
                      // ),
                      const SizedBox(height: 16),
                      _buildSchedulePicker(
                        label:
                            isTamil ? "முடிவு தேதி & நேரம்" : "End Date & Time",
                        date: selectedEndDate,
                        time: selectTimeEnd,
                        onDateTap: _handleEndDateChanged,
                        onTimeTap: _handleEndTimeChanged,
                      ),

                      // _buildSchedulePicker(
                      //   label:

                      //   date: selectedEndDate,
                      //   time: selectTimeEnd,
                      //   onDateTap:
                      //       (date) => setState(() => selectedEndDate = date),
                      //   onTimeTap:
                      //       (time) => setState(() {
                      //         final pickTime = selectTime ?? TimeOfDay.now();
                      //         if (pickTime <= time!) {
                      //           return CoreUtils.showtoast(
                      //             context,
                      //             "select end time is wrong please change that ",
                      //             Colors.red,
                      //           );
                      //         }
                      //         selectTimeEnd = time;
                      //       }),
                      // ),
                      const SizedBox(height: 24),

                      // 3. Care Category
                      _sectionLabel(
                        isTamil ? "பராமரிப்பு வகை" : "Category of Care",
                      ),
                      const SizedBox(height: 12),
                      CategoryList(
                        isTamil: isTamil,
                        hintText: "What type of care is needed?",
                        data: careType,
                        validator:
                            (p0) =>
                                (p0?.title == null || p0!.title!.isEmpty)
                                    ? "Selection required"
                                    : null,
                        prefixIcon: Icon(
                          Icons.medical_services_outlined,
                          color: ColorsTheme.themeColour,
                        ),
                        isPrefix: false,
                        value: initialSelectedType,
                        onChanged: (value) {
                          setState(() {
                            initialSelectedType = value;
                            typeOfCare = value.title ?? "";
                          });
                          debugPrint("the value of the caretype is $value");
                        },
                      ),

                      const SizedBox(height: 24),

                      // 4. Description
                      _sectionLabel(
                        isTamil ? "பிரச்சனை விளக்கம்" : "Problem Description",
                      ),
                      const SizedBox(height: 12),
                      Entryfield(
                        maxLines: 4,
                        controller: problemDescriptionCtrl,
                        hintText:
                            isTamil
                                ? "நோயாளியின் நிலை அல்லது குறிப்பிட்ட தேவைகளை விவரிக்கவும்"
                                : "Describe the patient's condition or specific needs...",
                      ),

                      const SizedBox(height: 24),

                      // 5. Priority
                      _buildPrioritySelection(isTamil),
                      const SizedBox(height: 30),
                      _buildConsentToggle(isTamil),

                      // 6. CONDITIONAL PAGEVIEW (only shows if toggled)
                      if (showConsentDetails) ...[
                        const SizedBox(height: 10),
                        _buildPageViewTerms(isTamil),
                      ],
                      SizedBox(height: 20),
                    ],
                  ),
                ),
              ),
            ),

            // 6. Bottom Action Bar
            _buildBottomBar(
              patientId,
              userState,
              isLoading,
              userLoading,
              isTamil,
              AdminInfo,
            ),
          ],
        ),
      ),
    );
  }

  // --- UI Components ---
  Widget _buildPageViewTerms(bool isTamil) {
    return Container(
      height: 350, // Reduced height for better fit
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          const BoxShadow(
            color: Colors.black12,
            blurRadius: 4,
            spreadRadius: 1,
          ),
        ],
      ),
      child: Stack(
        children: [
          PageView.builder(
            controller: _pageController,
            itemCount: content.length,
            onPageChanged: (i) => setState(() => currentPage = i),
            itemBuilder: (context, index) {
              final item = content[index];
              final label = ref.watch(profileNameProvider(item.heading ?? ""));
              return Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isTamil ? label.value ?? "" : item.heading ?? "",
                      style: TextStyles.profiledetails,
                    ),
                    const SizedBox(height: 10),
                    Expanded(
                      child: SingleChildScrollView(
                        child: _buildBulletPoints(
                          item.subContent ?? [],
                          isTamil,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          // Navigation arrows
          Positioned(
            left: 0,
            bottom: 10,
            child: IconButton(
              icon: const Icon(Icons.chevron_left),
              onPressed:
                  () => _pageController.previousPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  ),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 10,
            child: IconButton(
              icon: const Icon(Icons.chevron_right),
              onPressed:
                  () => _pageController.nextPage(
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildConsentToggle(bool isTamil) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: iAgree! ? Colors.green.withOpacity(0.05) : Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(
          color: iAgree! ? Colors.green.withOpacity(0.2) : Colors.grey.shade300,
        ),
      ),
      child: Row(
        children: [
          Checkbox(
            value: iAgree,
            activeColor: Colors.green,
            onChanged: (v) => setState(() => iAgree = v ?? false),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isTamil
                      ? "மருத்துவ ஆவணங்களைப் பகிர்தல்"
                      : "Share Medical Documents",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                GestureDetector(
                  onTap:
                      () => setState(
                        () => showConsentDetails = !showConsentDetails,
                      ),
                  child: Text(
                    showConsentDetails
                        ? isTamil
                            ? "விவரங்களை மறை"
                            : "Hide Details"
                        : isTamil
                        ? "தரவுக் கொள்கையைப் பார்க"
                        : "View Data Policy",
                    style: TextStyle(
                      color: ColorsTheme.themeColour,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAddressSelectionCard(bool isTamil) {
    final label = ref.watch(
      profileNameProvider(selectedAddress?.patientName ?? ""),
    );
    return GestureDetector(
      onTap: _showAddressSelector,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: ColorsTheme.themeColour.withOpacity(0.2)),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: ColorsTheme.themeColour.withOpacity(0.1),
              child: Icon(Icons.location_on, color: ColorsTheme.themeColour),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    selectedAddress != null
                        ? isTamil
                            ? label.value ?? ""
                            : "Care for: ${selectedAddress!.patientName}"
                        : "Who needs care?",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  isTamil
                      ? SizedBox()
                      : Text(
                        selectedAddress?.fullAddress ?? "Tap to select address",
                        style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                ],
              ),
            ),
            const Icon(Icons.keyboard_arrow_down, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildBulletPoints(List<DocumentContent> items, bool isTamil) {
    return Column(
      spacing: 10,
      crossAxisAlignment: CrossAxisAlignment.start,
      children:
          items.map((item) {
            final contents = ref.watch(
              profileNameProvider(item.subContent ?? ""),
            );
            return Padding(
              padding: const EdgeInsets.only(left: 8.0, bottom: 4.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '• ',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Expanded(
                    child: Text(
                      isTamil ? contents.value ?? "" : item.subContent ?? "",
                      style: const TextStyle(
                        fontSize: 13,
                        color: Colors.black54,
                      ),
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
    );
  }

  Widget _sectionLabel(String text, {bool isTamil = false}) {
    return Text(
      text,
      style: TextStyle(
        fontSize: isTamil ? 12 : 16,
        fontWeight: FontWeight.bold,
        color: Color(0xFF2D3142),
      ),
    );
  }

  //need to change this into textformfield to fill the patient name
  Widget _buildNurseCard(String name) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: ColorsTheme.themeColour.withOpacity(0.05),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: ColorsTheme.themeColour.withOpacity(0.1)),
      ),
      child: Row(
        children: [
          CircleAvatar(
            backgroundColor: ColorsTheme.themeColour.withOpacity(0.2),
            child: Icon(Icons.person, color: ColorsTheme.themeColour),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "Booking from:",
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
              Text(
                name ?? "Healthcare Professional",
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                  color: Colors.black,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  DateTime _combineDateAndTime(DateTime date, TimeOfDay time) {
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  bool _handleStartTimeChanged(TimeOfDay? picked) {
    if (picked == null || selectedStartDate == null) return false;

    final now = DateTime.now();
    final selectedStart = _combineDateAndTime(selectedStartDate!, picked);

    // if start date is today, time must not be in past
    if (_isSameDay(selectedStartDate!, now) && selectedStart.isBefore(now)) {
      CoreUtils.showtoast(
        context,
        "Start time cannot be earlier than current time",
        Colors.red,
      );
      return false;
    }

    // if end already selected, ensure start < end
    if (selectedEndDate != null && selectTimeEnd != null) {
      final selectedEnd = _combineDateAndTime(selectedEndDate!, selectTimeEnd!);

      if (!selectedStart.isBefore(selectedEnd)) {
        CoreUtils.showtoast(
          context,
          "Start time must be before end time",
          Colors.red,
        );
        return false;
      }
    }

    setState(() {
      selectTime = picked;
    });
    return true;
  }

  void _handleEndTimeChanged(TimeOfDay? picked) {
    if (picked == null || selectedEndDate == null) return;

    final now = DateTime.now();
    final selectedEnd = _combineDateAndTime(selectedEndDate!, picked);

    // if end date is today, time must not be in past
    if (_isSameDay(selectedEndDate!, now) && selectedEnd.isBefore(now)) {
      CoreUtils.showtoast(
        context,
        "End time cannot be earlier than current time",
        Colors.red,
      );
      return;
    }

    // if start already selected, ensure end > start
    if (selectedStartDate != null && selectTime != null) {
      final selectedStart = _combineDateAndTime(
        selectedStartDate!,
        selectTime!,
      );

      if (!selectedEnd.isAfter(selectedStart)) {
        CoreUtils.showtoast(
          context,
          "End time must be later than start time",
          Colors.red,
        );
        return;
      }
    }

    setState(() {
      selectTimeEnd = picked;
    });
  }

  void _handleStartDateChanged(DateTime? picked) {
    if (picked == null) return;

    setState(() {
      selectedStartDate = picked;
    });

    // if already selected start time becomes invalid for today, clear it
    if (selectTime != null) {
      final startDateTime = _combineDateAndTime(
        selectedStartDate!,
        selectTime!,
      );

      if (_isSameDay(selectedStartDate!, DateTime.now()) &&
          startDateTime.isBefore(DateTime.now())) {
        setState(() {
          selectTime = null;
        });
      }
    }

    // if end is before start, clear end
    if (selectedEndDate != null &&
        selectedEndDate!.isBefore(selectedStartDate!)) {
      setState(() {
        selectedEndDate = null;
        selectTimeEnd = null;
      });
    }
  }

  void _handleEndDateChanged(DateTime? picked) {
    if (picked == null) return;

    if (selectedStartDate != null && picked.isBefore(selectedStartDate!)) {
      CoreUtils.showtoast(
        context,
        "End date cannot be before start date",
        Colors.red,
      );
      return;
    }

    setState(() {
      selectedEndDate = picked;
    });

    if (selectTimeEnd != null) {
      final endDateTime = _combineDateAndTime(selectedEndDate!, selectTimeEnd!);

      if (_isSameDay(selectedEndDate!, DateTime.now()) &&
          endDateTime.isBefore(DateTime.now())) {
        setState(() {
          selectTimeEnd = null;
        });
      }
    }
  }

  Widget _buildSchedulePicker({
    required String label,
    required DateTime? date,
    required TimeOfDay? time,
    required Function(DateTime?) onDateTap,
    required Function(TimeOfDay?) onTimeTap,
  }) {
    final today = DateTime.now();
    final normalizedToday = DateTime(today.year, today.month, today.day);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.03), blurRadius: 10),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: Colors.blueGrey,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                flex: 3,
                child: Calender(
                  isNotShownDate:
                      true, //add here for to hide the date initally null
                  height: 50,
                  radius: 12,
                  startDate: normalizedToday,
                  endDate: DateTime(2040),
                  onDateSelected: onDateTap,
                  selectedDate: date,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 2,
                child: BookTimePicker(
                  time: time ?? TimeOfDay.now(),
                  selectedTime: onTimeTap,
                  selectTime: time,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPrioritySelection(bool isTamil) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _sectionLabel(
          isTamil
              ? "இந்த வருகை எவ்வளவு அவசரமானது?"
              : "How urgent is this visit?",
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,

          children:
              Priority.values.map((priority) {
                bool isSelected = selectedPriority == priority.name;
                Color activeColor;
                if (priority.name == Priority.Urgent.name)
                  activeColor = Colors.red;
                // else if (priority.name == Priority.Fast.name)
                //   activeColor = Colors.orange;
                else
                  activeColor = ColorsTheme.themeColour;

                return GestureDetector(
                  onTap: () => setState(() => selectedPriority = priority.name),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 40,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? activeColor : Colors.white,
                      borderRadius: BorderRadius.circular(15),
                      border: Border.all(
                        color: isSelected ? activeColor : Colors.grey.shade300,
                      ),
                      boxShadow:
                          isSelected
                              ? [
                                BoxShadow(
                                  color: activeColor.withOpacity(0.3),
                                  blurRadius: 8,
                                ),
                              ]
                              : [],
                    ),
                    child: Text(
                      isTamil ? priority.name.ptoTamil() : priority.name,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black54,
                        fontWeight: FontWeight.bold,
                        fontSize: isTamil ? 12 : null,
                      ),
                    ),
                  ),
                );
              }).toList(),
        ),
      ],
    );
  }

  Widget _buildBottomBar(
    String patientId,
    UserState userState,
    bool isLoading,
    bool userLoading,
    bool isTamil,
    AppUser? admin,
  ) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.3),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -5),
          ),
        ],
      ),
      child: SizedBox(
        width: double.infinity,
        height: 56,
        child: ElevatedButton(
          // style: ElevatedButton.styleFrom(
          //   backgroundColor: ColorsTheme.themeColour,
          //   shape: RoundedRectangleBorder(
          //     borderRadius: BorderRadius.circular(18),
          //   ),
          //   elevation: 0,
          // ),
          onPressed:
              isLoading || userLoading
                  ? null
                  : () async {
                    debugPrint(
                      "the value of the priority of care book app $selectedPriority",
                    );
                    if (!_formKey.currentState!.validate()) {
                      return CoreUtils.showtoast(
                        context,
                        "Please fill required fields",
                        Colors.red,
                      );
                    }
                    if (selectedStartDate == null || selectedEndDate == null) {
                      return CoreUtils.showtoast(
                        context,
                        "Please select the dates mannually",
                        Colors.red,
                      );
                    }
                    final result =
                        await ref
                            .read(authProvider.notifier)
                            .isUserCompleteInfo();
                    if (result == false) {
                      context.go(ProfilePage.path);
                      DashboardProvider.instance.changeIndex(2);
                      return CoreUtils.showtoast(
                        context,
                        isTamil
                            ? "உங்கள் சுயவிவரத் தகவலைப் பூர்த்தி செய்யவும்"
                            : "Please complete your profile info",
                        Colors.red,
                      );
                    }
                    final now = DateTime.now();
                    DateTime combinedDateTime = DateTime(
                      selectedStartDate?.year ?? now.year,
                      selectedStartDate?.month ?? now.month,
                      selectedStartDate?.day ?? now.day,
                      selectTime?.hour ?? now.hour,
                      selectTime?.minute ?? now.minute,
                    );
                    DateTime combinedDateTimeEnd = DateTime(
                      selectedEndDate?.year ?? now.year,
                      selectedEndDate?.month ?? now.month,
                      selectedEndDate?.day ?? now.day,
                      selectTimeEnd?.hour ?? now.hour,
                      selectTimeEnd?.minute ?? now.minute,
                    );
                    final location = await LocationService.getCurrentPosition();
                    final data = Appointment(
                      appointmentId: widget.data?.appointmentId ?? "",
                      patientId: patientId,
                      nurseId: widget.data?.nurseId ?? "",
                      status: AppointmentStatus.created.value,
                      isAccessDocument: iAgree,
                      appointmentTimeFrom: combinedDateTime,
                      appointmentTimeEnd: combinedDateTimeEnd,
                      appointmentStartDate: selectedStartDate ?? DateTime.now(),
                      appointmentEndDate: selectedEndDate ?? DateTime.now(),
                      createdAt: DateTime.now(),
                      patientLocation: GeoPoint(
                        selectedAddress?.lat ?? location?.latitude ?? 0,
                        selectedAddress?.lng ?? location?.longitude ?? 0,
                      ),
                      nurseLocation:
                          widget.data?.nurseLocation ?? const GeoPoint(0, 0),
                      priority: selectedPriority,
                      problemDescription:
                          "Patient: ${selectedAddress?.patientName ?? userState.updateUser?.name}. ${problemDescriptionCtrl.text.trim()}",
                      typeOfCare: typeOfCare,
                      adminId: userState.admin?.id ?? "",
                    );
                    debugPrint(
                      "the final data is ${data.patientLocation.latitude}-${data.patientLocation.longitude}",
                    );
                    await ref
                        .read(userdetailsProvider.notifier)
                        .updateFcmToken(token ?? "");
                    await ReviewNotificationService().requestPermissions();

                    final book = await ref
                        .read(appointmentProvider.notifier)
                        .addAppointment(data);
                    FCMV1Service.sendNotification(
                      targetToken: admin?.deviceToken ?? "",
                      title: "New Appointment",
                      body:
                          "You have booking from ${userState.updateUser?.name}",
                      data: {
                        "bookingId": book,
                        "type": AppointmentStatus.created.value,
                      },
                    );
                    if (book.isEmpty) {
                      CoreUtils.showtoast(
                        context,
                        isTamil
                            ? "முன்பதிவின் போது  பிழை ஏற்பட்டது"
                            : "An Error Occurred During Booking",
                        Colors.red,
                      );
                    } else {
                      CoreUtils.showtoast(
                        context,
                        isTamil
                            ? "சந்திப்பு வெற்றிகரமாக பதிவு செய்யப்பட்டது"
                            : "Appointment Booked Successfully",
                        Colors.green,
                      );
                      context.go(PatientHomeScreen.path);
                      DashboardProvider.instance.changeIndex(0);
                    }
                  },
          child:
              isLoading || userLoading
                  ? SizedBox(
                    width: context.width,
                    height: 50,
                    child: CoreUtils.buttonLoader(context),
                  )
                  : Text(
                    isTamil
                        ? "சந்திப்பை  உறுதிப்படுத்தவும்"
                        : "Confirm Appointment",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
        ),
      ),
    );
  }
}
