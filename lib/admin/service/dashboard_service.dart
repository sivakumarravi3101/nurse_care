import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:nurse_care/admin/models/dashboard_data_models.dart';
import 'package:nurse_care/modules/constant/user_role.dart';

class AdminDashboardService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Future<AdminDashboardData> fetchDashboardData() async {
    try {
      // Run all fetches in parallel for speed
      final results = await Future.wait([
        _fetchAppointmentCounts(),
        _fetchTotalNurses(),
        _fetchTotalPatients(),
        _fetchCareTypeBreakdown(),
        _fetchRecentAppointments(),
      ]);

      final counts = results[0] as Map<String, int>;
      final totalNurses = results[1] as int;
      final totalPatients = results[2] as int;
      final careBreakdown = results[3] as Map<String, int>;
      final recentList = results[4] as List<RecentAppointmentItem>;

      return AdminDashboardData(
        newRequests: counts['created'] ?? 0,
        assigned: counts['assigned_by_admin'] ?? 0,
        onDuty: counts['accepted_by_nurse'] ?? 0,
        rejectedByNurse: counts['rejected_by_nurse'] ?? 0,
        completed: counts['completed'] ?? 0,
        cancelled: counts['cancelled'] ?? 0,
        totalNurses: totalNurses,
        totalPatients: totalPatients,
        careTypeBreakdown: careBreakdown,
        recentAppointments: recentList,
      );
    } catch (e) {
      debugPrint('❌ Dashboard fetch error: $e');
      return AdminDashboardData.empty();
    }
  }

  /// Count appointments grouped by status
  Future<Map<String, int>> _fetchAppointmentCounts() async {
    final snapshot = await _db.collection('appointments').get();

    final Map<String, int> counts = {
      'created': 0,
      'assigned_by_admin': 0,
      'accepted_by_nurse': 0,
      'rejected_by_nurse': 0,
      'completed': 0,
      'cancelled': 0,
    };

    for (final doc in snapshot.docs) {
      final data = doc.data();
      final status = data['status'] as String? ?? 'created';
      if (counts.containsKey(status)) {
        counts[status] = (counts[status] ?? 0) + 1;
      }
    }

    return counts;
  }

  /// Total nurses count
  Future<int> _fetchTotalNurses() async {
    final snapshot =
        await _db
            .collection('users')
            .where('role', isEqualTo: UserRole.nurse)
            .get();
    return snapshot.docs.length;
  }

  /// Total patients count
  Future<int> _fetchTotalPatients() async {
    final snapshot =
        await _db
            .collection('users')
            .where('role', isEqualTo: UserRole.patient)
            .get();
    return snapshot.docs.length;
  }

  /// Count appointments by care type (all appointments including deleted)
  Future<Map<String, int>> _fetchCareTypeBreakdown() async {
    final snapshot = await _db.collection('appointments').get();

    final Map<String, int> breakdown = {};
    for (final doc in snapshot.docs) {
      final data = doc.data();
      final care = data['typeofCare'] as String? ?? 'Unknown';
      breakdown[care] = (breakdown[care] ?? 0) + 1;
    }

    // Sort by count descending
    final sorted = Map.fromEntries(
      breakdown.entries.toList()..sort((a, b) => b.value.compareTo(a.value)),
    );

    return sorted;
  }

  /// Recent 6 appointments for preview list
  Future<List<RecentAppointmentItem>> _fetchRecentAppointments() async {
    final snapshot =
        await _db
            .collection('appointments')
            .orderBy('createdAt', descending: true)
            .limit(6)
            .get();
    return snapshot.docs.map((doc) {
      final data = doc.data();
      return RecentAppointmentItem(
        appointmentId: doc.id,
        patientName: data['problemDescription'] as String? ?? 'Unknown',
        typeOfCare: data['typeofCare'] as String? ?? 'Unknown',
        status: data['status'] as String? ?? 'created',
        createdAt:
            (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      );
    }).toList();
  }
}
