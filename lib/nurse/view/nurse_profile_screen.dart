import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/cloudinary_upload/model/cloudinary_response.dart';
import 'package:nurse_care/cloudinary_upload/provider/cloudinary_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/nurse/helper/upload_doc.dart';
import 'package:nurse_care/profile/constant/field_name.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/profile/screen/pdf_viewer.dart';
import 'package:image/image.dart' as img;
import 'package:nurse_care/utils/core_utils.dart';

class NurseProfileScreen extends ConsumerStatefulWidget {
  const NurseProfileScreen({super.key});
  static const String path = "/nurse_profile";
  @override
  ConsumerState<NurseProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<NurseProfileScreen> {
  File? image;
  String? _base64Image;
  bool? turnOn;
  CareType? initialSelectedType;
  String typeOfCare = '';
  bool? isNumPad = false;
  final TextEditingController radiuscontroller = TextEditingController();
  final TextEditingController yoecontroller = TextEditingController();
  final TextEditingController specializationcontroller =
      TextEditingController();
  final TextEditingController paymentBaseFeeController =
      TextEditingController();
  String? workingStart;
  String? workingEnd;
  List<String> availableDays = [];
  bool isExpand = false;
  String? token;
  @override
  void initState() {
    super.initState();
    Future.microtask(() async {
      await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
    });
    getfcmToken();
    _syncControllers();
    print('the role in appcontext is ${Appcontext.instance.userRole}');
  }

  Future<void> getfcmToken() async {
    final tkn = await FirebaseMessaging.instance.getToken();
    debugPrint('the user token is $tkn');
    token = tkn;
  }

  void _syncControllers() {
    final nurse = ref.read(userdetailsProvider).updateUser;
    if (nurse != null) {
      radiuscontroller.text = nurse.serviceRadius?.toString() ?? "";
      yoecontroller.text = nurse.experienceYears?.toString() ?? "";
      specializationcontroller.text = nurse.specialization ?? "";
      paymentBaseFeeController.text = nurse.baseFee?.toString() ?? "";
      // in initState, after careType list is ready
      initialSelectedType = careType.firstWhere(
        (type) => type.title == nurse.specialization,
        orElse: () => careType.first,
      );
      // Sync lists/times as well
      availableDays = List.from(nurse.availableDays ?? []);
      workingStart = nurse.workingHoursStart;
      workingEnd = nurse.workingHoursEnd;
    }
  }

  Future<void> getUserProfile() async {
    try {
      final picker = ImagePicker();
      final selectImage =
      // isCamera
      //     ? await picker.pickImage(source: ImageSource.camera)
      await picker.pickImage(source: ImageSource.gallery);
      if (selectImage != null) {
        setState(() {
          image = File(selectImage.path);
        });
        final bytes = await selectImage.readAsBytes();
        if (bytes.length >= 1024 * 1024) {
          return CoreUtils.showtoast(
            context,
            "image size should be less than a 1MB",
            Colors.red,
          );
        }
        // final base64String = base64Encode(bytes);
        img.Image? decodedImage = img.decodeImage(bytes);

        if (decodedImage != null) {
          // 3. Resize it (Keep it under 1024px for profile pics)
          img.Image resized = img.copyResize(decodedImage, width: 800);

          // 4. Compress it to JPG (Quality 70)
          final compressedBytes = img.encodeJpg(resized, quality: 70);
          setState(() {
            _base64Image = base64Encode(compressedBytes);
            ;
          });

          await ref
              .read(userdetailsProvider.notifier)
              .updateUserProfileImage(_base64Image);
          await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
        }
      }
    } catch (e) {
      CoreUtils.showtoast(context, "error occur on upload image", Colors.red);
      debugPrint(' Error picking image: $e');
    }
  }

  Future pickTime({
    required bool isStart,
    required StateSetter setDialogState,
  }) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (t == null) return;

    setDialogState(() {
      final formatted = "${t.hour}:${t.minute.toString().padLeft(2, '0')}";
      if (isStart) {
        workingStart = formatted;
      } else {
        workingEnd = formatted;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userdetailsProvider);
    final nurse = state.updateUser;
    final isLoading = state.isLoading ?? false;
    final profileImageBase64 = nurse?.profileImageUrl;
    final cloudState = ref.watch(cloudinaryProvider).isLoading ?? false;
    final avatarRadius = 90.0;
    final idproofdoc = nurse?.idProofUrl ?? [];
    final certificatedoc = nurse?.certificateUrl ?? [];
    return Scaffold(
      appBar: AppBar(title: const Text('My Profile')),
      body:
          isLoading || cloudState
              ? Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [Center(child: AppLoader(animation: Media.loader))],
              )
              : SingleChildScrollView(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment:
                      isLoading
                          ? CrossAxisAlignment.center
                          : CrossAxisAlignment.start,
                  children: [
                    // Nurse Identity Header
                    Center(
                      child: Column(
                        children: [
                          InkWell(
                            onTap: () {
                              getUserProfile();
                            },
                            child: Container(
                              // color: Colors.amber,
                              child: CircleAvatar(
                                radius: avatarRadius,
                                backgroundColor: Colors.white,
                                child: ClipOval(
                                  child:
                                      profileImageBase64 != null
                                          ? Image.memory(
                                            base64Decode(profileImageBase64),
                                            fit: BoxFit.cover,
                                            width: avatarRadius * 2,
                                            height: avatarRadius * 2,
                                          )
                                          : Icon(Icons.person),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            '${nurse?.name}',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            '${nurse?.qualification}',
                            style: TextStyle(color: Colors.grey),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                    //const Divider(),

                    // Availability Setting (Simulated for this screen)
                    _buildProfileSectionHeader(
                      context,
                      'Availability & Service',
                    ),
                    InkWell(
                      onTap: () {
                        showAvailableDialog(
                          context: context,
                          title: "Availability & Service",
                          hint: "",
                          nurse: nurse,
                        );
                      },
                      child: ListTile(
                        title: const Text('Accepting New Requests'),
                        subtitle: RichText(
                          text: TextSpan(
                            text: '${nurse?.availableDays?.map((e) => e)}'
                                .replaceAll("(", "")
                                .replaceAll(')', ""),
                            style: TextStyle(color: Colors.black),
                            children: <TextSpan>[
                              TextSpan(
                                text:
                                    " ${nurse?.workingHoursStart}-${nurse?.workingHoursEnd}",
                              ),
                            ],
                          ),
                        ),
                        trailing: Switch(
                          value: nurse?.isAvailable ?? false,
                          onChanged: (bool value) async {
                            setState(() => turnOn = value);
                            await ref
                                .read(userdetailsProvider.notifier)
                                .updateNurseAvailable(value, nurse?.id ?? "");
                            if (value == true) {
                              await LocationService.updateUserLocation();
                              await ref
                                  .read(userdetailsProvider.notifier)
                                  .updateFcmToken(token ?? "");
                            }
                          },
                          activeColor: ColorsTheme.themeColour,
                        ),
                      ),
                    ),
                    _buildProfileItem(
                      context,
                      'Service Radius',
                      '${nurse?.serviceRadius ?? 0} km',
                      Icons.location_on_outlined,
                      isNumPad: true,
                      controller: radiuscontroller,
                    ),
                    const SizedBox(height: 16),

                    // Professional Details
                    _buildProfileSectionHeader(context, 'Professional Details'),
                    _buildProfileItem(
                      context,
                      'Years of Experience',
                      '${nurse?.experienceYears} Years',
                      Icons.work_outline,
                      isNumPad: true,
                      controller: yoecontroller,
                    ),
                    _buildProfileItem(
                      context,
                      'ID Proof',
                      '',
                      Icons.badge_outlined,
                      isNumPad: false,
                      //controller: yoecontroller,
                      onToggle: (bool opening) {
                        setState(() {
                          isExpand =
                              opening; // Updates the state so the icon changes
                        });
                      },
                      isExpanded: true,
                      children: [
                        Column(
                          children: [
                            Padding(
                              padding: const EdgeInsets.all(8.0),
                              child:
                                  idproofdoc.isEmpty
                                      ? Text("No Documents Founds!👇")
                                      : _buildAttachmentList(
                                        nurse?.idProofUrl,
                                        FieldName.idProof,
                                      ),
                            ),
                            Stack(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(10),
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      padding: EdgeInsets.all(10),
                                      backgroundColor:
                                          ColorsTheme.elevatedButtonColor,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(8),
                                      ),
                                    ),
                                    onPressed: () async {
                                      final result =
                                          await UploadDoc.uploadDocument(
                                            context: context,
                                            ref: ref,
                                          );

                                      final certificate = NurseCertificates(
                                        displayName: result?.displayName,
                                        url: result?.secureUrl,
                                        pId: result?.publicId ?? "",
                                        format: result?.format ?? "",
                                      );
                                      final medicalDoc = MedicalHistory(
                                        displayName: certificate.displayName,
                                        url: certificate.url,
                                        pId: certificate.pId,
                                        format: certificate.format,
                                      );
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .uploadMedicalDocs(
                                            medicalDoc,
                                            key: FieldName.idProof,
                                          );
                                    },
                                    child: Text(
                                      "Upload Doc",
                                      style: TextStyles.elevatedButtonTextStyle,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    Stack(
                      children: [
                        _buildProfileItem(
                          context,
                          'Certificates',
                          "",
                          Icons.add_card,
                          isNumPad: false,

                          onToggle: (bool opening) {
                            setState(() {
                              isExpand =
                                  opening; // Updates the state so the icon changes
                            });
                          },
                          isExpanded: true,
                          children: [
                            Column(
                              children: [
                                Padding(
                                  padding: const EdgeInsets.all(8.0),
                                  child:
                                      certificatedoc.isEmpty
                                          ? Text("No Documents Founds!")
                                          : _buildAttachmentList(
                                            nurse?.certificateUrl,
                                            FieldName.idProof,
                                          ),
                                ),
                                Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.all(10),
                                      child: ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          padding: EdgeInsets.all(10),
                                          backgroundColor:
                                              ColorsTheme.elevatedButtonColor,
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                        ),
                                        onPressed: () async {
                                          final result =
                                              await UploadDoc.uploadDocument(
                                                context: context,
                                                ref: ref,
                                              );

                                          final certificate = NurseCertificates(
                                            displayName: result?.displayName,
                                            url: result?.secureUrl,
                                            pId: result?.publicId ?? "",
                                            format: result?.format ?? "",
                                          );
                                          final medicalDoc = MedicalHistory(
                                            displayName:
                                                certificate.displayName,
                                            url: certificate.url,
                                            pId: certificate.pId,
                                            format: certificate.format,
                                          );
                                          await ref
                                              .read(
                                                userdetailsProvider.notifier,
                                              )
                                              .uploadMedicalDocs(
                                                medicalDoc,
                                                key: FieldName.certificate,
                                              );
                                        },
                                        child: Text(
                                          "Upload Doc",
                                          style:
                                              TextStyles
                                                  .elevatedButtonTextStyle,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                    _buildProfileItem(
                      context,
                      'Speciality',
                      '${nurse?.specialization}',
                      Icons.healing_outlined,
                      isNumPad: false,
                      controller: specializationcontroller,
                      isSpecialzation: true,
                    ),
                    //const SizedBox(height: 16),

                    // Financials/Settings
                    // _buildProfileSectionHeader(context, 'Account'),
                    // _buildProfileItem(
                    //   context,
                    //   'Base Fee ',
                    //   '${nurse?.baseFee}',
                    //   Icons.payment,
                    //   isNumPad: false,
                    //   controller: paymentBaseFeeController,
                    // ),
                    // _buildProfileItem(
                    //   context,
                    //   'Earning History',
                    //   'View past payouts',
                    //   Icons.receipt_long,
                    //   isNumPad: false,
                    // ),
                    const SizedBox(height: 32),
                    Center(
                      child: ElevatedButton.icon(
                        onPressed:
                            isLoading
                                ? null
                                : () async {
                                  final updateUser = AppUser(
                                    serviceRadius: radiuscontroller.text.trim(),
                                    experienceYears: int.tryParse(
                                      yoecontroller.text.trim(),
                                    ),
                                    specialization:
                                        specializationcontroller.text.trim(),
                                    availableDays: availableDays,
                                    workingHoursStart:
                                        nurse?.workingHoursStart ?? "",
                                    workingHoursEnd:
                                        nurse?.workingHoursEnd ?? "",
                                    baseFee: double.tryParse(
                                      paymentBaseFeeController.text.trim(),
                                    ),
                                    profileImageUrl: nurse?.profileImageUrl,
                                    qualification: nurse?.qualification,
                                    visitFeePerKm: nurse?.visitFeePerKm,
                                  );

                                  await ref
                                      .read(userdetailsProvider.notifier)
                                      .updateNurseDetails(updateUser);
                                  await ref
                                      .read(userdetailsProvider.notifier)
                                      .getUserProfileInfo();
                                },
                        icon: const Icon(Icons.person),
                        label:
                            isLoading
                                ? SizedBox(
                                  width: context.width,
                                  height: 30,
                                  child: CoreUtils.buttonLoader(context),
                                )
                                : Text('Update Details'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: ColorsTheme.elevatedButtonColor,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: 22),
                    // Logout Button
                    Center(
                      child: ElevatedButton.icon(
                        onPressed: () async {
                          await Appcontext.instance.clearUserRole();
                          await Appcontext.instance.setUserSignInTrue(false);
                          DashboardProvider.instance.changeIndex(0);
                          context.go(LoginScreen.path);
                        },
                        icon: const Icon(Icons.logout),
                        label: const Text('Log Out'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.red,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 12,
                          ),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 40),
                  ],
                ),
              ),
    );
  }

  // Helper Widget for Profile Section Header
  Widget _buildProfileSectionHeader(BuildContext context, String title) {
    return Padding(
      padding: const EdgeInsets.only(top: 16.0, bottom: 8.0),
      child: Text(
        title,
        style: Theme.of(context).textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
          color: Colors.blueGrey[700],
        ),
      ),
    );
  }

  // Helper Widget for Profile List Item
  Widget _buildProfileItem(
    BuildContext context,
    String title,
    String value,
    IconData icon, {
    VoidCallback? onTap,
    required bool isNumPad,
    TextEditingController? controller,
    bool isExpanded = false,
    bool openTile = false,
    Function(bool)? onToggle,
    List<Widget>? children,
    VoidCallback? onSave,
    bool isSpecialzation = false,
  }) {
    bool isReadOnly = true;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4.0),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(8),
        side: BorderSide(color: Colors.grey.shade300),
      ),
      child:
          isSpecialzation
              ? CategoryList(
                radius: 8,
                hintText: "Select type of care",
                data: careType,
                validator:
                    (p0) =>
                        (p0?.title == null || p0!.title.isEmpty)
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
                    controller?.text = value.title ?? "";
                    typeOfCare = value.title ?? "";
                  });
                },
              )
              : isExpanded
              ? ExpansionTile(
                initiallyExpanded: openTile,
                onExpansionChanged: onToggle,
                leading: Icon(icon, color: Colors.green),
                title: Text(title),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(value, style: const TextStyle(color: Colors.grey)),

                    Icon(
                      isExpand ? Icons.expand_more : Icons.chevron_right,
                      color: Colors.grey,
                    ),
                  ],
                ),
                children: children ?? [],
              )
              // : ListTile(
              //   leading: Icon(icon, color: Colors.green),
              //   title: Text(title),
              //   trailing: Row(
              //     mainAxisSize: MainAxisSize.min,
              //     children: [
              //       Text(value, style: const TextStyle(color: Colors.grey)),
              //       const Icon(Icons.chevron_right, color: Colors.grey),
              //     ],
              //   ),
              //   onTap:
              //       onTap ??
              //       () {
              : StatefulBuilder(
                // Local state for the Edit/Save toggle
                builder: (context, setInternalState) {
                  return ListTile(
                    leading: Icon(icon, color: Colors.green),
                    title: Text(
                      title,
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                    subtitle: TextFormField(
                      controller: controller,
                      readOnly: isReadOnly,
                      keyboardType:
                          isNumPad ? TextInputType.number : TextInputType.text,
                      style: const TextStyle(
                        color: Color(0xff2B3A55),
                        fontWeight: FontWeight.bold,
                      ),
                      decoration: InputDecoration(
                        border:
                            isReadOnly
                                ? InputBorder.none
                                : const UnderlineInputBorder(),
                        hintText: value,
                        isDense: true,
                        contentPadding: EdgeInsets.zero,
                      ),
                    ),
                    trailing: IconButton(
                      icon: Icon(
                        isReadOnly
                            ? Icons.edit_outlined
                            : Icons.check_circle_outline,
                        color: isReadOnly ? Colors.grey : Colors.green,
                      ),
                      onPressed: () {
                        if (!isReadOnly) {
                          // We were editing, now we save
                          if (onSave != null) onSave();
                        }
                        setInternalState(() {
                          isReadOnly = !isReadOnly;
                        });
                      },
                    ),
                  );
                },
                //         );
                //       },
                // ),
              ),
    );
  }

  Future<String?> showAvailableDialog({
    required BuildContext context,
    required String title,
    required String hint,
    bool? isNumberPad,
    TextEditingController? controller,
    AppUser? nurse,
  }) {
    final GlobalKey<FormState> formKey = GlobalKey<FormState>();

    return showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
              title: Text(
                title,
                style: const TextStyle(
                  color: Color(0xff2B3A55),
                  fontWeight: FontWeight.w700,
                ),
              ),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Wrap(
                    spacing: 8,
                    children: [
                      ...["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"].map(
                        (day) => FilterChip(
                          label: Text(day),
                          selected: availableDays.contains(day),
                          onSelected: (selected) {
                            setState(() {
                              if (selected) {
                                availableDays.add(day);
                              } else {
                                availableDays.remove(day);
                              }
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),
                  Row(
                    children: [
                      Expanded(
                        child: _timePickerTile(
                          label: "Start",
                          value: workingStart,
                          onTap:
                              () => pickTime(
                                isStart: true,
                                setDialogState: setState,
                              ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _timePickerTile(
                          label: "End",
                          value: workingEnd,
                          onTap: () {
                            pickTime(isStart: false, setDialogState: setState);
                            setState;
                          },
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actionsPadding: const EdgeInsets.symmetric(
                horizontal: 12,
                vertical: 10,
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: Color(0xff2B3A55)),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xff5DBAAA),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  onPressed: () async {
                    final updateUser = AppUser(
                      serviceRadius: nurse?.serviceRadius ?? "",
                      experienceYears: nurse?.experienceYears ?? 0,
                      specialization: nurse?.specialization ?? "",
                      availableDays: availableDays,
                      workingHoursStart: workingStart,
                      workingHoursEnd: workingEnd,
                      baseFee: nurse?.baseFee ?? 0.0,
                      qualification: nurse?.qualification ?? "",
                      idProofUrl: nurse?.idProofUrl,
                      certificateUrl: nurse?.certificateUrl,
                      isAvailable: nurse?.isAvailable,
                      homeVisitAvailable: nurse?.homeVisitAvailable,
                      profileImageUrl: nurse?.profileImageUrl,
                      phone: nurse?.phone,
                      deviceToken: nurse?.deviceToken,
                      createdAt: nurse?.createdAt,
                      visitFeePerKm: nurse?.visitFeePerKm,
                    );

                    Navigator.pop(context, controller?.text.trim());
                    await ref
                        .read(userdetailsProvider.notifier)
                        .updateNurseDetails(updateUser);
                    await ref
                        .read(userdetailsProvider.notifier)
                        .getUserProfileInfo();
                  },
                  child: Text(
                    'Save',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildAttachmentList(List<NurseCertificates>? docs, String typeKey) {
    if (docs == null || docs.isEmpty) return const SizedBox.shrink();
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final fileName = doc.displayName?.toLowerCase() ?? "";
        final url = doc.url?.toLowerCase() ?? "";
        // Determine Icon and Color based on file type
        IconData fileIcon = Icons.insert_drive_file_outlined;
        Color iconColor = Colors.grey;

        if (url.endsWith('.pdf')) {
          fileIcon = Icons.picture_as_pdf;
          iconColor = Colors.redAccent;
        } else if (url.contains(RegExp(r'.jpg|.jpeg|.png'))) {
          fileIcon = Icons.image_outlined;
          iconColor = Colors.blueAccent;
        } else if (url.contains(RegExp(r'.doc|.docx'))) {
          fileIcon = Icons.description;
          iconColor = Colors.blue;
        }

        return GestureDetector(
          onTap: () {
            final docUrl = docs[index].url ?? "";
            final docName = docs[index].displayName ?? 'Document';

            if (docUrl != null && docUrl.isNotEmpty) {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder:
                      (_) => PdfPreviewPage(pdfUrl: docUrl, title: docName),
                ),
              );
            } else {
              CoreUtils.showtoast(
                context,
                'Document URL not found',
                Colors.red,
              );
            }
          },
          child: Container(
            margin: const EdgeInsets.only(top: 8),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.grey.shade100),
            ),
            child: ListTile(
              leading: Icon(fileIcon, color: iconColor),
              title: Text(
                doc.displayName ?? "Attachment",
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: IconButton(
                icon: const Icon(
                  Icons.delete_sweep_outlined,
                  color: Colors.red,
                  size: 20,
                ),
                onPressed: () async {
                  String? resourceType;
                  if (doc.format == "docx" || doc.format == 'N/A') {
                    resourceType = 'raw';
                  } else {
                    resourceType = 'image';
                  }
                  final delete = await ref
                      .read(cloudinaryProvider.notifier)
                      .deleteDocument(doc.pId ?? "", resourceType ?? "");

                  if (!delete) {
                    if (!mounted) return;
                    return CoreUtils.showtoast(
                      context,
                      "Error on delete the file",
                      Colors.red,
                    );
                  } else {
                    await ref
                        .read(userdetailsProvider.notifier)
                        .deleteDocsByIndex(index, typeKey);
                    if (!mounted) return;
                    setState(() {
                      docs.removeAt(index);
                    });
                  }
                },
              ),
            ),
          ),
        );
      },
    );
  }

  static Widget _timePickerTile({
    required String label,
    required String? value,
    required Function() onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: Colors.grey.shade400),
        ),
        child: Text(value ?? label),
      ),
    );
  }
}
