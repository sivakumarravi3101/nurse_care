import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appointment/screen/nurse_request_form.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/utils/core_utils.dart';

class NurseCard extends ConsumerWidget {
  final String? name, email, profileImage;
  final String? expirence;
  final String? qualification;
  final String? specialization;
  final void Function()? ontap;
  const NurseCard({
    super.key,
    required this.email,
    required this.name,
    required this.profileImage,
    this.expirence,
    this.qualification,
    this.specialization,
    this.ontap,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        boxShadow: [
          BoxShadow(
            color: Colors.white10,
            offset: Offset(0.5, 0.8),
            blurStyle: BlurStyle.outer,
          ),
        ],
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: context.height / 3,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: ColorsTheme.themeColour,
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(22),
              child:
                  profileImage != null
                      ? Image.memory(
                        base64Decode(profileImage ?? ""),
                        fit: BoxFit.cover,
                        width: double.infinity,
                      )
                      : Image.asset(Media.nurseNotFound),
            ),
          ),
          SizedBox(height: 10),
          _detailsContainer(context, ref),
        ],
      ),
    );
  }

  Widget _detailsContainer(BuildContext context, WidgetRef ref) {
    return Container(
      color: Colors.transparent,
      width: context.width,
      child: Padding(
        padding: const EdgeInsets.all(14.0),
        child: Column(
          spacing: 10,
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Text(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        "${name ?? ""}-(${qualification ?? ""}) ",
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        expirence ?? 'Nil',
                        style: TextStyle(fontSize: 18, color: Colors.grey),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ],
            ),

            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 6,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        email ?? '',
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        specialization ?? 'Nurse Care',
                        style: TextStyle(fontSize: 16),
                        textAlign: TextAlign.start,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: RatingBar.builder(
                      initialRating: 3,
                      minRating: 1,
                      direction: Axis.horizontal,
                      allowHalfRating: true,
                      glow: true,
                      itemSize: 26,
                      itemCount: 5,
                      itemPadding: EdgeInsets.symmetric(horizontal: 4.0),
                      itemBuilder:
                          (context, _) => Icon(
                            Icons.medication_liquid_sharp,
                            color: Colors.amber,
                            size: 12,
                          ),
                      onRatingUpdate: (rating) {
                        print(rating);
                      },
                    ),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '4.8/5.0 Stars',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
                ),
                GestureDetector(
                  onTap: () async {
                    await LocationService.updateUserLocation();
                    final result =
                        await ref
                            .read(authProvider.notifier)
                            .isUserCompleteInfo();
                    if (result == false) {
                      CoreUtils.showProfileIncompleteDialog(
                        context,
                        onConfirm: () {
                          context.push(ProfilePage.path);
                        },
                      );
                      return;
                    }
                    context.push(NurseRequestForm.path);
                  },
                  child: InkWell(
                    onTap: ontap,
                    child: Container(
                      decoration: BoxDecoration(
                        color: ColorsTheme.elevatedButtonColor,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.white10),
                      ),
                      width: context.width / 3,
                      height: 26,
                      child: Center(
                        child: Text(
                          'Book Now',
                          style: TextStyles.onboardingContents,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
