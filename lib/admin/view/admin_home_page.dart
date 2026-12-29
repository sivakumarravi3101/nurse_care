// import 'dart:ui';

// import 'package:flutter/material.dart';
// import 'package:flutter_riverpod/flutter_riverpod.dart';
// import 'package:go_router/go_router.dart';
// import 'package:intl/intl.dart';
// import 'package:nurse_care/admin/view/nurse_request_assign.dart';
// import 'package:nurse_care/appcontext.dart';
// import 'package:nurse_care/appointment/model/appointment.dart';
// import 'package:nurse_care/appointment/provider/appointment_provider.dart';
// import 'package:nurse_care/auth/models/user.dart';
// import 'package:nurse_care/auth/screen/login_screen.dart';
// import 'package:nurse_care/core/common/widgets/app_loader.dart';
// import 'package:nurse_care/core/extension/context_extension.dart';
// import 'package:nurse_care/core/res/media.dart';
// import 'package:nurse_care/core/style/colors.dart';
// import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
// import 'package:nurse_care/modules/constant/priority.dart';
// import 'package:nurse_care/nurse/enum/status_enum.dart';
// import 'package:nurse_care/profile/provider/user_details_provider.dart';

// class AdminHomeScreen extends ConsumerStatefulWidget {
//   const AdminHomeScreen({super.key});
//   static const String path = "/admin_home_page";

//   @override
//   ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
// }

// class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
//   @override
//   void initState() {
//     // TODO: implement initState
//     super.initState();
//     WidgetsBinding.instance.addPostFrameCallback((_) async {
//       await ref.read(appointmentProvider.notifier).getAppointmentsForAdmin();
//       await ref
//           .read(userdetailsProvider.notifier)
//           .updateFcmToken(Appcontext.instance.fcmToken ?? "");
//     });
//   }

//   @override
//   Widget build(BuildContext context) {
//     final state = ref.watch(appointmentProvider);
//     final isLoading = state.isLoading ?? false;
//     final appointments = state.appointmentList ?? [];
//     appointments.sort((a, b) {
//       if (a.priority == Priority.Urgent.name &&
//           b.priority != Priority.Urgent.name) {
//         return -1;
//       }
//       // If 'b' is urgent and 'a' is not, 'b' comes first (1)
//       if (b.priority == Priority.Urgent.name &&
//           a.priority != Priority.Urgent.name) {
//         return 1;
//       }
//       // If both are urgent or neither are, maintain their relative order (0)
//       return 0;
//     });
//     final patients = state.patients ?? {};

//     return Scaffold(
//       appBar: AppBar(
//         actions: [
//           IconButton(
//             onPressed: () async {
//               await Appcontext.instance.clearUserRole();
//               await Appcontext.instance.setUserSignInTrue(false);
//               DashboardProvider.instance.changeIndex(0);
//               context.go(LoginScreen.path);
//             },
//             icon: Icon(Icons.logout_sharp, color: Colors.white),
//           ),
//         ],
//         automaticallyImplyLeading: false,
//         centerTitle: true,
//         backgroundColor: ColorsTheme.themeColour,
//         title: const Text(
//           'Care Requests',
//           style: TextStyle.new(color: Colors.white),
//         ),
//       ),
//       // floatingActionButton: FloatingActionButton.extended(
//       //   onPressed: () {
//       //     // No action logic yet
//       //   },
//       //   label: const Text('Create Request'),
//       //   icon: const Icon(Icons.add),
//       // ),
//       body:
//           appointments.isEmpty
//               ? Container(
//                 height: context.height,
//                 width: context.width,
//                 decoration: const BoxDecoration(
//                   gradient: LinearGradient(
//                     begin: Alignment.topLeft,
//                     end: Alignment.bottomRight,
//                     colors: [
//                       Color(0xFF067F8C), // Your brand teal
//                       Color(0xFF0F172A), // Dark slate
//                     ],
//                   ),
//                 ),
//                 child: Center(
//                   child: Column(
//                     mainAxisAlignment: MainAxisAlignment.center,
//                     children: [
//                       // 1. Icon with a soft glow/background
//                       Container(
//                         padding: const EdgeInsets.all(30),
//                         decoration: BoxDecoration(
//                           color: Colors.white.withOpacity(0.05),
//                           shape: BoxShape.circle,
//                           border: Border.all(
//                             color: Colors.white.withOpacity(0.1),
//                             width: 2,
//                           ),
//                         ),
//                         child: const Icon(
//                           Icons.calendar_today_outlined,
//                           size: 60,
//                           color: Colors.white54,
//                         ),
//                       ),
//                       const SizedBox(height: 24),

//                       // 2. Main Title
//                       const Text(
//                         "All Caught Up!",
//                         style: TextStyle(
//                           color: Colors.white,
//                           fontSize: 24,
//                           fontWeight: FontWeight.bold,
//                           letterSpacing: 1.1,
//                         ),
//                       ),
//                       const SizedBox(height: 12),

//                       // 3. Sub-description
//                       Text(
//                         "There are no active appointments to manage\nat the moment.",
//                         textAlign: TextAlign.center,
//                         style: TextStyle(
//                           color: Colors.white.withOpacity(0.6),
//                           fontSize: 15,
//                           height: 1.5,
//                         ),
//                       ),
//                       const SizedBox(height: 32),

//                       // 4. Subtle Refresh Button (Optional but useful for Admin)
//                       OutlinedButton.icon(
//                         onPressed: () {
//                           // Trigger your provider refresh logic here
//                         },
//                         style: OutlinedButton.styleFrom(
//                           foregroundColor: Colors.white,
//                           side: BorderSide(
//                             color: Colors.white.withOpacity(0.2),
//                           ),
//                           shape: RoundedRectangleBorder(
//                             borderRadius: BorderRadius.circular(12),
//                           ),
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 24,
//                             vertical: 12,
//                           ),
//                         ),
//                         icon: const Icon(Icons.refresh, size: 20),
//                         label: GestureDetector(
//                           onTap: () async {
//                             await ref
//                                 .read(appointmentProvider.notifier)
//                                 .getAppointmentsForAdmin();
//                           },
//                           child:
//                               isLoading
//                                   ? AppLoader(animation: Media.loader)
//                                   : Text("Refresh Dashboard"),
//                         ),
//                       ),
//                     ],
//                   ),
//                 ),
//               )
//               : isLoading
//               ? Center(child: AppLoader(animation: Media.loader))
//               : RefreshIndicator(
//                 onRefresh: () async {
//                   await ref
//                       .read(appointmentProvider.notifier)
//                       .getAppointmentsForAdmin();
//                 },
//                 child: Stack(
//                   children: [
//                     Container(
//                       decoration: const BoxDecoration(
//                         gradient: LinearGradient(
//                           begin: Alignment.topLeft,
//                           end: Alignment.bottomRight,
//                           colors: [
//                             Color.fromARGB(209, 6, 127, 140),
//                             Color(0xFF0F172A), // dark slate
//                           ],
//                         ),
//                       ),
//                       child: ListView.builder(
//                         padding: const EdgeInsets.all(16),
//                         itemCount: appointments.length,
//                         itemBuilder: (context, index) {
//                           final appointment = appointments[index];
//                           final patient = patients[appointment.patientId];
//                           return Padding(
//                             padding: const EdgeInsets.only(bottom: 12),
//                             child: CareRequestCard(
//                               request: appointment,
//                               patientName: patient,
//                             ),
//                           );
//                         },
//                       ),
//                     ),
//                   ],
//                 ),
//               ),
//     );
//   }
// }

// /// Care Request Card
// class CareRequestCard extends StatelessWidget {
//   final Appointment request;
//   final AppUser? patientName;
//   const CareRequestCard({super.key, required this.request, this.patientName});

//   static const brandColor = Color.fromARGB(209, 6, 127, 140);
//   String formatDateTime(DateTime dt) {
//     return DateFormat("dd MMM  hh:mm a").format(dt);
//   }

//   @override
//   Widget build(BuildContext context) {
//     final statusEnum = AppointmentStatusX.fromValue(request.status);
//     return GestureDetector(
//       onTap: () {
//         context.push(
//           RequestDetailAssignNurseScreen.path,
//           extra: {
//             "user": patientName,
//             "book": request,
//             "id": request.appointmentId,
//           },
//         );
//       },
//       child: ClipRRect(
//         borderRadius: BorderRadius.circular(20),
//         child: BackdropFilter(
//           filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
//           child: Container(
//             decoration: BoxDecoration(
//               color: Colors.white.withOpacity(0.18),
//               borderRadius: BorderRadius.circular(20),
//               border: Border.all(color: Colors.white.withOpacity(0.25)),
//             ),
//             padding: const EdgeInsets.all(16),
//             child: Stack(
//               children: [
//                 Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   children: [
//                     Text(
//                       patientName?.name ?? "Unknown",
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 16,
//                         fontWeight: FontWeight.w600,
//                         letterSpacing: 0.2,
//                       ),
//                     ),
//                     const SizedBox(height: 10),
//                     Text(
//                       request.priority ?? "",
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.85),
//                         fontSize: 14,
//                       ),
//                     ),
//                     const SizedBox(height: 6),
//                     Text(
//                       formatDateTime(
//                         request.appointmentTimeFrom ?? DateTime.now(),
//                       ),
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.65),
//                         fontSize: 13,
//                       ),
//                     ),
//                   ],
//                 ),
//                 Positioned(
//                   top: 0,
//                   right: 0,
//                   child: StatusBadge(status: statusEnum),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }

// /// Status Badge Widget
// class StatusBadge extends StatelessWidget {
//   final AppointmentStatus status;

//   const StatusBadge({super.key, required this.status});

//   static const brandColor = Color.fromARGB(209, 6, 127, 140);

//   @override
//   Widget build(BuildContext context) {
//     final label = switch (status) {
//       AppointmentStatus.created => 'Pending',
//       AppointmentStatus.assignedByAdmin => 'Assigned',
//       AppointmentStatus.acceptedByNurse => 'Accepted',
//       AppointmentStatus.completed => 'Completed',
//       _ => 'Reject',
//     };

//     final color = switch (status) {
//       AppointmentStatus.created => Colors.orangeAccent,
//       AppointmentStatus.assignedByAdmin => brandColor,
//       AppointmentStatus.acceptedByNurse => Colors.blueAccent,
//       AppointmentStatus.completed => Colors.greenAccent,
//       _ => Colors.grey,
//     };

//     return Container(
//       padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//       decoration: BoxDecoration(
//         color: color.withOpacity(0.25),
//         borderRadius: BorderRadius.circular(14),
//         border: Border.all(color: color.withOpacity(0.6)),
//       ),
//       child: Text(
//         label,
//         style: const TextStyle(
//           color: Colors.white,
//           fontSize: 12,
//           fontWeight: FontWeight.w600,
//         ),
//       ),
//     );
//   }
// }

import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/admin/view/admin_notification_view.dart';
import 'package:nurse_care/admin/view/nurse_request_assign.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/provider/appointment_provider.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/modules/constant/priority.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';

// ─── Filter enum ─────────────────────────────────────────────────────────────

enum AdminAppointmentFilter { all, pending, assigned, nurseRejected }

extension AdminAppointmentFilterX on AdminAppointmentFilter {
  String get label {
    switch (this) {
      case AdminAppointmentFilter.all:
        return 'All';
      case AdminAppointmentFilter.pending:
        return 'Pending';
      case AdminAppointmentFilter.assigned:
        return 'Assigned';
      case AdminAppointmentFilter.nurseRejected:
        return 'Nurse Rejected';
    }
  }

  bool matches(AppointmentStatus status) {
    switch (this) {
      case AdminAppointmentFilter.all:
        return true;
      case AdminAppointmentFilter.pending:
        return status == AppointmentStatus.created;
      case AdminAppointmentFilter.assigned:
        return status == AppointmentStatus.assignedByAdmin;
      case AdminAppointmentFilter.nurseRejected:
        return status == AppointmentStatus.rejectedByNurse;
    }
  }
}

// ─── Screen ──────────────────────────────────────────────────────────────────

class AdminHomeScreen extends ConsumerStatefulWidget {
  const AdminHomeScreen({super.key});
  static const String path = "/admin_home_page";

  @override
  ConsumerState<AdminHomeScreen> createState() => _AdminHomeScreenState();
}

class _AdminHomeScreenState extends ConsumerState<AdminHomeScreen> {
  AdminAppointmentFilter _selectedFilter = AdminAppointmentFilter.all;
  final TextEditingController _searchController = TextEditingController();
  String _searchQuery = '';

  //static const _gradientColors = [Color(0xFF067F8C), Color(0xFF0F172A)];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await ref.read(appointmentProvider.notifier).getAppointmentsForAdmin();
      await ref
          .read(userdetailsProvider.notifier)
          .updateFcmToken(Appcontext.instance.fcmToken ?? "");
    });

    _searchController.addListener(() {
      setState(() {
        _searchQuery = _searchController.text.trim().toLowerCase();
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // ── sort: urgent first, then by createdAt desc
  List<Appointment> _sortedAndFiltered(
    List<Appointment> appointments,
    Map<String, AppUser?> patients,
  ) {
    final sorted = [...appointments];
    sorted.sort((a, b) {
      final aUrgent = a.priority == Priority.Urgent.name;
      final bUrgent = b.priority == Priority.Urgent.name;
      if (aUrgent && !bUrgent) return -1;
      if (!aUrgent && bUrgent) return 1;
      final aTime = a.createdAt ?? DateTime(2000);
      final bTime = b.createdAt ?? DateTime(2000);
      return bTime.compareTo(aTime);
    });

    return sorted.where((appt) {
      final status = AppointmentStatusX.fromValue(appt.status);

      // filter tab
      if (!_selectedFilter.matches(status)) return false;

      // search
      if (_searchQuery.isNotEmpty) {
        final patient = patients[appt.patientId];
        final name = patient?.name?.toLowerCase() ?? '';
        final care = appt.typeOfCare?.toLowerCase() ?? '';
        if (!name.contains(_searchQuery) && !care.contains(_searchQuery)) {
          return false;
        }
      }

      return true;
    }).toList();
  }

  int _countForFilter(
    List<Appointment> appointments,
    AdminAppointmentFilter filter,
  ) {
    return appointments
        .where((a) => filter.matches(AppointmentStatusX.fromValue(a.status)))
        .length;
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(appointmentProvider);
    final isLoading = state.isLoading ?? false;
    final allAppointments = state.appointmentList ?? [];
    final patients = state.patients ?? {};

    final filtered = _sortedAndFiltered(allAppointments, patients);

    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: _buildAppBar(),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: ColorsTheme.adminPageBackground,
          ),
        ),
        child:
            isLoading
                ? Center(child: AppLoader(animation: Media.loader))
                : RefreshIndicator(
                  color: const Color(0xFF067F8C),
                  backgroundColor: Colors.white,
                  onRefresh: () async {
                    await ref
                        .read(appointmentProvider.notifier)
                        .getAppointmentsForAdmin();
                  },
                  child: CustomScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    slivers: [
                      // search bar
                      SliverToBoxAdapter(child: _buildSearchBar()),

                      // filter tabs
                      SliverToBoxAdapter(
                        child: _buildFilterTabs(allAppointments),
                      ),

                      // count label
                      SliverToBoxAdapter(
                        child: _buildCountLabel(filtered.length),
                      ),

                      // list or empty
                      filtered.isEmpty
                          ? SliverFillRemaining(
                            child: _buildEmptyState(isLoading),
                          )
                          : SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            sliver: SliverList(
                              delegate: SliverChildBuilderDelegate((
                                context,
                                index,
                              ) {
                                final appointment = filtered[index];
                                final patient = patients[appointment.patientId];
                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: CareRequestCard(
                                    request: appointment,
                                    patientName: patient,
                                  ),
                                );
                              }, childCount: filtered.length),
                            ),
                          ),
                    ],
                  ),
                ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      automaticallyImplyLeading: false,
      centerTitle: true,
      backgroundColor: const Color(0xFF067F8C),
      elevation: 0,
      title: const Text(
        'Care Requests',
        style: TextStyle(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
      ),
      actions: [
        IconButton(
          tooltip: 'Notifications',
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const AdminNotificationView()),
            );
          },
          icon: const Icon(
            Icons.notifications_outlined,
            color: Colors.white,
            size: 24,
          ),
        ),
        IconButton(
          tooltip: 'Logout',
          onPressed: _handleLogout,
          icon: const Icon(Icons.logout_rounded, color: Colors.white, size: 22),
        ),
      ],
    );
  }

  Future<void> _handleLogout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder:
          (ctx) => AlertDialog(
            backgroundColor: const Color(0xFF0F172A),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            title: const Text('Logout', style: TextStyle(color: Colors.white)),
            content: const Text(
              'Are you sure you want to logout?',
              style: TextStyle(color: Colors.white70),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: const Text(
                  'Cancel',
                  style: TextStyle(color: Colors.white54),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: const Text(
                  'Logout',
                  style: TextStyle(color: Color(0xFFEF4444)),
                ),
              ),
            ],
          ),
    );
    if (confirm == true) {
      await Appcontext.instance.clearUserRole();
      await Appcontext.instance.setUserSignInTrue(false);
      DashboardProvider.instance.changeIndex(0);
      if (mounted) context.go(LoginScreen.path);
    }
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: TextField(
              controller: _searchController,
              style: const TextStyle(color: Colors.white, fontSize: 14),
              decoration: InputDecoration(
                hintText: 'Search by patient name or care type...',
                hintStyle: TextStyle(
                  color: Colors.white.withOpacity(0.45),
                  fontSize: 14,
                ),
                prefixIcon: Icon(
                  Icons.search_rounded,
                  color: Colors.white.withOpacity(0.55),
                  size: 20,
                ),
                suffixIcon:
                    _searchQuery.isNotEmpty
                        ? IconButton(
                          icon: Icon(
                            Icons.close_rounded,
                            color: Colors.white.withOpacity(0.55),
                            size: 18,
                          ),
                          onPressed: () {
                            _searchController.clear();
                          },
                        )
                        : null,
                border: InputBorder.none,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFilterTabs(List<Appointment> allAppointments) {
    return SizedBox(
      height: 54,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
        children:
            AdminAppointmentFilter.values.map((filter) {
              final isSelected = _selectedFilter == filter;
              final count =
                  filter == AdminAppointmentFilter.all
                      ? allAppointments.length
                      : _countForFilter(allAppointments, filter);

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _selectedFilter = filter;
                    });
                  },
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color:
                          isSelected
                              ? Colors.white.withOpacity(0.22)
                              : Colors.white.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color:
                            isSelected
                                ? Colors.white.withOpacity(0.55)
                                : Colors.white.withOpacity(0.12),
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          filter.label,
                          style: TextStyle(
                            color: isSelected ? Colors.white : Colors.white60,
                            fontSize: 13,
                            fontWeight:
                                isSelected ? FontWeight.w700 : FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 6),
                        // Container(
                        //   padding: const EdgeInsets.symmetric(
                        //     horizontal: 7,
                        //     vertical: 2,
                        //   ),
                        //   decoration: BoxDecoration(
                        //     color:
                        //         isSelected
                        //             ? Colors.white.withOpacity(0.25)
                        //             : Colors.white.withOpacity(0.08),
                        //     borderRadius: BorderRadius.circular(999),
                        //   ),
                        //   child: Text(
                        //     '$count',
                        //     style: TextStyle(
                        //       color: isSelected ? Colors.white : Colors.white54,
                        //       fontSize: 11,
                        //       fontWeight: FontWeight.bold,
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
      ),
    );
  }

  Widget _buildCountLabel(int count) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 14, 20, 8),
      child: Text(
        '$count ${count == 1 ? 'request' : 'requests'} found',
        style: TextStyle(
          color: Colors.white.withOpacity(0.50),
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }

  Widget _buildEmptyState(bool isLoading) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Container(
            padding: const EdgeInsets.all(28),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.05),
              shape: BoxShape.circle,
              border: Border.all(
                color: Colors.white.withOpacity(0.10),
                width: 2,
              ),
            ),
            child: const Icon(
              Icons.calendar_today_outlined,
              size: 52,
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Requests Found',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            _searchQuery.isNotEmpty
                ? 'No results for "$_searchQuery"'
                : 'No appointments in this category.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 14,
              height: 1.5,
            ),
          ),
          const SizedBox(height: 28),
          OutlinedButton.icon(
            onPressed: () async {
              await ref
                  .read(appointmentProvider.notifier)
                  .getAppointmentsForAdmin();
            },
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.white,
              side: BorderSide(color: Colors.white.withOpacity(0.25)),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
            ),
            icon: const Icon(Icons.refresh_rounded, size: 18),
            label: const Text('Refresh'),
          ),
        ],
      ),
    );
  }
}

// ─── Care Request Card ────────────────────────────────────────────────────────

class CareRequestCard extends StatelessWidget {
  final Appointment request;
  final AppUser? patientName;

  const CareRequestCard({super.key, required this.request, this.patientName});

  String _formatDateTime(DateTime dt) {
    return DateFormat("dd MMM  hh:mm a").format(dt);
  }

  @override
  Widget build(BuildContext context) {
    final statusEnum = AppointmentStatusX.fromValue(request.status);
    final isUrgent = request.priority == Priority.Urgent.name;

    return GestureDetector(
      onTap: () {
        context.push(
          RequestDetailAssignNurseScreen.path,
          extra: {
            "user": patientName,
            "book": request,
            "id": request.appointmentId,
          },
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(isUrgent ? 0.14 : 0.09),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color:
                    isUrgent
                        ? const Color(0xFFF97316).withOpacity(0.55)
                        : Colors.white.withOpacity(0.15),
                width: isUrgent ? 1.5 : 1,
              ),
              boxShadow:
                  isUrgent
                      ? [
                        BoxShadow(
                          color: const Color(0xFFF97316).withOpacity(0.12),
                          blurRadius: 14,
                          offset: const Offset(0, 6),
                        ),
                      ]
                      : [],
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // left icon
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: Colors.white.withOpacity(0.12)),
                  ),
                  child: Icon(
                    careIcons[request.typeOfCare],
                    color: Colors.white70,
                    size: 22,
                  ),
                ),
                const SizedBox(width: 14),

                // middle content
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // patient name + status badge
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Text(
                              patientName?.name ?? 'Unknown Patient',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 15,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          StatusBadge(status: statusEnum),
                        ],
                      ),
                      const SizedBox(height: 6),

                      // care type
                      if (request.typeOfCare != null)
                        Row(
                          children: [
                            Icon(
                              Icons.medical_services_outlined,
                              color: Colors.white54,
                              size: 13,
                            ),
                            const SizedBox(width: 4),
                            Flexible(
                              child: Text(
                                request.typeOfCare!,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white70,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                          ],
                        ),

                      const SizedBox(height: 6),

                      // datetime row
                      Row(
                        children: [
                          Icon(
                            Icons.access_time_rounded,
                            color: Colors.white38,
                            size: 13,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            _formatDateTime(
                              request.appointmentTimeFrom ?? DateTime.now(),
                            ),
                            style: const TextStyle(
                              color: Colors.white54,
                              fontSize: 12,
                            ),
                          ),
                          const Spacer(),

                          // priority badge
                          _PriorityBadge(priority: request.priority ?? ''),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ─── Status Badge ─────────────────────────────────────────────────────────────

class StatusBadge extends StatelessWidget {
  final AppointmentStatus status;

  const StatusBadge({super.key, required this.status});

  @override
  Widget build(BuildContext context) {
    final (label, color) = switch (status) {
      AppointmentStatus.created => ('Pending', const Color(0xFFFBBF24)),
      AppointmentStatus.assignedByAdmin => (
        'Assigned',
        const Color(0xFF38BDF8),
      ),
      AppointmentStatus.acceptedByNurse => ('On Duty', const Color(0xFF22C55E)),
      AppointmentStatus.rejectedByNurse => (
        'Nurse Rejected',
        const Color(0xFFEF4444),
      ),
      AppointmentStatus.completed => ('Completed', const Color(0xFF10B981)),
      _ => ('Unknown', Colors.white38),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: color.withOpacity(0.45)),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: color,
          fontSize: 12,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

// ─── Priority Badge ───────────────────────────────────────────────────────────

class _PriorityBadge extends StatelessWidget {
  final String priority;

  const _PriorityBadge({required this.priority});

  @override
  Widget build(BuildContext context) {
    final isUrgent = priority == Priority.Urgent.name;
    final color = isUrgent ? const Color(0xFFF97316) : const Color(0xFF94A3B8);

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          isUrgent ? Icons.priority_high_rounded : Icons.remove_rounded,
          color: color,
          size: 13,
        ),
        const SizedBox(width: 3),
        Text(
          priority.isEmpty ? 'Normal' : priority,
          style: TextStyle(
            color: color,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}
