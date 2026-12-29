// import 'dart:convert';
// import 'dart:io';

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:image_picker/image_picker.dart';
// import 'package:intl/intl.dart';
// import 'package:nurse_care/appcontext.dart';
// import 'package:nurse_care/core/extension/context_extension.dart';
// import 'package:nurse_care/core/extension/gender_extension.dart';
// import 'package:nurse_care/core/res/media.dart';
// import 'package:nurse_care/core/style/colors.dart';
// import 'package:nurse_care/core/style/text.dart';
// import 'package:nurse_care/modules/appointment_book/widgets/profile_details_card.dart';
// import 'package:nurse_care/profile/enums/selected_edit_enum.dart';
// import 'package:nurse_care/profile/provider/user_details_provider.dart';
// import 'package:nurse_care/profile/screen/setting_page.dart';
// import 'package:nurse_care/profile/screen/user_form.dart';

// class ProfilePage extends ConsumerStatefulWidget {
//   const ProfilePage({super.key});
//   static const String path = '/profile';

//   @override
//   ConsumerState<ProfilePage> createState() => _ProfilePageState();
// }

// class _ProfilePageState extends ConsumerState<ProfilePage> {
//   File? image;
//   String? _base64Image;
//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) {
//       ref.read(userdetailsProvider.notifier).getUserProfileInfo();
//     });
//     debugPrint(
//       "the value of userrole in appcontext ${Appcontext.instance.userRole}",
//     );
//   }

//   Future<void> getUserProfile() async {
//     try {
//       final picker = ImagePicker();
//       final selectImage =
//       // isCamera
//       //     ? await picker.pickImage(source: ImageSource.camera)
//       await picker.pickImage(source: ImageSource.gallery);
//       if (selectImage != null) {
//         setState(() {
//           image = File(selectImage.path);
//         });
//         final bytes = await selectImage.readAsBytes();
//         final base64String = base64Encode(bytes);
//         setState(() {
//           _base64Image = base64String;
//         });

//         ref
//             .read(userdetailsProvider.notifier)
//             .updateUserProfileImage(_base64Image);
//         ref.read(userdetailsProvider.notifier).getUserProfileInfo();
//       }
//     } catch (e) {
//       debugPrint(' Error picking image: $e');
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     final userInfo = ref.watch(userdetailsProvider);
//     final userDetails = ref.read(userdetailsProvider);
//     final profileImageBase64 = userInfo.updateUser?.profileImageUrl;
//     final isLoading = userInfo.isLoading ?? false;

//     final gender = GenderValue.fromValue(userInfo.updateUser?.gender ?? 0);
//     String dob = DateFormat(
//       "dd-MM-yyyy",
//     ).format(userInfo.updateUser?.dob ?? DateTime.now());
//     int calculateAge(DateTime dob) {
//       DateTime birthDate = dob;
//       DateTime today = DateTime.now();

//       int age = today.year - birthDate.year;

//       // adjust if the birthday hasn't happened yet this year
//       if (today.month < birthDate.month ||
//           (today.month == birthDate.month && today.day < birthDate.day)) {
//         age--;
//       }

//       return age;
//     }

//     if (isLoading) {
//       return Center(
//         child: SizedBox(
//           width: 40,
//           height: 40,
//           child: const CircularProgressIndicator(color: Colors.teal),
//         ),
//       );
//     } else if (userInfo.errorMessage != null) {
//       Center(child: Text(userInfo.errorMessage ?? 'An error occurred'));
//     } else if (userInfo.updateUser == null) {
//       return Center(child: Text("No user data found"));
//     }
//     return Scaffold(
//       //backgroundColor: ColorsTheme.layoutTheme.withOpacity(0.3),
//       body: LayoutBuilder(
//         builder: (context, constraints) {
//           final screenHeight = constraints.maxHeight;
//           final topSectionHeight = screenHeight * 0.30;
//           final avatarRadius = 60.0;
//           return Stack(
//             clipBehavior: Clip.none,
//             children: [
//               Container(color: ColorsTheme.themeColour),
//               SafeArea(
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 16,
//                     vertical: 4,
//                   ),
//                   child: Row(
//                     mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                     children: [
//                       Align(
//                         alignment: Alignment.topLeft,
//                         child: GestureDetector(
//                           onTap: () => context.pop(),
//                           child: Container(
//                             width: 50,
//                             height: 46,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(10),
//                               color: Colors.white,
//                             ),
//                             child: Icon(Icons.arrow_back),
//                           ),
//                         ),
//                       ),
//                       Align(
//                         alignment: Alignment.topRight,
//                         child: GestureDetector(
//                           onTap: () async {
//                             context.push(SettingPage.path);
//                           },
//                           child: Container(
//                             width: 50,
//                             height: 46,
//                             decoration: BoxDecoration(
//                               borderRadius: BorderRadius.circular(10),
//                               color: Colors.white,
//                             ),
//                             child: Icon(Icons.settings_outlined),
//                           ),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               ),

//               Align(
//                 alignment: Alignment.bottomCenter,
//                 child: Container(
//                   width: context.width,
//                   height: context.height / 1.6,

//                   decoration: BoxDecoration(
//                     color: Colors.grey.shade100,
//                     borderRadius: BorderRadius.only(
//                       topLeft: Radius.circular(16),
//                       topRight: Radius.circular(16),
//                     ),
//                   ),
//                   child: Column(
//                     spacing: 8,
//                     crossAxisAlignment: CrossAxisAlignment.end,
//                     children: [
//                       Container(
//                         margin: EdgeInsets.symmetric(
//                           horizontal: 10,
//                           vertical: 12,
//                         ),
//                         width: context.width / 3,
//                         height: 48,
//                         decoration: BoxDecoration(
//                           border: Border.all(
//                             width: 2,
//                             color: Colors.deepOrangeAccent.shade100,
//                           ),
//                           borderRadius: BorderRadius.circular(16),
//                         ),
//                         child: Center(
//                           child: Column(
//                             mainAxisAlignment: MainAxisAlignment.spaceAround,
//                             children: [
//                               Text(
//                                 userInfo.updateUser?.role ?? '',
//                                 style: TextStyle(
//                                   color: Colors.deepOrangeAccent.shade100,
//                                   fontWeight: FontWeight.w600,
//                                   fontSize: 14,
//                                 ),
//                               ),
//                               Text(
//                                 '🩸${userInfo.updateUser?.bloodGroup}',
//                                 style: TextStyles.profiledetailsValue,
//                               ),
//                             ],
//                           ),
//                         ),
//                       ),
//                       Container(
//                         margin: EdgeInsets.symmetric(horizontal: 14),
//                         child: Column(
//                           crossAxisAlignment: CrossAxisAlignment.center,
//                           mainAxisAlignment: MainAxisAlignment.center,
//                           children: [
//                             Row(
//                               mainAxisAlignment: MainAxisAlignment.center,
//                               crossAxisAlignment: CrossAxisAlignment.center,
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     overflow: TextOverflow.ellipsis,
//                                     maxLines: 1,
//                                     '  ${userInfo.updateUser?.name ?? ''}',
//                                     style: TextStyles.profiledetails,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                             Row(
//                               children: [
//                                 Expanded(
//                                   child: Text(
//                                     overflow: TextOverflow.ellipsis,
//                                     maxLines: 1,
//                                     "   ${userInfo.updateUser?.email ?? ''}",
//                                     style: TextStyles.profiledetailsValue,
//                                   ),
//                                 ),
//                               ],
//                             ),
//                           ],
//                         ),
//                       ),
//                       Row(
//                         spacing: 12,
//                         children: [
//                           Expanded(
//                             child: ProfileDetailsCard(
//                               onchange: () {
//                                 context.push(
//                                   UserForm.path,
//                                   extra: {
//                                     'user': userDetails.updateUser,
//                                     'edit': SelectedEditEnum.personalDetails,
//                                   },
//                                 );
//                               },
//                               profileTitle: 'Personal Details',
//                               iconColor1: ColorsTheme.layoutTheme,
//                               iconColor2: ColorsTheme.layoutTheme,
//                               iconColor3: ColorsTheme.layoutTheme,
//                               iconColor4: ColorsTheme.layoutTheme,
//                               icon1: Icons.people,
//                               icon2: Icons.celebration,
//                               icon3: Icons.call,
//                               icon4: Icons.date_range_sharp,
//                               gender: gender.toString(),
//                               dob: dob,
//                               phone: userInfo.updateUser?.phone,
//                               age:
//                                   calculateAge(
//                                     userInfo.updateUser?.dob ?? DateTime.now(),
//                                   ).toString(),
//                             ),
//                           ),
//                           Expanded(
//                             child: ProfileDetailsCard(
//                               onchange: () {
//                                 context.push(
//                                   UserForm.path,
//                                   extra: {
//                                     'user': userDetails.updateUser,
//                                     'edit': SelectedEditEnum.emergencyContact,
//                                   },
//                                 );

//                                 debugPrint('the value enter ');
//                               },
//                               profileTitle: 'Crisis Contact',
//                               iconColor1: Colors.red,
//                               iconColor2: Colors.redAccent,
//                               iconColor3: Colors.white,
//                               iconColor4: Colors.white,
//                               icon1: Icons.person,
//                               icon2: Icons.contact_emergency,
//                               icon3: Icons.abc,
//                               icon4: Icons.access_alarm_sharp,
//                               gender:
//                                   userDetails
//                                       .updateUser
//                                       ?.emergencyContactName ??
//                                   'Not found',

//                               dob:
//                                   userDetails
//                                       .updateUser
//                                       ?.emergencyContactPhone ??
//                                   '-',
//                             ),
//                           ),
//                         ],
//                       ),
//                       AddressCard(
//                         onchange: () {
//                           context.push(
//                             UserForm.path,
//                             extra: {
//                               'user': userDetails.updateUser,
//                               'edit': SelectedEditEnum.personalAddress,
//                             },
//                           );
//                         },
//                         addressCardTitle: 'Personal Address',
//                         addressLine: userDetails.updateUser?.addressLine1 ?? '',
//                         city: userDetails.updateUser?.city ?? "",
//                         state: userDetails.updateUser?.state ?? '',
//                         country: userDetails.updateUser?.country ?? '',
//                       ),
//                     ],
//                   ),
//                 ),
//               ),
//               // profile image section
//               Positioned(
//                 top: topSectionHeight - avatarRadius,
//                 left: 0,
//                 right: 0,
//                 child: Align(
//                   alignment: Alignment.topLeft,
//                   child: Padding(
//                     padding: const EdgeInsets.symmetric(horizontal: 12),
//                     child: GestureDetector(
//                       onTap: () => getUserProfile(),
//                       child: Stack(
//                         children: [
//                           Container(
//                             decoration: BoxDecoration(
//                               color: Colors.amber,
//                               shape: BoxShape.circle,
//                               border: Border.all(width: 3, color: Colors.white),
//                             ),

//                             child: CircleAvatar(
//                               radius: avatarRadius,
//                               backgroundColor: Colors.white,
//                               child: ClipOval(
//                                 child:
//                                     profileImageBase64 != null
//                                         ? Image.memory(
//                                           base64Decode(profileImageBase64),
//                                           fit: BoxFit.cover,
//                                           width: avatarRadius * 2,
//                                           height: avatarRadius * 2,
//                                         )
//                                         : Image.asset(Media.nurseProfileSelect),
//                               ),
//                             ),
//                           ),
//                           //   Positioned(
//                           //     bottom: 0,
//                           //     right: 0,
//                           //     child: GestureDetector(
//                           //       onTap: () {
//                           //         debugPrint('camera click ');

//                           //         getUserProfile();
//                           //       },
//                           //       child: Container(
//                           //         width: 32,
//                           //         height: 32,
//                           //         decoration: BoxDecoration(
//                           //           shape: BoxShape.circle,
//                           //           color: ColorsTheme.themeColour,
//                           //           border: Border.all(
//                           //             color: Colors.white,
//                           //             width: 2,
//                           //           ),
//                           //         ),
//                           //         child: const Icon(
//                           //           Icons.photo_camera,
//                           //           color: Colors.white,
//                           //           size: 20,
//                           //         ),
//                           //       ),
//                           //     ),
//                           //   ),
//                         ],
//                       ),
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           );
//         },
//       ),
//     );
//   }
// }
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/extension/gender_extension.dart';
import 'package:nurse_care/core/helper/translator.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/modules/appointment_book/widgets/profile_details_card.dart';
import 'package:nurse_care/profile/enums/selected_edit_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:image/image.dart' as img;
import 'package:nurse_care/profile/screen/saved_patient_address.dart';
import 'package:nurse_care/profile/screen/setting_page.dart';
import 'package:nurse_care/profile/screen/user_form.dart';
import 'package:nurse_care/utils/core_utils.dart';

class ProfilePage extends ConsumerStatefulWidget {
  const ProfilePage({super.key});
  static const String path = '/profile';

  @override
  ConsumerState<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends ConsumerState<ProfilePage> {
  File? image;
  String? _base64Image;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(userdetailsProvider.notifier).getUserProfileInfo();
    });
  }

  void openSettings(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true, // Allows the sheet to resize if content grows
      backgroundColor: Colors.transparent, // Keeps our rounded corners visible
      builder: (context) => const SettingPage(),
    );
  }

  Future<void> getUserProfile(bool isTamil) async {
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
            isTamil
                ? "படத்தின் அளவு 1MB க்கும் குறைவாக இருக்க வேண்டும்"
                : "image size should be less than a 1MB",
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
      CoreUtils.showtoast(
        context,
        isTamil ? "படத்தை பதிவேற்றுவதில் பிழை" : "error occur on upload image",
        Colors.red,
      );
      debugPrint(' Error picking image: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final userInfo = ref.watch(userdetailsProvider);
    final userDetails = ref.read(userdetailsProvider);
    final profileImageBase64 = userInfo.updateUser?.profileImageUrl;
    final isLoading = userInfo.isLoading ?? false;
    final emergency = userDetails.updateUser?.emergencyContactName ?? "";
    final basicInfo = userDetails.updateUser?.bloodGroup ?? '';
    final address = userDetails.updateUser?.addressLine1 ?? "";
    final isTamil = ref.watch(languageProvider);
    final asyncName = ref.watch(
      profileNameProvider(userInfo.updateUser?.name ?? ""),
    );
    // Logic for Gender/Age (Unchanged)
    final gender = GenderValue.fromValue(userInfo.updateUser?.gender ?? 0);
    String dob = DateFormat(
      "dd-MM-yyyy",
    ).format(userInfo.updateUser?.dob ?? DateTime.now());

    int calculateAge(DateTime dob) {
      DateTime today = DateTime.now();
      int age = today.year - dob.year;
      if (today.month < dob.month ||
          (today.month == dob.month && today.day < dob.day)) {
        age--;
      }
      return age;
    }

    if (isLoading) {
      return const Scaffold(
        body: Center(child: AppLoader(animation: Media.loader)),
      );
    }

    // ... inside your ProfilePage build method ...

    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFF),
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                // 1. Curved Modern Header
                Container(
                  height: context.height * 0.25,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: ColorsTheme.themeColour,
                    borderRadius: const BorderRadius.only(
                      bottomLeft: Radius.circular(40),
                      bottomRight: Radius.circular(40),
                    ),
                  ),
                  child: SafeArea(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 10,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 20,
                          ), //_headerButton(Icons.arrow_back_ios_new, () {}),
                          Text(
                            isTamil ? "பயனர் சுயவிவரம்" : "User Profile",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          _headerButton(
                            Icons.settings,
                            () => openSettings(context),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),

                // 2. Floating Profile Info
                Positioned(
                  top: context.height * 0.15,
                  left: 20,
                  right: 20,
                  child: InkWell(
                    child: Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          GestureDetector(
                            onTap: () => getUserProfile(isTamil),
                            child: CircleAvatar(
                              radius: 55,
                              backgroundColor: ColorsTheme.themeColour
                                  .withOpacity(0.1),
                              backgroundImage:
                                  profileImageBase64 != null
                                      ? MemoryImage(
                                        base64Decode(profileImageBase64),
                                      )
                                      : null,
                              child:
                                  profileImageBase64 == null
                                      ? Icon(
                                        Icons.person,
                                        size: 50,
                                        color: ColorsTheme.themeColour,
                                      )
                                      : null,
                            ),
                          ),
                          SizedBox(height: 15),
                          Text(
                            asyncName.value ?? userInfo.updateUser?.name ?? '',
                            style: const TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            userInfo.updateUser?.email ?? '',
                            style: TextStyle(
                              color: Colors.grey[500],
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 15),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              _infoTile(
                                isTamil ? "வயது" : "Age",
                                calculateAge(
                                  userInfo.updateUser?.dob ?? DateTime.now(),
                                ).toString(),
                              ),
                              _verticalDivider(),
                              _infoTile(
                                isTamil ? 'இரத்தக்' : "Blood",
                                userInfo.updateUser?.bloodGroup ?? '--',
                              ),
                              _verticalDivider(),
                              _infoTile(
                                isTamil ? "பாலினம்" : "Gender",
                                isTamil
                                    ? gender.name.genderToTamil()
                                    : gender.name.toString(),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            // 3. Spacing for the positioned card
            SizedBox(height: context.height * 0.22),

            // 4. Details Section
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    isTamil ? "பொது விவரங்கள்" : "General Details",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  // Personal Details Card
                  _menuItem(
                    isFilled: !basicInfo.isEmpty,
                    icon: Icons.person_search_rounded,
                    color: Colors.blue,
                    title: isTamil ? "தனிப்பட்ட விவரங்கள்" : "Personal Details",
                    onTap:
                        () => context.push(
                          UserForm.path,
                          extra: {
                            'user': userDetails.updateUser,
                            'edit': SelectedEditEnum.personalDetails,
                          },
                        ),
                  ),
                  basicInfo.isEmpty
                      ? SizedBox(height: 0)
                      : SizedBox(height: 10),
                  basicInfo.isEmpty
                      ? Text(
                        isTamil
                            ? "இந்த பகுதியை நிரப்பவும்"
                            : "Please fill this section",
                        style: TextStyle(
                          fontFamily: "Poppins",
                          color: Colors.redAccent.withOpacity(0.8),
                        ),
                      )
                      : SizedBox(),
                  // Crisis Contact Card
                  basicInfo.isEmpty
                      ? SizedBox(height: 10)
                      : SizedBox(height: 10),
                  _menuItem(
                    isFilled: !emergency.isEmpty,
                    icon: Icons.emergency_rounded,
                    color: Colors.redAccent,
                    title: isTamil ? "அவசர தொடர்பு" : "Emergency Contact",
                    onTap:
                        () => context.push(
                          UserForm.path,
                          extra: {
                            'user': userDetails.updateUser,
                            'edit': SelectedEditEnum.emergencyContact,
                          },
                        ),
                  ),
                  emergency.isEmpty
                      ? Center(
                        child: Text(
                          isTamil
                              ? "இந்த பகுதியை நிரப்பவும்"
                              : "Please fill this section",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            color: Colors.redAccent.withOpacity(0.8),
                          ),
                        ),
                      )
                      : SizedBox(),

                  const SizedBox(height: 20),
                  Text(
                    isTamil ? "சேமித்த முகவரி" : "Saved Address",
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 15),

                  AddressCard(
                    isTamil: isTamil,
                    isFilled: !address.isEmpty,
                    onchange:
                        () => context.push(
                          UserForm.path,
                          extra: {
                            'user': userDetails.updateUser,
                            'edit': SelectedEditEnum.personalAddress,
                          },
                        ),
                    addressCardTitle:
                        isTamil ? 'முதன்மை குடியிருப்பு' : 'Primary Residence',
                    addressLine: userDetails.updateUser?.addressLine1 ?? '',
                    city: userDetails.updateUser?.city ?? "",
                    state: userDetails.updateUser?.state ?? '',
                    country: userDetails.updateUser?.country ?? '',
                  ),
                  const SizedBox(height: 10),
                  address.isEmpty
                      ? Center(
                        child: Text(
                          isTamil
                              ? "இந்த பகுதியை நிரப்பவும்"
                              : "Please fill this section",
                          style: TextStyle(
                            fontFamily: "Poppins",
                            color: Colors.redAccent.withOpacity(0.8),
                          ),
                        ),
                      )
                      : SizedBox(),
                ],
              ),
            ),
            SizedBox(height: 300, child: ManageAddressesPage()),
            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  // --- Helpers for the Modern Classic Template ---

  Widget _headerButton(IconData icon, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.2),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(icon, color: Colors.white, size: 20),
      ),
    );
  }

  Widget _infoTile(String label, String value) {
    return Column(
      children: [
        Text(label, style: TextStyle(color: Colors.grey[400], fontSize: 12)),
        Text(
          value,
          style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
        ),
      ],
    );
  }

  Widget _verticalDivider() {
    return Container(
      height: 30,
      width: 1,
      color: Colors.grey[200],
      margin: const EdgeInsets.symmetric(horizontal: 20),
    );
  }

  Widget _menuItem({
    required IconData icon,
    required Color color,
    required String title,
    required VoidCallback onTap,
    bool isFilled = false,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border:
              !isFilled
                  ? Border.all(color: Colors.redAccent.withOpacity(0.6))
                  : null,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(color: Colors.black.withOpacity(0.02), blurRadius: 10),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),

              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 15),
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 15),
            ),
            const Spacer(),
            const Icon(Icons.arrow_forward_ios, size: 14, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget AddressCard({
    bool isTamil = false,
    required VoidCallback onchange,
    required String addressCardTitle,
    required String addressLine,
    required String city,
    required String state,
    required String country,
    bool isFilled = false,
  }) {
    return GestureDetector(
      onTap: onchange,
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(24),
          border:
              !isFilled
                  ? Border.all(color: Colors.redAccent.withOpacity(0.6))
                  : null,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.03),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange.withOpacity(0.1),
                borderRadius: BorderRadius.circular(15),
              ),
              child: const Icon(
                Icons.location_on_rounded,
                color: Colors.orange,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    addressCardTitle,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: Colors.blueGrey,
                    ),
                  ),
                  const SizedBox(height: 4),
                  isTamil
                      ? SizedBox()
                      : Text(
                        "$addressLine, $city",
                        style: const TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF2D3142),
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                  isTamil
                      ? SizedBox()
                      : Text(
                        "$state, $country",
                        style: TextStyle(fontSize: 13, color: Colors.grey[500]),
                      ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }
}
