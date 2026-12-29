import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/admin/models/dashboard_data_models.dart';
import 'package:nurse_care/admin/provider/dashboard_provider.dart';
import 'package:nurse_care/core/common/widgets/app_loader.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';

class AdminDashboardScreen extends ConsumerWidget {
  const AdminDashboardScreen({super.key});
  static const String path = "/admin_dashboard_page";
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dashboardAsync = ref.watch(adminDashboardProvider);

    return Scaffold(
      backgroundColor: Colors.transparent,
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
        child: SafeArea(
          child: dashboardAsync.when(
            loading:
                () => const Center(
                  child: Center(child: AppLoader(animation: Media.loader)),
                ),
            error:
                (e, _) => Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        color: Colors.white70,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Failed to load dashboard\n$e',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 16),
                      TextButton.icon(
                        onPressed: () => ref.invalidate(adminDashboardProvider),
                        icon: const Icon(Icons.refresh, color: Colors.white),
                        label:
                            const TextStyle(color: Colors.white).toString() ==
                                    ''
                                ? const Text('')
                                : const Text(
                                  'Retry',
                                  style: TextStyle(color: Colors.white),
                                ),
                      ),
                    ],
                  ),
                ),
            data: (data) => _DashboardBody(data: data),
          ),
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final AdminDashboardData data;

  const _DashboardBody({required this.data});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return RefreshIndicator(
      color: const Color(0xFF067F8C),
      backgroundColor: Colors.white,
      onRefresh: () async {
        await ref.read(adminDashboardProvider);
      },
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(child: _buildHeader()),
          SliverToBoxAdapter(child: _buildSectionLabel('Overview')),
          SliverToBoxAdapter(child: _buildKpiGrid()),
          SliverToBoxAdapter(child: _buildSectionLabel('People')),
          SliverToBoxAdapter(child: _buildPeopleRow()),
          SliverToBoxAdapter(child: _buildSectionLabel('Care Type Breakdown')),
          SliverToBoxAdapter(child: _buildCareTypeBreakdown()),
          SliverToBoxAdapter(child: _buildSectionLabel('Recent Appointments')),
          SliverToBoxAdapter(child: _buildRecentAppointments()),
          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    final now = DateTime.now();
    final dateStr = DateFormat('EEEE, d MMMM yyyy').format(now);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome, Admin 👋',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateStr,
                  style: const TextStyle(color: Colors.white60, fontSize: 13),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.10),
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: Colors.white.withOpacity(0.15)),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.bar_chart_rounded,
                  color: Colors.white,
                  size: 18,
                ),
                const SizedBox(width: 6),
                Text(
                  'Total: ${data.totalAppointments}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionLabel(String label) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 10),
      child: Text(
        label,
        style: const TextStyle(
          color: Colors.white70,
          fontSize: 13,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.8,
        ),
      ),
    );
  }

  Widget _buildKpiGrid() {
    final cards = [
      _KpiCardData(
        label: 'New Requests',
        count: data.newRequests,
        icon: Icons.inbox_rounded,
        color: const Color(0xFF38BDF8),
      ),
      _KpiCardData(
        label: 'Assigned',
        count: data.assigned,
        icon: Icons.assignment_ind_rounded,
        color: const Color(0xFFA78BFA),
      ),
      _KpiCardData(
        label: 'On Duty',
        count: data.onDuty,
        icon: Icons.local_hospital_rounded,
        color: const Color(0xFF22C55E),
      ),
      _KpiCardData(
        label: 'Nurse Rejected',
        count: data.rejectedByNurse,
        icon: Icons.cancel_rounded,
        color: const Color(0xFFF97316),
      ),
      _KpiCardData(
        label: 'Completed',
        count: data.completed,
        icon: Icons.check_circle_rounded,
        color: const Color(0xFF10B981),
      ),
      _KpiCardData(
        label: 'Cancelled',
        count: data.cancelled,
        icon: Icons.block_rounded,
        color: const Color(0xFFEF4444),
      ),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: cards.length,
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.55,
        ),
        itemBuilder: (context, index) => _KpiCard(data: cards[index]),
      ),
    );
  }

  Widget _buildPeopleRow() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          Expanded(
            child: _PeopleCard(
              label: 'Total Nurses',
              count: data.totalNurses,
              icon: Icons.badge_rounded,
              color: const Color(0xFF67E8F9),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: _PeopleCard(
              label: 'Total Patients',
              count: data.totalPatients,
              icon: Icons.people_alt_rounded,
              color: const Color(0xFFFCA5A5),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCareTypeBreakdown() {
    if (data.careTypeBreakdown.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: _GlassContainer(
          child: Center(
            child: Text(
              'No care type data yet',
              style: TextStyle(color: Colors.white60),
            ),
          ),
        ),
      );
    }

    final total = data.careTypeBreakdown.values.fold<int>(
      0,
      (sum, val) => sum + val,
    );

    final careColors = [
      const Color(0xFF38BDF8),
      const Color(0xFFA78BFA),
      const Color(0xFF22C55E),
      const Color(0xFFF97316),
      const Color(0xFFEC4899),
      const Color(0xFF10B981),
      const Color(0xFF67E8F9),
      const Color(0xFFFBBF24),
      const Color(0xFFEF4444),
    ];

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _GlassContainer(
        child: Column(
          children:
              data.careTypeBreakdown.entries.toList().asMap().entries.map((
                entry,
              ) {
                final colorIndex = entry.key % careColors.length;
                final care = entry.value.key;
                final count = entry.value.value;
                final percent = total == 0 ? 0.0 : count / total;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: Text(
                              care,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          Text(
                            '$count',
                            style: TextStyle(
                              color: careColors[colorIndex],
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 6),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(999),
                        child: LinearProgressIndicator(
                          value: percent,
                          backgroundColor: Colors.white.withOpacity(0.10),
                          valueColor: AlwaysStoppedAnimation<Color>(
                            careColors[colorIndex],
                          ),
                          minHeight: 6,
                        ),
                      ),
                    ],
                  ),
                );
              }).toList(),
        ),
      ),
    );
  }

  Widget _buildRecentAppointments() {
    if (data.recentAppointments.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(horizontal: 16),
        child: _GlassContainer(
          child: Center(
            child: Text(
              'No recent appointments',
              style: TextStyle(color: Colors.white60),
            ),
          ),
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: _GlassContainer(
        child: Column(
          children:
              data.recentAppointments.asMap().entries.map((entry) {
                final index = entry.key;
                final item = entry.value;
                final isLast = index == data.recentAppointments.length - 1;

                return Column(
                  children: [
                    _RecentAppointmentTile(item: item),
                    if (!isLast)
                      Divider(color: Colors.white.withOpacity(0.08), height: 1),
                  ],
                );
              }).toList(),
        ),
      ),
    );
  }
}

// ─── KPI card ───────────────────────────────────────────────────────────────

class _KpiCardData {
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  const _KpiCardData({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });
}

class _KpiCard extends StatelessWidget {
  final _KpiCardData data;

  const _KpiCard({required this.data});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
        boxShadow: [
          BoxShadow(
            color: data.color.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: data.color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(data.icon, color: data.color, size: 18),
              ),
              Icon(
                Icons.arrow_forward_ios_rounded,
                color: Colors.white.withOpacity(0.20),
                size: 13,
              ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '${data.count}',
                style: TextStyle(
                  color: data.color,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                  height: 1,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                data.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── People card ────────────────────────────────────────────────────────────

class _PeopleCard extends StatelessWidget {
  final String label;
  final int count;
  final IconData icon;
  final Color color;

  const _PeopleCard({
    required this.label,
    required this.count,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.10),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$count',
                  style: TextStyle(
                    color: color,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    height: 1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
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

// ─── Recent appointment tile ─────────────────────────────────────────────────

class _RecentAppointmentTile extends StatelessWidget {
  final RecentAppointmentItem item;

  const _RecentAppointmentTile({required this.item});

  Color _statusColor(String status) {
    switch (status) {
      case 'created':
        return const Color(0xFF38BDF8);
      case 'assigned_by_admin':
        return const Color(0xFFA78BFA);
      case 'accepted_by_nurse':
        return const Color(0xFF22C55E);
      case 'rejected_by_nurse':
        return const Color(0xFFF97316);
      case 'completed':
        return const Color(0xFF10B981);
      case 'cancelled':
        return const Color(0xFFEF4444);
      default:
        return Colors.white54;
    }
  }

  String _statusLabel(String status) {
    return AppointmentStatusX.fromValue(status).label;
  }

  @override
  Widget build(BuildContext context) {
    final color = _statusColor(item.status);
    final timeStr = DateFormat('d MMM, hh:mm a').format(item.createdAt);

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: color.withOpacity(0.15),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(Icons.medical_services_rounded, color: color, size: 18),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.patientName.split(".").first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  item.typeOfCare.toString(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Colors.white60, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: color.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(color: color.withOpacity(0.30)),
                ),
                child: Text(
                  _statusLabel(item.status),
                  style: TextStyle(
                    color: color,
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 4),
              Text(
                timeStr,
                style: const TextStyle(color: Colors.white38, fontSize: 10),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ─── Glass container ─────────────────────────────────────────────────────────

class _GlassContainer extends StatelessWidget {
  final Widget child;

  const _GlassContainer({required this.child});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.07),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: child,
    );
  }
}
