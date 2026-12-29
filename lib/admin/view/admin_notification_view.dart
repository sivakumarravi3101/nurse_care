import 'dart:ui';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';

class AdminNotificationView extends StatefulWidget {
  const AdminNotificationView({super.key});
  static const String path = "/admin_notification_view";

  @override
  State<AdminNotificationView> createState() => _AdminNotificationViewState();
}

class _AdminNotificationViewState extends State<AdminNotificationView> {
  List<_AdminNotifItem> _items = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _fetchNotifications();
  }

  Future<void> _fetchNotifications() async {
    setState(() => _isLoading = true);

    try {
      final db = FirebaseFirestore.instance;

      final snapshot =
          await db
              .collection('appointments')
              .orderBy('createdAt', descending: true)
              .limit(30)
              .get();

      final Set<String> userIds = {};

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final patientId = data['patientId'] as String?;
        final assignedNurseId = data['assignedNurseId'] as String?;
        final nurseId = data['nurseId'] as String?;

        if (patientId != null && patientId.isNotEmpty) {
          userIds.add(patientId);
        }

        if (assignedNurseId != null && assignedNurseId.isNotEmpty) {
          userIds.add(assignedNurseId);
        }

        if (nurseId != null && nurseId.isNotEmpty) {
          userIds.add(nurseId);
        }
      }

      final Map<String, Map<String, dynamic>> usersMap = {};

      final ids = userIds.toList();

      // Firestore whereIn max 10 docs per query
      for (int i = 0; i < ids.length; i += 10) {
        final batch = ids.sublist(i, i + 10 > ids.length ? ids.length : i + 10);

        final userSnapshot =
            await db
                .collection('users')
                .where(FieldPath.documentId, whereIn: batch)
                .get();

        for (final userDoc in userSnapshot.docs) {
          usersMap[userDoc.id] = userDoc.data();
        }
      }

      final List<_AdminNotifItem> items = [];

      for (final doc in snapshot.docs) {
        final data = doc.data();

        final status = data['status'] as String? ?? 'created';
        final patientId = data['patientId'] as String? ?? '';
        final assignedNurseId = data['assignedNurseId'] as String? ?? '';
        final nurseId = data['nurseId'] as String? ?? '';
        final resolvedNurseId =
            assignedNurseId.isNotEmpty ? assignedNurseId : nurseId;

        final typeOfCare =
            (data['typeOfCare'] ?? data['typeofCare'] ?? 'General') as String;

        final priority = data['priority'] as String? ?? '';

        final createdAt =
            (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now();

        final assignedAt = (data['assignedAt'] as Timestamp?)?.toDate();

        final nurseRespondedAt =
            (data['nurseRespondedAt'] as Timestamp?)?.toDate();

        final patientName =
            usersMap[patientId]?['name'] as String? ?? 'Unknown Patient';

        final nurseName =
            usersMap[resolvedNurseId]?['name'] as String? ?? 'Unknown Nurse';

        final parsed = _parseNotification(
          status: status,
          patientName: patientName,
          nurseName: nurseName,
          typeOfCare: typeOfCare,
          priority: priority,
          createdAt: createdAt,
          assignedAt: assignedAt,
          nurseRespondedAt: nurseRespondedAt,
        );

        if (parsed != null) {
          items.add(parsed);
        }
      }

      setState(() {
        _items = items;
        _isLoading = false;
      });
    } catch (e) {
      debugPrint('❌ Admin notification fetch error: $e');
      setState(() => _isLoading = false);
    }
  }

  _AdminNotifItem? _parseNotification({
    required String status,
    required String patientName,
    required String nurseName,
    required String typeOfCare,
    required String priority,
    required DateTime createdAt,
    DateTime? assignedAt,
    DateTime? nurseRespondedAt,
  }) {
    final careLabel = '$typeOfCare${priority.isNotEmpty ? ' · $priority' : ''}';

    switch (status) {
      case 'created':
        return _AdminNotifItem(
          title: 'New Request',
          subtitle: 'Patient: $patientName',
          detail: careLabel,
          time: createdAt,
          type: _NotifType.newRequest,
        );

      case 'assigned_by_admin':
        return _AdminNotifItem(
          title: 'Nurse Assigned',
          subtitle: 'Nurse: $nurseName',
          detail: 'Patient: $patientName · $careLabel',
          time: assignedAt ?? createdAt,
          type: _NotifType.assigned,
        );

      case 'accepted_by_nurse':
        return _AdminNotifItem(
          title: 'Nurse Accepted',
          subtitle: 'Nurse: $nurseName',
          detail: 'Patient: $patientName · $careLabel',
          time: nurseRespondedAt ?? createdAt,
          type: _NotifType.accepted,
        );

      case 'rejected_by_nurse':
        return _AdminNotifItem(
          title: 'Nurse Rejected',
          subtitle: 'Nurse: $nurseName',
          detail: 'Patient: $patientName · $careLabel',
          time: nurseRespondedAt ?? createdAt,
          type: _NotifType.rejected,
        );

      case 'completed':
        return _AdminNotifItem(
          title: 'Appointment Completed',
          subtitle: 'Patient: $patientName',
          detail: 'Nurse: $nurseName · $careLabel',
          time: nurseRespondedAt ?? createdAt,
          type: _NotifType.completed,
        );

      case 'cancelled':
        return _AdminNotifItem(
          title: 'Appointment Cancelled',
          subtitle: 'Patient: $patientName',
          detail: careLabel,
          time: createdAt,
          type: _NotifType.cancelled,
        );

      default:
        return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      appBar: AppBar(
        backgroundColor: const Color(0xFF067F8C),
        elevation: 0,
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_rounded, color: Colors.white),
        ),
        title: const Text(
          'Notifications',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 18,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _fetchNotifications,
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
              size: 22,
            ),
          ),
        ],
      ),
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
            _isLoading
                ? const Center(
                  child: CircularProgressIndicator(color: Colors.white),
                )
                : _items.isEmpty
                ? _buildEmptyState()
                : RefreshIndicator(
                  color: const Color(0xFF067F8C),
                  backgroundColor: Colors.white,
                  onRefresh: _fetchNotifications,
                  child: ListView.builder(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
                    itemCount: _items.length,
                    itemBuilder: (context, index) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: _AdminNotifCard(item: _items[index]),
                      );
                    },
                  ),
                ),
      ),
    );
  }

  Widget _buildEmptyState() {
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
              Icons.notifications_off_outlined,
              size: 52,
              color: Colors.white54,
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'No Notifications',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            'All appointment activities will appear here.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white.withOpacity(0.55),
              fontSize: 14,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Notification Type ───────────────────────────────────────────────────────

enum _NotifType {
  newRequest,
  assigned,
  accepted,
  rejected,
  completed,
  cancelled,
}

extension _NotifTypeX on _NotifType {
  IconData get icon {
    switch (this) {
      case _NotifType.newRequest:
        return Icons.inbox_rounded;
      case _NotifType.assigned:
        return Icons.assignment_ind_rounded;
      case _NotifType.accepted:
        return Icons.check_circle_rounded;
      case _NotifType.rejected:
        return Icons.cancel_rounded;
      case _NotifType.completed:
        return Icons.task_alt_rounded;
      case _NotifType.cancelled:
        return Icons.block_rounded;
    }
  }

  Color get color {
    switch (this) {
      case _NotifType.newRequest:
        return const Color(0xFF38BDF8);
      case _NotifType.assigned:
        return const Color(0xFFA78BFA);
      case _NotifType.accepted:
        return const Color(0xFF22C55E);
      case _NotifType.rejected:
        return const Color(0xFFEF4444);
      case _NotifType.completed:
        return const Color(0xFF10B981);
      case _NotifType.cancelled:
        return const Color(0xFFF97316);
    }
  }

  String get tag {
    switch (this) {
      case _NotifType.newRequest:
        return 'NEW';
      case _NotifType.assigned:
        return 'ASSIGNED';
      case _NotifType.accepted:
        return 'ACCEPTED';
      case _NotifType.rejected:
        return 'REJECTED';
      case _NotifType.completed:
        return 'COMPLETED';
      case _NotifType.cancelled:
        return 'CANCELLED';
    }
  }
}

// ─── Notification Data Model ─────────────────────────────────────────────────

class _AdminNotifItem {
  final String title;
  final String subtitle;
  final String detail;
  final DateTime time;
  final _NotifType type;

  const _AdminNotifItem({
    required this.title,
    required this.subtitle,
    required this.detail,
    required this.time,
    required this.type,
  });
}

// ─── Notification Card ───────────────────────────────────────────────────────

class _AdminNotifCard extends StatelessWidget {
  final _AdminNotifItem item;

  const _AdminNotifCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final color = item.type.color;
    final timeStr = _formatTime(item.time);

    return ClipRRect(
      borderRadius: BorderRadius.circular(18),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: Colors.white.withOpacity(0.12)),
          ),
          child: IntrinsicHeight(
            child: Row(
              children: [
                // left color bar
                Container(
                  width: 4,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: const BorderRadius.only(
                      topLeft: Radius.circular(18),
                      bottomLeft: Radius.circular(18),
                    ),
                  ),
                ),

                const SizedBox(width: 14),

                // icon
                Container(
                  width: 38,
                  height: 38,
                  margin: const EdgeInsets.symmetric(vertical: 14),
                  decoration: BoxDecoration(
                    color: color.withOpacity(0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Icon(item.type.icon, color: color, size: 20),
                ),

                const SizedBox(width: 12),

                // content
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // title row with tag
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.w700,
                                  fontSize: 14,
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 3,
                              ),
                              decoration: BoxDecoration(
                                color: color.withOpacity(0.15),
                                borderRadius: BorderRadius.circular(999),
                                border: Border.all(
                                  color: color.withOpacity(0.35),
                                ),
                              ),
                              child: Text(
                                item.type.tag,
                                style: TextStyle(
                                  color: color,
                                  fontSize: 9,
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),

                        // subtitle
                        Text(
                          item.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 3),

                        // detail
                        Text(
                          item.detail,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.45),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(width: 8),

                // time
                Padding(
                  padding: const EdgeInsets.only(right: 14),
                  child: Text(
                    timeStr,
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.38),
                      fontSize: 11,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  String _formatTime(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);

    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return DateFormat('dd MMM').format(dt);
  }
}
