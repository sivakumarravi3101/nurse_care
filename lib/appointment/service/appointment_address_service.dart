import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:nurse_care/appointment/model/appointment_address_model.dart';

class AddressService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final String? uid = FirebaseAuth.instance.currentUser?.uid;
  // 2. Save Address to User Subcollection
  Future<void> saveAddress({
    required String label,
    required String fullAddress,
    required double lat,
    required double lng,
    required String patientName,
    required bool isHomeAddress,
  }) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    // Use .add() so Firebase auto-generates the Address ID
    // Path: users/{uid}/addresses/{addressId}
    await _db.collection('users').doc(uid).collection('addresses').add({
      'label': label, // "Grandma's House"
      'fullAddress': fullAddress,
      'lat': lat,
      'lng': lng,
      'patientName': patientName,
      'createdAt': FieldValue.serverTimestamp(),
      'isHomeAddress': isHomeAddress,
    });
  }

  // 3. Fetch Addresses (Stream for Real-time UI)
  // Fetch Addresses once using Future
  Future<List<AddressModel>> getSavedAddresses() async {
    try {
      final uid = FirebaseAuth.instance.currentUser?.uid;

      // Safety check for unauthenticated users
      if (uid == null) {
        throw Exception("User not authenticated");
      }

      final querySnapshot =
          await _db
              .collection('users')
              .doc(uid)
              .collection('addresses')
              .orderBy('createdAt', descending: true)
              .get();
      print(
        "the data of the address list ${querySnapshot.docs.map((doc) => AddressModel.fromMap(doc.data(), doc.id).id)}",
      );
      // Mapping the documents to our Model
      return querySnapshot.docs
          .map((doc) => AddressModel.fromMap(doc.data(), doc.id))
          .toList();
    } catch (e) {
      // You can log the error here to your preferred logging service
      print("Error fetching addresses: $e");
      // Rethrow or return an empty list based on your UI needs
      throw Exception("Failed to load addresses. Please try again.");
    }
  }

  // 4. Update existing address
  Future<void> updateAddress({
    required String addressId,
    required String label,
    required String patientName,
    required String fullAddress,
    required double lat,
    required double lng,
    required bool isHomeAddress,
  }) async {
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .doc(addressId)
        .update({
          'label': label,
          'patientName': patientName,
          'fullAddress': fullAddress,
          'lat': lat,
          'lng': lng,
          'updatedAt': FieldValue.serverTimestamp(),
          'isHomeAddress': isHomeAddress,
        });
  }

  // 5. Delete an address
  Future<void> deleteAddress(String addressId) async {
    if (uid == null) return;

    await _db
        .collection('users')
        .doc(uid)
        .collection('addresses')
        .doc(addressId)
        .delete();
  }
}
