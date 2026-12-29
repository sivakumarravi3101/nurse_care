import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:nurse_care/appointment/model/appointment.dart';
import 'package:nurse_care/nurse/enum/status_enum.dart';

class AppointmentService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _db = FirebaseFirestore.instance;

  /// Add new appointment
  Future<String> createAppointment(Appointment appointment) async {
    try {
      final docRef = await _db
          .collection('appointments')
          .add(appointment.toMap());
      return docRef.id;
    } catch (e) {
      debugPrint(" Error adding appointment: $e");
      rethrow;
    }
  }

  /// Fetch appointments for a patient (one-time)
  Future<List<Appointment>> fetchAppointmentsForPatient(
    String patientId,
  ) async {
    try {
      final snapshot =
          await _db
              .collection('appointments')
              .where('patientId', isEqualTo: patientId)
              .where("isDeleted", isEqualTo: false)
              .orderBy('appointmentTime')
              .get();
      debugPrint(" success fetching patient appointments: ");
      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint(" Error fetching patient appointments: $e");
      return [];
    }
  }

  /// Fetch appointments for a nurse (one-time)
  Future<List<Appointment>> fetchAppointmentsForNurse(String nurseId) async {
    try {
      final snapshot =
          await _db
              .collection('appointments')
              .where('assignedNurseId', isEqualTo: nurseId)
              .where('status', isEqualTo: 'assigned_by_admin')
              .orderBy('appointmentTime')
              .get();

      return snapshot.docs
          .map((doc) => Appointment.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      debugPrint("Error fetching nurse appointments: $e");
      return [];
    }
  }

  Future<Appointment> fetchAppointmentById(String id) async {
    try {
      final snapshot = await _db.collection('appointments').doc(id).get();

      if (snapshot.exists) {
        final data = snapshot.data();
        final result = data as Map<String, dynamic>;
        return Appointment.fromMap(result, snapshot.id);
      } else {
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
    } catch (e) {
      debugPrint("Error fetching nurse appointments: $e");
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

  /// Update appointment status
  Future<String> updateStatus(String appointmentId, String newStatus) async {
    await _db.collection('appointments').doc(appointmentId).update({
      'status': newStatus,
    });
    return newStatus;
  }

  /// Delete appointment
  Future<void> deleteAppointment(String appointmentId) async {
    await _db.collection('appointments').doc(appointmentId).delete();
  }

  Future<String> createAppointmentNotification({
    required String nurseId,
    required String patientId,
    required String appointmentId,
    required String message,
    required String status,
  }) async {
    final batch = FirebaseFirestore.instance.batch();

    final noteRef =
        FirebaseFirestore.instance.collection('notifications').doc();
    batch.set(noteRef, {
      'toUserId': nurseId,
      'fromUserId': patientId,
      'title': 'New appointment request',
      'body': message,
      'relatedType': 'appointment',
      'relatedId': appointmentId,
      'timestamp': FieldValue.serverTimestamp(),
      'read': false,
      'status': status,
    });

    await batch.commit();
    return noteRef.id;
  }

  Future<bool> checkUserMedDocument(String appointmentId) async {
    try {
      final user = _auth.currentUser?.uid;
      if (user == null) throw Exception("User not signed in");

      final doc = await _db.collection("appointments").doc(appointmentId).get();

      if (!doc.exists) {
        debugPrint("Appointment not found: $appointmentId");
        return false;
      }

      final data = doc.data();
      if (data == null) return false;

      return data["isAccessDocument"] ?? false;
    } catch (e) {
      debugPrint('error occur on access document$e');
      return false;
    }
  }

  ////new admin feature request service layer ////
  Future<void> cancelRequestByNurse({
    required String response,
    required String appntId,
  }) async {
    try {
      await _db.collection('appointments').doc(appntId).update({
        "status": AppointmentStatus.rejectedByNurse.value,
        "nurseResponse": response,
        'nurseRespondedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      debugPrint("update nurse cancel request $e");
    }
  }

  Future<void> assignNurseByAdmin({
    required String appointmentId,
    required String adminId,
    required String nurseId,
    required String? priority,
  }) async {
    try {
      final now = Timestamp.now();

      final int expiryMinutes = priority?.toLowerCase() == 'urgent' ? 7 : 10;

      final expiresAt = Timestamp.fromDate(
        DateTime.now().add(Duration(minutes: expiryMinutes)),
      );

      await _db.collection('appointments').doc(appointmentId).update({
        'adminId': adminId,
        'assignedNurseId': nurseId,

        ///'excludedNurseIds':nurseId is the issue cause of excludes nurse id and shown on the ui ,
        'assignedAt': now,
        'expiresAt': expiresAt,
        'nurseId': null,
        'nurseResponse': null,
        'nurseRespondedAt': null,
        'status': AppointmentStatus.assignedByAdmin.value,
        'isLocked': false,
      });
    } catch (e) {
      debugPrint('Error assigning nurse by admin: $e');
      rethrow;
    }
  }

  Future<void> removeNurseFromExcludedAndReassign({
    required String appointmentId,
    required String adminId,
    required String nurseId,
    required String? priority,
  }) async {
    try {
      final now = Timestamp.now();

      final int expiryMinutes = priority?.toLowerCase() == 'urgent' ? 7 : 10;

      final expiresAt = Timestamp.fromDate(
        DateTime.now().add(Duration(minutes: expiryMinutes)),
      );

      await _db.collection('appointments').doc(appointmentId).update({
        // remove nurse from excluded list
        'excludedNurseIds': FieldValue.arrayRemove([nurseId]),
        // assign the nurse
        'adminId': adminId,
        'assignedNurseId': nurseId,
        'assignedAt': now,
        'expiresAt': expiresAt,
        'nurseId': null,
        'nurseResponse': null,
        'nurseRespondedAt': null,
        'status': 'assigned_by_admin',
        'isLocked': false,
      });
    } catch (e) {
      debugPrint('Error in override reassign: $e');
      rethrow;
    }
  }

  Future<bool> nurseAcceptAppointment({
    required String appointmentId,
    required String nurseId,
    GeoPoint? nurseLocation,
  }) async {
    return _db.runTransaction((tx) async {
      final ref = _db.collection('appointments').doc(appointmentId);
      final snap = await tx.get(ref);

      if (!snap.exists) return false;

      final data = snap.data()!;
      if (data['isLocked'] == true) return false;

      if (data['assignedNurseId'] != nurseId) return false;

      tx.update(ref, {
        'nurseId': nurseId,
        'nurseResponse': 'accepted the request',
        'nurseRespondedAt': FieldValue.serverTimestamp(),
        'status': 'accepted_by_nurse',
        'expiresAt': null,
        'isLocked': true,
        'nurseLocation': nurseLocation,
      });

      return true;
    });
  }

  Future<void> nurseRejectAppointment({
    required String appointmentId,
    required String nurseId,
  }) async {
    final ref = _db.collection('appointments').doc(appointmentId);

    await _db.runTransaction((tx) async {
      final snap = await tx.get(ref);
      if (!snap.exists) return;

      final data = snap.data()!;
      if (data['assignedNurseId'] != nurseId) return;
      if (data['isLocked'] == true) return;

      tx.update(ref, {
        'assignedNurseId': null,
        'expiresAt': null,
        'nurseResponse': 'rejected the request',
        'nurseRespondedAt': FieldValue.serverTimestamp(),
        'status': 'rejected_by_nurse',
        'isLocked': false,
        'excludedNurseIds': FieldValue.arrayUnion([nurseId]),
      });
    });
  }

  Future<List<Appointment>> fetchAcceptedAppointmentsForNurse(
    String nurseId,
  ) async {
    final snapshot =
        await _db
            .collection('appointments')
            .where('nurseId', isEqualTo: nurseId)
            .where("isDeleted", isEqualTo: false)
            .where('status', isEqualTo: 'accepted_by_nurse')
            .orderBy('appointmentTime')
            .get();

    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<Appointment>> fetchAppointmentsForAdmin() async {
    final snapshot =
        await _db
            .collection('appointments')
            .where(
              'status',
              whereIn: ['created', 'rejected_by_nurse', 'assigned_by_admin'],
            )
            .where("isDeleted", isEqualTo: false)
            .orderBy('createdAt', descending: true)
            .get();
    print(
      "data is ${snapshot.docs.map((doc) => Appointment.fromMap(doc.data(), doc.id)).toList()}",
    );
    return snapshot.docs
        .map((doc) => Appointment.fromMap(doc.data(), doc.id))
        .toList();
  }

  Future<List<Appointment>> getAllActiveAppointmentsForBusyCheck() async {
    try {
      final snapshot =
          await FirebaseFirestore.instance
              .collection('appointments')
              .where(
                'status',
                whereIn: [
                  'created',
                  'assigned_by_admin',
                  'accepted_by_nurse',
                  'rejected_by_nurse',
                ],
              )
              .where('isDeleted', isEqualTo: false)
              .get();

      final allActive =
          snapshot.docs
              .map((doc) => Appointment.fromMap(doc.data(), doc.id))
              .toList();

      // store in provider state for busy check use
      return allActive;
    } catch (e) {
      debugPrint('Error fetching all active: $e');
      return [];
    }
  }

  Future<void> deleteUnwantedNurses() async {
    // 1. Get a reference to the collection
    final CollectionReference nursesCollection = FirebaseFirestore.instance
        .collection('appointments'); // Replace with your collection name

    // 2. Retrieve all documents
    QuerySnapshot snapshot = await nursesCollection.get();

    // 3. Iterate over the results and delete documents that match the criteria
    for (DocumentSnapshot doc in snapshot.docs) {
      // Check if the 'nurse' field is not equal to 3
      if (doc['nurseId'] != "rpxtPf8WujOsbxNXmOQjQCRFVbt2") {
        await doc.reference.delete(); //

        print('Deleted document with ID: ${doc.id}');
      }
    }

    print('Deletion complete.');
  }
}
