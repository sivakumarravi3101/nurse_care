import 'package:flutter/material.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';

class UserRoleSelectScreen extends StatelessWidget {
  final Color containerColor;
  final Color borderColor;
  final String roleImage;
  final String role;
  final Color iconColor;
  final bool textColor;
  const UserRoleSelectScreen({
    super.key,
    required this.borderColor,
    required this.containerColor,
    required this.role,
    required this.roleImage,
    required this.iconColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    TextStyle patientTextColor = TextStyles.commonTitleStyle.copyWith(
      color: ColorsTheme.themeColour,
    );
    return Container(
      margin: EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: containerColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor, width: 4),
      ),

      height: 270,
      width: context.width / 2,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 20,
        children: [
          SizedBox(),
          Image.asset(roleImage, color: iconColor, scale: 3),
          Text(
            role,
            style: textColor ? patientTextColor : TextStyles.commonTitleStyle,
          ),
        ],
      ),
    );
  }
}
