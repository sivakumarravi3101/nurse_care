import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/appointment/model/appointment_address_model.dart';
import 'package:nurse_care/appointment/service/appointment_address_service.dart';
import 'package:nurse_care/appointment/service/appointment_service.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';
import 'package:nurse_care/profile/service/user_details_service.dart';

class AppointmentState {
  final bool? isLoading;
  final String? errormessage;
  final List<Appointment>? appointmentList;
  final Appointment? appointment;
  final Map<String, AppUser>? patients;
  final List<Appointment> nursePending;
  final List<Appointment> nurseAccepted;
  final AppUser? nurse;
  final bool isDocAccess;
  final List<AddressModel>? patientAddress;
  final AddressModel? savePatientAddress;
  final List<Appointment>? isBusyCheckApp;
  AppointmentState({
    this.appointment,
    this.appointmentList,
    this.errormessage,
    this.isLoading,
    this.patients = const {},
    this.nursePending = const [],
    this.nurseAccepted = const [],
    this.nurse,
    this.patientAddress = const [],
    this.savePatientAddress,
    this.isDocAccess = false,
    this.isBusyCheckApp,
  });
  AppointmentState copyWith({
    bool? isLoading,
    String? errormessage,
    List<Appointment>? appointmentList,
    Appointment? appointment,
    Map<String, AppUser>? patients,
    List<Appointment>? nursePending,
    List<Appointment>? nurseAccepted,
    List<AddressModel>? patientAddress,
    AddressModel? savePatientAddress,
    bool? isDocAccess,
    List<Appointment>? isBusyCheckApp,
  }) {
    return AppointmentState(
      isLoading: isLoading ?? this.isLoading,
      errormessage: errormessage ?? this.errormessage,
      appointment: appointment ?? this.appointment,
      appointmentList: appointmentList ?? this.appointmentList,
      patients: patients ?? this.patients,
      nursePending: nursePending ?? this.nursePending,
      nurseAccepted: nurseAccepted ?? this.nurseAccepted,
      patientAddress: patientAddress ?? this.patientAddress,
      savePatientAddress: savePatientAddress ?? this.savePatientAddress,
      isDocAccess: isDocAccess ?? this.isDocAccess,
      isBusyCheckApp: isBusyCheckApp ?? this.isBusyCheckApp,
    );
  }
}

class AppointmentNotifierProvider extends StateNotifier<AppointmentState> {
  final AppointmentService _service;
  final UserDetailsService _patientDetails;
  final AddressService _addressService;
  AppointmentNotifierProvider(
    this._service,
    this._patientDetails,
    this._addressService,
  ) : super(AppointmentState());

  Future<String> addAppointment(Appointment appointment) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      final id = await _service.createAppointment(appointment);
      await Future.delayed(Duration(seconds: 2));
      state = state.copyWith(isLoading: false, errormessage: null);
      return id;
    } catch (e) {
      debugPrint("error occur on appointment provider add method $e ");
      state = state.copyWith(isLoading: false, errormessage: e.toString());
      return "";
    }
  }

  Future<void> getAppointmentsForPatient(String patientId) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      final data = await _service.fetchAppointmentsForPatient(patientId);
      final patientList = await Future.wait(
        data.map(
          (appt) => _patientDetails.getPatientDetsilsById(appt.patientId),
        ),
      );

      final patientMap = {for (var p in patientList) p.id!: p};
      state = state.copyWith(
        isLoading: false,
        appointmentList: data, // Stores the list in your state
        errormessage: null,
        patients: patientMap,
      );
    } catch (e) {
      debugPrint("Error fetching patient appointments: $e");
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  Future<Appointment> getAppointmentById(String appointmentId) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      final id = await _service.fetchAppointmentById(appointmentId);
      state = state.copyWith(
        isLoading: false,
        errormessage: null,
        appointment: id,
      );
      return id;
    } catch (e) {
      debugPrint("error occur on appointment provider add method $e ");
      state = state.copyWith(isLoading: false, errormessage: e.toString());
      return Appointment(
        appointmentId: "",
        patientId: "",
        nurseId: "",
        status: "",
        appointmentTimeFrom: null,
        createdAt: DateTime.now(),
        patientLocation: GeoPoint(0, 0),
        nurseLocation: GeoPoint(0, 0),
      );
    }
  }

  // Future<void> getAppointment(String? id) async {
  //   state = state.copyWith(isLoading: true, errormessage: null);

  //   try {
  //     final data = await _service.fetchAppointmentsForNurse(id ?? "");

  //     final patientList = await Future.wait(
  //       data.map(
  //         (appt) => _patientDetails.getPatientDetsilsById(appt.patientId),
  //       ),
  //     );

  //     // Convert list → map
  //     final patientMap = {for (var p in patientList) p.id!: p};

  //     state = state.copyWith(
  //       isLoading: false,
  //       appointmentList: data,
  //       patients: patientMap,
  //       errormessage: null,
  //     );
  //   } catch (e) {
  //     debugPrint("error on appointment provider: $e");

  //     state = state.copyWith(isLoading: false, errormessage: e.toString());
  //   }
  // }

  Future<String> createNotification({
    required String nurseId,
    required String patientId,
    required String appointmentId,
    required String message,
    required String status,
  }) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      final data = await _service.createAppointmentNotification(
        nurseId: nurseId,
        patientId: patientId,
        appointmentId: appointmentId,
        message: message,
        status: status,
      );
      state = state.copyWith(isLoading: false, errormessage: null);
      return data;
    } catch (e) {
      debugPrint("error occur on appointment provider add method $e ");
      state = state.copyWith(isLoading: false, errormessage: e.toString());
      return "";
    }
  }

  Future<String> statusUpdate({
    String? appointmentId,
    String? newStatus,
  }) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      final data = await _service.updateStatus(
        appointmentId ?? "",
        newStatus ?? "",
      );
      state = state.copyWith(isLoading: false, errormessage: null);
      return data;
    } catch (e) {
      debugPrint("error occur on updatestatus $e");
      state = state.copyWith(isLoading: false, errormessage: e.toString());
      return "";
    }
  }

  Future<bool> pateintMedDocuAccess(String appointmentId) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    bool? isDoneOrNot;
    try {
      final result = await _service.checkUserMedDocument(appointmentId);
      isDoneOrNot = result;
      state = state.copyWith(
        isLoading: false,
        errormessage: null,
        isDocAccess: result,
      );
    } catch (e) {
      debugPrint('error occur onauth provider profile check $e');
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
    return isDoneOrNot ?? false;
  }

  Future<void> delete() async {
    try {
      final result = await _service.deleteUnwantedNurses();
    } catch (e) {
      debugPrint('error occur onauth provider profile check $e');
    }
  }

  ///provider methods of new admin layer ///

  Future<void> assignNurseByAdmin({
    required String appointmentId,
    required String adminId,
    required String nurseId,
    required String priority,
  }) async {
    state = state.copyWith(isLoading: true, errormessage: null);

    try {
      final now = DateTime.now();
      final expiryMinutes = priority.toLowerCase() == 'urgent' ? 7 : 10;
      final expiresAt = now.add(Duration(minutes: expiryMinutes));

      // ✅ OPTIMISTIC UPDATE
      final updatedAppointments =
          state.appointmentList?.map((a) {
            if (a.appointmentId == appointmentId) {
              return a.copyWith(
                status:
                    AppointmentStatus
                        .assignedByAdmin
                        .value, // 'assigned_by_admin',
                assignedNurseId: nurseId,
                assignedAt: now,
                expiresAt: expiresAt,
                nurseId: null,
                nurseResponse: null,
                nurseRespondedAt: null,
                isLocked: false,
                //excludedNurseIds: [nurseId] need to check,
              );
            }
            return a;
          }).toList();

      state = state.copyWith(
        appointmentList: updatedAppointments,
        isLoading: false,
      );

      // 🔥 Firestore update AFTER local state
      await _service.assignNurseByAdmin(
        appointmentId: appointmentId,
        adminId: adminId,
        nurseId: nurseId,
        priority: priority,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  Future<void> nurseAcceptAppointment({
    required String appointmentId,
    required String nurseId,
    GeoPoint? nurseLocation,
  }) async {
    state = state.copyWith(isLoading: true, errormessage: null);

    try {
      final success = await _service.nurseAcceptAppointment(
        appointmentId: appointmentId,
        nurseId: nurseId,
        nurseLocation: nurseLocation,
      );

      if (!success) {
        state = state.copyWith(isLoading: false);
        return;
      }

      final acceptedAppointment = state.nursePending.firstWhere(
        (a) => a.appointmentId == appointmentId,
      );

      state = state.copyWith(
        isLoading: false,
        nursePending:
            state.nursePending
                .where((a) => a.appointmentId != appointmentId)
                .toList(),
        nurseAccepted: [
          ...state.nurseAccepted,
          acceptedAppointment.copyWith(
            status: 'accepted_by_nurse',
            nurseId: nurseId,
            isLocked: true,
          ),
        ],
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  Future<void> overrideAndReassignNurse({
    required String appointmentId,
    required String adminId,
    required String nurseId,
    required String? priority,
  }) async {
    state = state.copyWith(isLoading: true);
    try {
      await _service.removeNurseFromExcludedAndReassign(
        appointmentId: appointmentId,
        adminId: adminId,
        nurseId: nurseId,
        priority: priority,
      );
    } catch (e) {
      debugPrint('Override reassign error: $e');
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> nurseRejectAppointment({
    required String appointmentId,
    required String nurseId,
  }) async {
    state = state.copyWith(isLoading: true, errormessage: null);

    try {
      await _service.nurseRejectAppointment(
        appointmentId: appointmentId,
        nurseId: nurseId,
      );

      state = state.copyWith(
        isLoading: false,
        nursePending:
            state.nursePending
                .where((a) => a.appointmentId != appointmentId)
                .toList(),
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  // Future<void> getAcceptedAppointmentsForNurse(String nurseId) async {
  //   state = state.copyWith(isLoading: true, errormessage: null);

  //   try {
  //     final data = await _service.fetchAcceptedAppointmentsForNurse(nurseId);

  //     final patientList = await Future.wait(
  //       data.map(
  //         (appt) => _patientDetails.getPatientDetsilsById(appt.patientId),
  //       ),
  //     );

  //     final patientMap = {for (var p in patientList) p.id!: p};

  //     state = state.copyWith(
  //       isLoading: false,
  //       appointmentList: data,
  //       patients: patientMap,
  //     );
  //   } catch (e) {
  //     debugPrint("error on fetch accepted appointments: $e");
  //     state = state.copyWith(isLoading: false, errormessage: e.toString());
  //   }
  // }

  Future<void> loadNurseDashboard(String nurseId) async {
    state = state.copyWith(isLoading: true, errormessage: null);

    try {
      final pending = await _service.fetchAppointmentsForNurse(nurseId);
      final accepted = await _service.fetchAcceptedAppointmentsForNurse(
        nurseId,
      );

      final all = [...pending, ...accepted];

      final patientList = await Future.wait(
        all.map(
          (appt) => _patientDetails.getPatientDetsilsById(appt.patientId),
        ),
      );

      final patientMap = {for (var p in patientList) p.id!: p};

      state = state.copyWith(
        isLoading: false,
        nursePending: pending,
        nurseAccepted: accepted,
        patients: patientMap,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  Future<void> getAppointmentsForAdmin() async {
    state = state.copyWith(isLoading: true, errormessage: null);

    try {
      final data = await _service.fetchAppointmentsForAdmin();

      final patientList = await Future.wait(
        data.map(
          (appt) => _patientDetails.getPatientDetsilsById(appt.patientId),
        ),
      );

      final patientMap = {for (var p in patientList) p.id!: p};
      state = state.copyWith(
        isLoading: false,
        appointmentList: data,
        patients: patientMap,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  Future<void> getAppointmentsForIsBusyCheck() async {
    state = state.copyWith(isLoading: true, errormessage: null);

    try {
      final data = await _service.getAllActiveAppointmentsForBusyCheck();

      final patientList = await Future.wait(
        data.map(
          (appt) => _patientDetails.getPatientDetsilsById(appt.patientId),
        ),
      );

      final patientMap = {for (var p in patientList) p.id!: p};
      state = state.copyWith(
        isLoading: false,
        isBusyCheckApp: data,
        patients: patientMap,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }

  Future<void> getPatientAddress() async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      final address = await _addressService.getSavedAddresses();
      state = state.copyWith(
        isLoading: false,
        errormessage: null,
        patientAddress: address,
      );
    } catch (e) {
      state = state.copyWith(
        errormessage: "error on get pateint address $e",
        isLoading: false,
      );
      debugPrint("error on get pateint address $e");
    }
  }

  Future<void> savePatientAddress(AddressModel model) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      await _addressService.saveAddress(
        label: model.label,
        fullAddress: model.fullAddress,
        lat: model.lat,
        lng: model.lng,
        patientName: model.patientName,
        isHomeAddress: model.isHomeAddress,
      );
      final address = await _addressService.getSavedAddresses();
      state = state.copyWith(
        isLoading: false,
        errormessage: null,
        savePatientAddress: AddressModel(
          id: model.id,
          label: model.label,
          fullAddress: model.fullAddress,
          lat: model.lat,
          lng: model.lng,
          patientName: model.patientName,
          isHomeAddress: model.isHomeAddress,
        ),
        patientAddress: address,
      );
    } catch (e) {
      state = state.copyWith(
        errormessage: "error on saved pateint address $e",
        isLoading: false,
      );
      debugPrint("error on saved pateint address $e");
    }
  }

  Future<void> updatePatientAddress(AddressModel model) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      await _addressService.updateAddress(
        addressId: model.id,
        label: model.label,
        fullAddress: model.fullAddress,
        lat: model.lat,
        lng: model.lng,
        patientName: model.patientName,
        isHomeAddress: model.isHomeAddress,
      );
      final address = await _addressService.getSavedAddresses();
      state = state.copyWith(
        isLoading: false,
        errormessage: null,
        savePatientAddress: AddressModel(
          id: model.id,
          label: model.label,
          fullAddress: model.fullAddress,
          lat: model.lat,
          lng: model.lng,
          patientName: model.patientName,
          isHomeAddress: model.isHomeAddress,
        ),
        patientAddress: address,
      );
    } catch (e) {
      state = state.copyWith(
        errormessage: "error on update pateint address $e",
        isLoading: false,
      );
      debugPrint("error on update pateint address $e");
    }
  }

  Future<void> deletePatientAddress(String addressId) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      await _addressService.deleteAddress(addressId);
      final address = await _addressService.getSavedAddresses();
      state = state.copyWith(
        isLoading: false,
        errormessage: null,
        patientAddress: address,
      );
    } catch (e) {
      state = state.copyWith(
        errormessage: "error on get pateint address $e",
        isLoading: false,
      );
      debugPrint("error on get pateint address $e");
    }
  }

  Future<void> cancelRequestByNurse({
    required String response,
    required String appntId,
    required String nurseId,
  }) async {
    state = state.copyWith(isLoading: true, errormessage: null);
    try {
      await _service.cancelRequestByNurse(response: response, appntId: appntId);
      await loadNurseDashboard(nurseId);
      state = state.copyWith(isLoading: false, errormessage: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, errormessage: e.toString());
    }
  }
}

final appointmentProvider =
    StateNotifierProvider<AppointmentNotifierProvider, AppointmentState>((ref) {
      final appointment = AppointmentService();
      final patient = UserDetailsService();
      final address = AddressService();
      return AppointmentNotifierProvider(appointment, patient, address);
    });
// This satisfies the 'patientAppointmentsProvider' call in your Home Screen
final patientAppointmentsProvider = FutureProvider.family<
  List<Appointment>,
  String
>((ref, patientId) async {
  // Use the service directly to avoid modifying the other provider's state during initialization
  final service = AppointmentService();
  final list = await service.fetchAppointmentsForPatient(patientId);
  return list;
});

final nurseAppointmentsProvider = FutureProvider.family<
  List<Appointment>,
  String
>((ref, patientId) async {
  // Use the service directly to avoid modifying the other provider's state during initialization
  final service = AppointmentService();
  final list = await service.fetchAppointmentsForNurse(patientId);
  return list;
});
