import 'package:flutter/material.dart';
import 'package:nurse_care/layout/bottom_nav_bar/sections/bottom_bar_section.dart';

class BottomNavigationBarContent extends StatefulWidget {
  const BottomNavigationBarContent({super.key, required this.activeIndex});

  final int activeIndex;

  @override
  State<BottomNavigationBarContent> createState() =>
      _BottomNavigationBarContentState();
}

class _BottomNavigationBarContentState
    extends State<BottomNavigationBarContent> {
  @override
  Widget build(BuildContext context) {
    return BottomBarSection(activeIndex: widget.activeIndex);
  }
}
