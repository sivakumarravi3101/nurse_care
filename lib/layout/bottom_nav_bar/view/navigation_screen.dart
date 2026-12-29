import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/admin/view/admin_dashboard.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/admin/view/admin_profile_page.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/screen/nurse_request_form.dart';
import 'package:nurse_care/core/common/widgets/no_internet_connection.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/layout/bottom_nav_bar/sections/botton_navigatiobbar_content.dart';
import 'package:nurse_care/modules/appointment_book/view/nurse_book.dart';
import 'package:nurse_care/modules/constant/user_role.dart';
import 'package:nurse_care/notification/notification_view.dart';
import 'package:nurse_care/nurse/view/home_view.dart';
import 'package:nurse_care/nurse/view/nurse_profile_screen.dart';
import 'package:nurse_care/nurse/view/schedule_screen.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';
import 'package:nurse_care/utils/navigation_utils.dart';
import 'package:nurse_care/utils/network_utils.dart';

class NavigationScreen extends ConsumerStatefulWidget {
  const NavigationScreen({required this.state, required this.child, super.key});

  final GoRouterState state;
  final Widget child;

  @override
  ConsumerState<NavigationScreen> createState() => _NavigationScreenState();
}

class _NavigationScreenState extends ConsumerState<NavigationScreen> {
  final _isConnected = ValueNotifier<bool>(true);
  GlobalKey familyKey = GlobalKey();
  late StreamSubscription _connectivitySubscription;
  bool _hasInternet = true;

  @override
  void initState() {
    super.initState();
    _initConnectivity();

    _connectivitySubscription = Connectivity().onConnectivityChanged.listen((
      results,
    ) {
      // 1. Check if there is any active connection
      final hasConnection = results.any((r) => r != ConnectivityResult.none);

      // 2. Update the ValueNotifier so the UI actually rebuilds
      if (mounted) {
        _isConnected.value = hasConnection;
        setState(() => _hasInternet = hasConnection);
      }
    });
  }

  Future<void> _initConnectivity() async {
    final results = await Connectivity().checkConnectivity();
    final hasConnection = results.any((r) => r != ConnectivityResult.none);

    if (mounted) {
      _isConnected.value = hasConnection;
      setState(() => _hasInternet = hasConnection);
    }
  }

  // Update this to actually check the network status
  void _initialization() async {
    final results = await Connectivity().checkConnectivity();
    final hasConnection = results.any((r) => r != ConnectivityResult.none);
    _isConnected.value = hasConnection;
  }

  @override
  void dispose() {
    _connectivitySubscription.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final role = Appcontext.instance.userRole;
    var activeIndex = NavigationUtils.activeIndex(widget.state);
    final String location = widget.state.uri.path;
    print("Current Active Index: $activeIndex");
    print("location Active Index: $location");
    if (location == NurseBooking.path ||
        location == ScheduleScreen.path ||
        location == AdminHomeScreen.path) {
      activeIndex = 1;
    } else if (location == ProfilePage.path ||
        location == NurseProfileScreen.path ||
        location == AdminProfilePage.path) {
      activeIndex = 2;
    }
    return PopScope(
      canPop: activeIndex == 0,
      onPopInvokedWithResult: (didPop, result) {
        // If the pop already happened (meaning canPop was true), do nothing.
        if (didPop) return;

        // If we reach here, it means canPop was false (we are on tab 1 or 2).
        // So, we redirect to the home tab instead of closing the app.
        DashboardProvider.instance.changeIndex(0);

        if (role == UserRole.patient) {
          context.go(PatientHomeScreen.path);
        } else if (role == UserRole.nurse) {
          context.go(DashboardScreen.path);
        } else {
          context.go(AdminDashboardScreen.path);
        }
      },
      child: ValueListenableBuilder<bool>(
        valueListenable: _isConnected,
        builder: (_, isConnected, __) {
          return AnimatedSwitcher(
            duration: const Duration(
              milliseconds: 500,
            ), // Smooth 0.5s transition
            switchInCurve: Curves.easeIn,
            switchOutCurve: Curves.easeOut,
            child:
                isConnected
                    ? Scaffold(
                      key: NavigationUtils.scaffoldKey,
                      body: widget.child,
                      bottomNavigationBar: SafeArea(
                        child: BottomNavigationBarContent(
                          activeIndex: activeIndex,
                        ),
                      ),
                    )
                    : NoInternetConnection(
                      key: const ValueKey(
                        'no_internet',
                      ), // Key is required for AnimatedSwitcher
                      isAppBar: false,
                      onPressed: _initialization,
                    ),
          );
        },
      ),
    );
  }
}
