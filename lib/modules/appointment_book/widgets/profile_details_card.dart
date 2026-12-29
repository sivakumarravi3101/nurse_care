import 'package:flutter/material.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';

class ProfileDetailsCard extends StatelessWidget {
  final String? gender;
  final String? dob;
  final String? phone;
  final String? age;
  final IconData? icon1;
  final IconData? icon2;
  final IconData? icon3;
  final IconData? icon4;
  final Color? iconColor1;
  final Color? iconColor2;
  final Color? iconColor3;
  final Color? iconColor4;
  final String? profileTitle;
  final void Function()? onchange;
  const ProfileDetailsCard({
    super.key,
    this.age,
    this.dob,
    this.gender,
    this.phone,
    this.icon1,
    this.icon2,
    this.icon3,
    this.icon4,
    this.iconColor1,
    this.iconColor2,
    this.iconColor3,
    this.iconColor4,
    this.profileTitle,
    this.onchange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width / 2,
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey, offset: Offset(1, 2), blurRadius: 0.8),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text('$profileTitle', style: TextStyles.profileCardTitle),
                SizedBox(height: 4),
                GestureDetector(
                  onTap: onchange,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ColorsTheme.elevatedButtonColor,
                    ),
                    child: InkWell(child: Icon(Icons.edit, size: 16)),
                  ),
                ),
              ],
            ),
            SizedBox(height: 4),
            Expanded(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  Column(
                    spacing: 6,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (icon1 != null) Icon(icon1, color: iconColor1),
                      if (icon2 != null) Icon(icon2, color: iconColor2),
                      if (icon3 != null) Icon(icon3, color: iconColor3),
                      if (icon4 != null) Icon(icon4, color: iconColor4),
                    ],
                  ),
                  Column(
                    spacing: 8,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        ' ${gender.toString().split('.').last}',
                        style: TextStyles.profiledetailsValue,
                      ),
                      Text(dob ?? '', style: TextStyles.profiledetailsValue),
                      Text(phone ?? '', style: TextStyles.profiledetailsValue),
                      Text(age ?? '', style: TextStyles.profiledetailsValue),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AddressCard extends StatelessWidget {
  final String? addressCardTitle;
  final String? addressLine;
  final String? city;
  final String? state;
  final String? country;
  final void Function()? onchange;
  const AddressCard({
    super.key,
    this.addressCardTitle,
    this.addressLine,
    this.city,
    this.country,
    this.state,
    this.onchange,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      width: context.width,
      height: 154,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.grey, offset: Offset(1, 2), blurRadius: 0.8),
        ],
      ),
      child: Column(
        spacing: 6,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,

              children: [
                Text('$addressCardTitle', style: TextStyles.profileCardTitle),
                SizedBox(height: 4),
                GestureDetector(
                  onTap: onchange,
                  child: Container(
                    width: 24,
                    height: 24,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: ColorsTheme.elevatedButtonColor,
                    ),
                    child: Icon(Icons.edit, size: 16),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 2,
              children: [
                Icon(Icons.location_searching, color: ColorsTheme.layoutTheme),
                Expanded(
                  child: Text(
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    '$addressLine ',
                    style: TextStyles.profiledetailsValue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.location_city, color: ColorsTheme.layoutTheme),
                Expanded(
                  child: Text(
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    '$city ',
                    style: TextStyles.profiledetailsValue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.area_chart_sharp, color: ColorsTheme.layoutTheme),
                Expanded(
                  child: Text(
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    '$state ',
                    style: TextStyles.profiledetailsValue,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              spacing: 8,
              children: [
                Icon(Icons.location_pin, color: ColorsTheme.layoutTheme),
                Expanded(
                  child: Text(
                    overflow: TextOverflow.ellipsis,
                    maxLines: 1,
                    '$country ',
                    style: TextStyles.profiledetailsValue,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
