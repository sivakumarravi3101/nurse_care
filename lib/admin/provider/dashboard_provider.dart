import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/admin/models/dashboard_data_models.dart';
import 'package:nurse_care/admin/service/dashboard_service.dart';

// Service provider
final adminDashboardServiceProvider = Provider<AdminDashboardService>(
  (ref) => AdminDashboardService(),
);

// Dashboard data provider
final adminDashboardProvider = FutureProvider.autoDispose<AdminDashboardData>((
  ref,
) async {
  final service = ref.read(adminDashboardServiceProvider);
  return service.fetchDashboardData();
});
