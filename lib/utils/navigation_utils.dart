import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

abstract class NavigationUtils {
  const NavigationUtils();

  static final scaffoldKey = GlobalKey<ScaffoldState>();

  static int activeIndex(GoRouterState state) {
    return switch (state.fullPath) {
      // HomeView.path => 0,
      // ToolsListView.path => 1,
      // AnalysisView.path => 2,
      // ProfileView.path => 3,
      _ => 0,
    };
  }
}
