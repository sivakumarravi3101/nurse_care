import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/modules/constant/user_role.dart';

class UserDetailsService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference usersCollection = FirebaseFirestore.instance
      .collection('users');

  Future<void> updateUserDetails(AppUser updateUser) async {
    try {
      final user = _auth.currentUser?.uid;
      if (user == null) throw Exception("User not signed in");
      await usersCollection.doc(user).update(updateUser.toJson());
    } catch (e) {
      debugPrint('error occur on updateuser details$e');
    }
  }

  Future<AppUser> getUserDetsils() async {
    AppUser? userData;
    try {
      final user = _auth.currentUser?.uid;
      if (user == null) throw Exception("User not signed in");
      final docSnapshot = await usersCollection.doc(user).get();
      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        final result = data as Map<String, dynamic>;
        userData = AppUser.fromJson(result, docSnapshot.id);
        print('get user data $data');
        print('get user data from json${result}');
      }
      return userData ?? AppUser();
    } catch (e) {
      debugPrint('error occur on get user details all $e');
      return AppUser();
    }
  }

  Future<AppUser> getUserAdminDetsils() async {
    AppUser? userData;
    try {
      final user = _auth.currentUser?.uid;
      if (user == null) throw Exception("User not signed in");
      // final docSnapshot =
      //     await usersCollection
      //         .where('role', isEqualTo: UserRole.admin)
      //         .limit(1)
      //         .get();
      final querySnapshot =
          await usersCollection
              .where(
                'role',
                isEqualTo: UserRole.admin,
              ) // Use .name if storing as String
              .limit(1)
              .get();

      if (querySnapshot.docs.isNotEmpty) {
        // 1. Get the first document from the list
        final docSnapshot = querySnapshot.docs.first;

        // 2. Extract the data as a Map
        final data = docSnapshot.data() as Map<String, dynamic>;

        // 3. Return the parsed object

        print('get user data $data');
        print('get user data from json${data}');
        return AppUser.fromAdmin(docSnapshot.id, data);
      }
      return userData ?? AppUser();
    } catch (e) {
      debugPrint('error occur on get user details all $e');
      return AppUser();
    }
  }

  Future<AppUser> getPatientDetsilsById(String? id) async {
    AppUser? userData;
    try {
      final user = _auth.currentUser?.uid;
      if (user == null) throw Exception("User not signed in");
      final docSnapshot = await usersCollection.doc(id).get();
      if (docSnapshot.exists) {
        final data = docSnapshot.data();
        final result = data as Map<String, dynamic>;
        userData = AppUser.fromJson(result, docSnapshot.id);
        print('get user data $data');
        print('get user data from json${result}');
      }
    } catch (e) {
      debugPrint('error occur on get user details by Id$e');
    }
    return userData ?? AppUser();
  }

  Future<void> updateProfileImage(String? imageUrl) async {
    try {
      final user = _auth.currentUser?.uid;
      final Map<String, dynamic> profileImage = {'profileImageUrl': imageUrl};
      await usersCollection.doc(user).update(profileImage);
    } catch (e) {
      debugPrint('error occur on update profile image $e');
    }
  }

  Future<void> addMedications(String allergies, String fieldName) async {
    try {
      final user = _auth.currentUser?.uid;
      final Map<String, dynamic> data = {
        fieldName: FieldValue.arrayUnion([allergies]),
      };
      await usersCollection.doc(user).update(data);
    } catch (e) {
      debugPrint('error occur on update allergies $e');
    }
  }

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  Future<void> deleteItemsByIndex(int indexToDelete, String? fieldName) async {
    final user = _auth.currentUser?.uid;
    if (user == null) return;
    final docRef = usersCollection.doc(user);

    try {
      // Run the operation within a transaction
      await _firestore.runTransaction((transaction) async {
        // 1. READ the current document state
        DocumentSnapshot snapshot = await transaction.get(docRef);

        // Check if the document and the field exist
        if (!snapshot.exists || snapshot.data() == null) {
          throw Exception("Document does not exist or has no data.");
        }

        // Convert the data to a map and extract the 'allergies' list
        final data = snapshot.data() as Map<String, dynamic>;
        List<dynamic> currentAllergies = data[fieldName] ?? [];

        // 2. MODIFY the list in memory
        if (indexToDelete >= 0 && indexToDelete < currentAllergies.length) {
          // Remove the element at the specified index
          currentAllergies.removeAt(indexToDelete);
        } else {
          debugPrint('Invalid index for array deletion: $indexToDelete');
          return; // Exit transaction if index is invalid
        }

        // 3. WRITE the entire modified list back to the document
        transaction.update(docRef, {'$fieldName': currentAllergies});
      });

      debugPrint('$fieldName at index $indexToDelete deleted successfully.');
    } catch (e) {
      debugPrint('Error on deleting array index in transaction: $e');
    }
  }

  Future<void> uploadMedicalDoc(
    MedicalHistory doc, {
    String key = 'medicalHistory',
  }) async {
    try {
      final user = _auth.currentUser?.uid;
      await usersCollection.doc(user).set({
        key: FieldValue.arrayUnion([doc.toJson()]),
      }, SetOptions(merge: true));
    } catch (e) {
      debugPrint('error occur on upload data$e');
    }
  }

  Future<List<AppUser>> getNearbyNurses() async {
    final pos = await LocationService.getCurrentPosition();
    if (pos == null) return [];

    final query =
        await FirebaseFirestore.instance
            .collection('users')
            .where('role', isEqualTo: 'nurse')
            .get();
    print("the count of nurses ${query.docs.length}");
    List<AppUser> nearbyNurses = [];

    for (var doc in query.docs) {
      final data = doc.data();

      // final GeoPoint? geo = data['location'];
      // if (geo == null) continue;

      // final distance = LocationUtils.calculateDistanceKm(
      //   pos.latitude,
      //   pos.longitude,
      //   geo.latitude,
      //   geo.longitude,
      // );

      nearbyNurses.add(AppUser.fromFirestore(doc.id, data));
    }
    print("the list of nurses ${nearbyNurses.map((e) => e.name)}");
    return nearbyNurses;
  }

  Future<void> updateNurseDetails(AppUser nurse) async {
    final uid = FirebaseAuth.instance.currentUser?.uid;
    if (uid == null) return;

    await FirebaseFirestore.instance.collection("users").doc(uid).update({
      "qualification": nurse.qualification,
      "experienceYears": nurse.experienceYears,
      "specialization": nurse.specialization,
      "licenseNumber": nurse.licenseNumber,
      "baseFee": nurse.baseFee,
      "visitFeePerKm": nurse.visitFeePerKm,
      "availableDays": nurse.availableDays,
      "workingHoursStart": nurse.workingHoursStart,
      "workingHoursEnd": nurse.workingHoursEnd,
      "isProfileDone": true,
      "serviceRadius": nurse.serviceRadius,
      "profileImageUrl": nurse.profileImageUrl,
    });
  }

  Future<void> updateIsAvailable(bool isAvailable) async {
    try {
      final user = _auth.currentUser?.uid;
      final Map<String, dynamic> available = {'isAvailable': isAvailable};
      await usersCollection.doc(user).update(available);
    } catch (e) {
      debugPrint("error occur on update isAvailable $e");
    }
  }

  Future<void> updateFcmToken(String token) async {
    try {
      final user = _auth.currentUser?.uid;
      final Map<String, dynamic> available = {'deviceToken': token};
      await usersCollection.doc(user).update(available);
    } catch (e) {
      debugPrint("error occur on update isAvailable $e");
    }
  }

  Future<void> deleteDocsByIndex(int indexToDelete, String? fieldName) async {
    final user = _auth.currentUser?.uid;
    if (user == null) return;
    final docRef = usersCollection.doc(user);

    try {
      // Run the operation within a transaction
      await _firestore.runTransaction((transaction) async {
        // 1. READ the current document state
        DocumentSnapshot snapshot = await transaction.get(docRef);

        // Check if the document and the field exist
        if (!snapshot.exists || snapshot.data() == null) {
          throw Exception("Document does not exist or has no data.");
        }

        // Convert the data to a map and extract the 'allergies' list
        final data = snapshot.data() as Map<String, dynamic>;
        List<dynamic> currentAllergies = data[fieldName] ?? [];

        // 2. MODIFY the list in memory
        if (indexToDelete >= 0 && indexToDelete < currentAllergies.length) {
          // Remove the element at the specified index
          currentAllergies.removeAt(indexToDelete);
        } else {
          debugPrint('Invalid index for array deletion: $indexToDelete');
          return; // Exit transaction if index is invalid
        }

        // 3. WRITE the entire modified list back to the document
        transaction.update(docRef, {'$fieldName': currentAllergies});
      });

      debugPrint('$fieldName at index $indexToDelete deleted successfully.');
    } catch (e) {
      debugPrint('Error on deleting array index in transaction: $e');
    }
  }
}
