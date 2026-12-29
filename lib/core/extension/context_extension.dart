import 'package:flutter/material.dart';

extension ContextExtension on BuildContext {
  ThemeData get theme => Theme.of(this);
  MediaQueryData get mediaQuery => MediaQuery.of(this);
  Size get size => MediaQuery.sizeOf(this);
  double get width => size.width;

  double get height => size.height;

  double get bottomHeight => mediaQuery.viewInsets.bottom;

  double get topHeight => mediaQuery.viewPadding.top;
}
