import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/cloudinary_upload/provider/cloudinary_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/modules/appointment_book/models/type_care.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/nurse/helper/upload_doc.dart';
import 'package:nurse_care/nurse/view/home_view.dart';
import 'package:image/image.dart' as img;
import 'package:nurse_care/profile/constant/field_name.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/utils/core_utils.dart';

class NurseSetupScreen extends ConsumerStatefulWidget {
  static const path = "/nurse_form";

  const NurseSetupScreen({super.key});

  @override
  ConsumerState<NurseSetupScreen> createState() => _NurseSetupScreenState();
}

class _NurseSetupScreenState extends ConsumerState<NurseSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  String typeOfCare = '';
  CareType? initialSelectedType;
  bool isUploadDocument = false;
  // Controllers
  final qualificationCtrl = TextEditingController();
  final experienceCtrl = TextEditingController();
  final specializationCtrl = TextEditingController();
  final licenseCtrl = TextEditingController();
  final baseFeeCtrl = TextEditingController();
  final feePerKmCtrl = TextEditingController();
  final serviceRadius = TextEditingController();

  String? workingStart;
  String? workingEnd;
  List<String> availableDays = [];

  bool homeVisitAvailable = false;
  NurseCertificates? certificateUrl;
  List<NurseCertificates>? listOfCertificates = [];
  List<NurseCertificates>? listOfIdProofs = [];
  NurseCertificates? idProof;

  FocusNode qualificationFocus = FocusNode();
  FocusNode expirenceFocus = FocusNode();
  FocusNode categoryFocus = FocusNode();
  FocusNode LicenseFocus = FocusNode();
  FocusNode serviceRadiusFocus = FocusNode();
  FocusNode baseFeeFocus = FocusNode();
  FocusNode kmFeeFocus = FocusNode();
  FocusNode homevisitFocus = FocusNode();
  String? idProofUrl;
  File? image;
  String? _base64Image;
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(userdetailsProvider.notifier).getUserProfileInfo();
    });

    final data =
        ref.read(userdetailsProvider).updateUser?.isProfileDone ?? false;
    Appcontext.instance.setProfileComplete(data);

    debugPrint("the value of user role is ${Appcontext.instance.userRole}");
    debugPrint(
      "the value of user role is ${Appcontext.instance.isProfileDone}",
    );
  }

  // Future<void> getUserProfile() async {
  //   try {
  //     final picker = ImagePicker();
  //     final selectImage =
  //     // isCamera
  //     //     ? await picker.pickImage(source: ImageSource.camera)
  //     await picker.pickImage(source: ImageSource.gallery);
  //     if (selectImage != null) {
  //       setState(() {
  //         image = File(selectImage.path);
  //       });
  //       final bytes = await selectImage.readAsBytes();
  //       final base64String = base64Encode(bytes);
  //       setState(() {
  //         _base64Image = base64String;
  //       });

  //       ref
  //           .read(userdetailsProvider.notifier)
  //           .updateUserProfileImage(_base64Image);
  //       ref.read(userdetailsProvider.notifier).getUserProfileInfo();
  //     }
  //   } catch (e) {
  //     debugPrint(' Error picking image: $e');
  //   }
  // }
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

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(userdetailsProvider);
    final cloudState = ref.watch(cloudinaryProvider).isLoading ?? false;
    final profileImageBase64 = state.updateUser?.profileImageUrl;
    final isTamil = ref.watch(languageProvider);
    return Scaffold(
      backgroundColor: const Color(
        0xFFF8F9FA,
      ), // Light professional grey background
      appBar: AppBar(
        title: const Text(
          "Complete Your Profile",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        foregroundColor: Colors.black,
      ),
      body:
          state.isLoading == true || isUploadDocument || cloudState
              ? const Center(child: AppLoader(animation: Media.loader))
              : SafeArea(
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
                        _buildSectionHeader("Professional Information"),

                        _buildModernField(
                          focusNode: qualificationFocus,
                          label: "Qualification",
                          controller: qualificationCtrl,
                          hint: "B.Sc Nursing / GNM / ANM",
                          icon: Icons.school_outlined,
                          validator:
                              (v) => v == null || v.isEmpty ? "Required" : null,
                        ),

                        _buildModernField(
                          focusNode: expirenceFocus,
                          label: "Years of Experience",
                          controller: experienceCtrl,
                          hint: "Ex: 3",
                          icon: Icons.history_toggle_off_rounded,
                          keyboardType: TextInputType.number,
                          validator:
                              (v) => v == null || v.isEmpty ? "Required" : null,
                        ),

                        const Text(
                          "Specialization",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        CategoryList(
                          categoryFocus: categoryFocus,
                          nextFocus: LicenseFocus,
                          hintText: "Select type of care",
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
                          },
                        ),

                        const SizedBox(height: 20),
                        _buildModernField(
                          focusNode: LicenseFocus,
                          label: "License / Registration Number",
                          controller: licenseCtrl,
                          hint: "Nursing registration no.Ex: RN123456",
                          icon: Icons.badge_outlined,
                          validator: (v) {
                            if (v == null || v.isEmpty) return "Required";
                            // Allows letters and numbers, 5 to 20 characters
                            if (!RegExp(r'^[a-zA-Z0-9]{5,20}$').hasMatch(v)) {
                              return "Enter a valid license (5-20 characters)";
                            }
                            return null;
                          },
                        ),

                        const Divider(height: 40),
                        _buildSectionHeader("Availability & Service"),

                        const Text(
                          "Working Hours",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 10),
                        Row(
                          children: [
                            Expanded(
                              child: _timePickerTile(
                                label: "Start Time",
                                value: workingStart,
                                onTap: () => pickTime(isStart: true),
                              ),
                            ),
                            const SizedBox(width: 15),
                            Expanded(
                              child: _timePickerTile(
                                label: "End Time",
                                value: workingEnd,
                                onTap: () => pickTime(isStart: false),
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 20),
                        _buildModernField(
                          focusNode: serviceRadiusFocus,
                          label: "Service Radius",
                          controller: serviceRadius,
                          hint: "3km / 5km / 10km",
                          icon: Icons.map_outlined,
                          validator:
                              (v) => v == null || v.isEmpty ? "Required" : null,
                        ),

                        const SizedBox(height: 20),
                        const Text(
                          "Available Days",
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 0,
                          children:
                              [
                                "Mon",
                                "Tue",
                                "Wed",
                                "Thu",
                                "Fri",
                                "Sat",
                                "Sun",
                              ].map((day) {
                                final isSelected = availableDays.contains(day);
                                return FilterChip(
                                  label: Text(day),
                                  selected: isSelected,
                                  selectedColor: ColorsTheme.themeColour
                                      .withOpacity(0.2),
                                  checkmarkColor: ColorsTheme.themeColour,
                                  labelStyle: TextStyle(
                                    color:
                                        isSelected
                                            ? ColorsTheme.themeColour
                                            : Colors.black54,
                                    fontWeight:
                                        isSelected
                                            ? FontWeight.bold
                                            : FontWeight.normal,
                                  ),
                                  onSelected: (selected) {
                                    setState(() {
                                      if (selected)
                                        availableDays.add(day);
                                      else
                                        availableDays.remove(day);
                                    });
                                  },
                                );
                              }).toList(),
                        ),

                        //const Divider(height: 40),

                        // _buildSectionHeader("Pricing"),

                        // Row(
                        //   children: [
                        //     Expanded(
                        //       child: _buildModernField(
                        //         focusNode: baseFeeFocus,
                        //         label: "Base Fee",
                        //         controller: baseFeeCtrl,
                        //         hint: "Fee",
                        //         icon: Icons.currency_rupee,
                        //         keyboardType: TextInputType.number,
                        //       ),
                        //     ),
                        //     const SizedBox(width: 15),
                        //     Expanded(
                        //       child: _buildModernField(
                        //         focusNode: kmFeeFocus,
                        //         label: "Per KM Fee",
                        //         controller: feePerKmCtrl,
                        //         hint: "Extra",
                        //         icon: Icons.add_road,
                        //         keyboardType: TextInputType.number,
                        //       ),
                        //     ),
                        //   ],
                        // ),
                        SwitchListTile(
                          focusNode: homevisitFocus,
                          contentPadding: EdgeInsets.zero,
                          title: const Text(
                            "Available for Home Visits",
                            style: TextStyle(fontWeight: FontWeight.w500),
                          ),
                          secondary: Icon(
                            Icons.home_work_outlined,
                            color: ColorsTheme.themeColour,
                          ),
                          value: homeVisitAvailable,
                          activeColor: ColorsTheme.themeColour,
                          onChanged:
                              (v) => setState(() => homeVisitAvailable = v),
                        ),

                        const SizedBox(height: 20),
                        _buildSectionHeader("Identity Verification"),

                        _buildUploadCard(
                          title: "Medical Certificate",
                          fileName: listOfCertificates?.length ?? 0,
                          onTap: () async {
                            setState(() {
                              isUploadDocument = true;
                            });
                            final result = await UploadDoc.uploadDocument(
                              context: context,
                              ref: ref,
                            );
                            if (result != null && result.secureUrl.isNotEmpty) {
                              setState(() {
                                isUploadDocument = false;
                                // Map result to your model
                                final newCert = NurseCertificates(
                                  displayName: result.displayName,
                                  url: result.secureUrl,
                                  pId: result.publicId,
                                  format: result.format,
                                );
                                certificateUrl = newCert;
                                // Add to list so it doesn't overwrite the last one
                                listOfCertificates?.add(newCert);
                              });

                              final data = MedicalHistory(
                                displayName: result.displayName,
                                url: result.secureUrl,
                                pId: result.publicId,
                                format: result.format,
                              );

                              // Call your backend microservice only with valid data
                              await ref
                                  .read(userdetailsProvider.notifier)
                                  .uploadMedicalDocs(
                                    data,
                                    key: FieldName.certificate,
                                  );
                            } else {
                              // Just turn off loading if cancelled or failed
                              setState(() => isUploadDocument = false);
                            }
                          },
                        ),
                        Container(
                          child: _buildAttachmentList(
                            listOfCertificates,
                            FieldName.certificate,
                          ),
                        ),
                        // const SizedBox(height: 20),
                        const SizedBox(height: 12),
                        _buildUploadCard(
                          title: "ID Proof (Aadhar/Govt ID)",
                          fileName: listOfIdProofs?.length ?? 0,
                          onTap: () async {
                            setState(() {
                              isUploadDocument = true;
                            });
                            final result = await UploadDoc.uploadDocument(
                              context: context,
                              ref: ref,
                            );
                            if (result != null && result.secureUrl.isNotEmpty) {
                              setState(() {
                                isUploadDocument = false;
                                // Map result to your model
                                final newCert = NurseCertificates(
                                  displayName: result.displayName,
                                  url: result.secureUrl,
                                  pId: result.publicId,
                                  format: result.format,
                                );
                                idProof = newCert;
                                // Add to list so it doesn't overwrite the last one
                                listOfIdProofs?.add(newCert);
                              });

                              final data = MedicalHistory(
                                displayName: result.displayName,
                                url: result.secureUrl,
                                pId: result.publicId,
                                format: result.format,
                              );

                              // Call your backend microservice only with valid data
                              await ref
                                  .read(userdetailsProvider.notifier)
                                  .uploadMedicalDocs(
                                    data,
                                    key: FieldName.idProof,
                                  );
                            } else {
                              // Just turn off loading if cancelled or failed
                              setState(() => isUploadDocument = false);
                            }
                            //   if (result.secureUrl.isEmpty) {
                            //     setState(() {
                            //       isUploadDocument = false;
                            //     });
                            //     return CoreUtils.showtoast(+
                            //       context,
                            //       "Something went wrong",
                            //       Colors.red,
                            //     );
                            //   }
                            //   setState(() {
                            //     isUploadDocument = false;
                            //   });
                            //   idProof = NurseCertificates(
                            //     displayName: result.displayName,
                            //     url: result.secureUrl,
                            //   );
                            //   final data = MedicalHistory(
                            //     displayName: certificateUrl?.displayName ?? "",
                            //     url: certificateUrl?.url,
                            //   );
                            //   await ref
                            //       .read(userdetailsProvider.notifier)
                            //       .uploadMedicalDocs(data, key: 'idProof');
                            // },
                          },
                        ),
                        Container(
                          // color: Colors.yellowAccent,
                          // height: 300,
                          child: _buildAttachmentList(
                            listOfIdProofs,
                            FieldName.idProof,
                          ),
                        ),
                        const SizedBox(height: 30),
                        Center(
                          child: Column(
                            children: [
                              const Text(
                                "Profile Image",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              const SizedBox(height: 12),
                              GestureDetector(
                                onTap: () => getUserProfile(),
                                child: Stack(
                                  children: [
                                    Container(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: ColorsTheme.themeColour,
                                          width: 2,
                                        ),
                                        boxShadow: [
                                          BoxShadow(
                                            color: Colors.black.withOpacity(
                                              0.1,
                                            ),
                                            blurRadius: 10,
                                            offset: const Offset(0, 5),
                                          ),
                                        ],
                                      ),
                                      child: CircleAvatar(
                                        radius: 55,
                                        backgroundColor: Colors.white,
                                        child: ClipOval(
                                          child:
                                              profileImageBase64 != null
                                                  ? Image.memory(
                                                    base64Decode(
                                                      profileImageBase64,
                                                    ),
                                                    fit: BoxFit.cover,
                                                    width: 110,
                                                    height: 110,
                                                  )
                                                  : Icon(
                                                    Icons.person_outline,
                                                    size: 40,
                                                    color: Colors.grey[400],
                                                  ),
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      right: 0,
                                      child: CircleAvatar(
                                        radius: 18,
                                        backgroundColor:
                                            ColorsTheme.themeColour,
                                        child: const Icon(
                                          Icons.camera_alt,
                                          size: 18,
                                          color: Colors.white,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 40),
                        SizedBox(
                          width: double.infinity,
                          height: 55,
                          child: ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: ColorsTheme.themeColour,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                              elevation: 2,
                            ),
                            onPressed:
                                state.isLoading ?? false || cloudState
                                    ? null
                                    : () async {
                                      if (_formKey.currentState!.validate()) {
                                        if (workingStart == null ||
                                            workingEnd == null) {
                                          return CoreUtils.showtoast(
                                            context,
                                            "Please select working hours ",
                                            Colors.red,
                                          );
                                        }
                                        if (idProof == null ||
                                            idProof?.url == null ||
                                            idProof == []) {
                                          return CoreUtils.showtoast(
                                            context,
                                            "Please Upload Id Proof",
                                            Colors.red,
                                          );
                                        }
                                        if (availableDays.isEmpty) {
                                          return CoreUtils.showtoast(
                                            context,
                                            "Please Select Available days",
                                            Colors.red,
                                          );
                                        }

                                        Appcontext.instance.setProfileComplete(
                                          true,
                                        );
                                        await saveNurseDetails();
                                        if (context.mounted) {
                                          context.go(DashboardScreen.path);
                                        }
                                      } else {
                                        CoreUtils.showtoast(
                                          context,
                                          "Please fill required fields",
                                          Colors.red,
                                        );
                                      }
                                    },
                            child:
                                state.isLoading ?? false || cloudState
                                    ? SizedBox(
                                      width: context.width,
                                      height: 30,
                                      child: CoreUtils.buttonLoader(context),
                                    )
                                    : Text(
                                      "Save & Finish Setup",
                                      style: TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.white,
                                      ),
                                    ),
                          ),
                        ),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ),
              ),
    );
  }

  // ================================================================
  // UI Helpers
  // ================================================================
  Widget _buildAttachmentList(List<NurseCertificates>? docs, String typeKey) {
    if (docs == null || docs.isEmpty) return const SizedBox.shrink();
    return ListView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: docs.length,
      itemBuilder: (context, index) {
        final doc = docs[index];
        final fileName = doc.displayName?.toLowerCase() ?? "";

        // Determine Icon and Color based on file type
        IconData fileIcon = Icons.insert_drive_file_outlined;
        Color iconColor = Colors.grey;

        if (fileName.endsWith('.pdf')) {
          fileIcon = Icons.picture_as_pdf;
          iconColor = Colors.redAccent;
        } else if (fileName.contains(RegExp(r'.jpg|.jpeg|.png'))) {
          fileIcon = Icons.image_outlined;
          iconColor = Colors.blueAccent;
        } else if (fileName.contains(RegExp(r'.doc|.docx'))) {
          fileIcon = Icons.description;
          iconColor = Colors.blue;
        }

        return Container(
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
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: IconButton(
              icon: const Icon(
                Icons.delete_sweep_outlined,
                color: Colors.grey,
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
        );
      },
    );
  }

  Widget _buildSectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16, top: 8),
      child: Text(
        title.toUpperCase(),
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
          color: ColorsTheme.themeColour,
        ),
      ),
    );
  }

  Widget _buildModernField({
    required String label,
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    FocusNode? focusNode,
    String? Function(String?)? validator,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 8),
          TextFormField(
            focusNode: focusNode,
            onEditingComplete: () {
              FocusScope.of(context).nextFocus();
            },
            controller: controller,
            keyboardType: keyboardType,
            validator: validator,
            decoration: InputDecoration(
              hintText: hint,
              prefixIcon: Icon(icon, color: ColorsTheme.themeColour, size: 20),
              filled: true,
              fillColor: Colors.white,
              contentPadding: const EdgeInsets.symmetric(vertical: 16),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(color: Colors.grey.shade200),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide(
                  color: ColorsTheme.themeColour,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUploadCard({
    required String title,
    int? fileName,
    required VoidCallback onTap,
  }) {
    bool hasFile = fileName != null && fileName > 0;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFile ? Colors.green.shade200 : Colors.grey.shade200,
          ),
        ),
        child: Row(
          children: [
            Icon(
              hasFile ? Icons.check_circle : Icons.cloud_upload_outlined,
              color: hasFile ? Colors.green : ColorsTheme.themeColour,
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(fontWeight: FontWeight.w500),
                  ),
                  // if (hasFile)
                  //   Text(
                  //     fileName!,
                  //     style: const TextStyle(fontSize: 12, color: Colors.grey),
                  //     overflow: TextOverflow.ellipsis,
                  //   ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _title(String text) {
    return Text(
      text,
      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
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

  Widget _uploadTile({
    required String title,
    required String? value,
    required Function() onTap,
  }) {
    return ListTile(
      tileColor: Colors.grey.shade200,
      title: Text(value == null ? title : "$title (Uploaded)"),
      trailing: const Icon(Icons.upload),
      onTap: onTap,
    );
  }

  // ================================================================
  // Logic
  // ================================================================

  Future pickTime({required bool isStart}) async {
    final t = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
    );

    if (t == null) return;

    setState(() {
      final formatted = "${t.hour}:${t.minute.toString().padLeft(2, '0')}";
      if (isStart) {
        workingStart = formatted;
      } else {
        workingEnd = formatted;
      }
    });
  }

  Future<void> saveNurseDetails() async {
    // if (!_formKey.currentState!.validate()) return;

    if (workingStart == null || workingEnd == null) {
      return CoreUtils.showtoast(
        context,
        "Please select working hours ",
        Colors.red,
      );
    }
    if (idProof == null || idProof?.url == null) {
      return CoreUtils.showtoast(context, "Please Upload Id Proof", Colors.red);
    }
    final data = AppUser(
      qualification: qualificationCtrl.text,
      experienceYears: int.tryParse(experienceCtrl.text) ?? 0,
      specialization: typeOfCare,
      licenseNumber: licenseCtrl.text,

      workingHoursStart: workingStart,
      workingHoursEnd: workingEnd,
      availableDays: availableDays,

      baseFee: double.tryParse(baseFeeCtrl.text) ?? 0,
      visitFeePerKm: double.tryParse(feePerKmCtrl.text) ?? 0,
      homeVisitAvailable: homeVisitAvailable,
      profileImageUrl: _base64Image,

      ///here need to check the to json file for the nurse profile update /////
      certificateUrl: listOfCertificates,
      idProofUrl: listOfIdProofs,

      isAvailable: true,
      verified: false,
      serviceRadius: serviceRadius.text,
      isProfileDone: true,
    );

    await ref.read(userdetailsProvider.notifier).updateNurseDetails(data);
  }
}
