import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:nurse_care/core/style/text.dart';

class Entryfield extends StatelessWidget {
  final String? hintText;
  final Icon? prefixIcon;
  final Icon? suffixIcon;
  final bool? obsecureText;
  final IconButton? iconButton;
  final TextInputType? keyBoardtype;
  final String? Function(String?)? validator;
  final TextEditingController? controller;
  final List<TextInputFormatter>? inputFormatters;
  final EdgeInsetsGeometry? contentPadding;
  final double? entryFieldRadius;
  final FocusNode? initialFocusNode;
  final FocusNode? nextFocusNode;
  final int maxLines;
  final String? labelText;
  final bool readOnly;
  const Entryfield({
    super.key,
    this.hintText,
    this.prefixIcon,
    this.obsecureText,
    this.suffixIcon,
    this.iconButton,
    this.keyBoardtype,
    this.validator,
    this.controller,
    this.inputFormatters,
    this.contentPadding,
    this.entryFieldRadius = 20,
    this.maxLines = 1,
    this.initialFocusNode,
    this.nextFocusNode,
    this.labelText,
    this.readOnly = false,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      readOnly: readOnly,
      focusNode: initialFocusNode,
      onFieldSubmitted: (value) {
        FocusScope.of(context).requestFocus(nextFocusNode);
      },
      maxLines: maxLines,
      inputFormatters: inputFormatters,
      obscureText: obsecureText ?? false,
      controller: controller,
      keyboardType: keyBoardtype,
      validator: validator,
      decoration: InputDecoration(
        labelText: labelText,
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.red, width: 2),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(20),
          borderSide: BorderSide(color: Colors.redAccent, width: 2),
        ),
        contentPadding: contentPadding,
        suffixIcon: suffixIcon,
        suffix: iconButton,
        hintText: hintText,
        hintStyle: TextStyles.entryFieldHintTextStyle,
        prefixIcon: prefixIcon,
        disabledBorder: UnderlineInputBorder(borderSide: BorderSide.none),
        border: InputBorder.none,
        focusedBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.shade300,
            strokeAlign: 2,
            width: 2,
          ),
          borderRadius: BorderRadius.all(Radius.circular(20)),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide: BorderSide(
            color: Colors.grey.shade300,
            strokeAlign: 2,
            width: 2,
          ),
          borderRadius: BorderRadius.all(
            Radius.circular(entryFieldRadius ?? 20),
          ),
        ),
      ),
    );
  }
}
