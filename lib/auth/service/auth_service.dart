import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/models/user.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final CollectionReference usersCollection = FirebaseFirestore.instance
      .collection('users');
  Future<AppUser?> registerUser(
    String email,
    String password,
    AppUser users,
  ) async {
    try {
      UserCredential userData = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      User? firebaseUser = userData.user;
      if (firebaseUser != null) {
        firebaseUser.sendEmailVerification();
        await usersCollection.doc(firebaseUser.uid).set(users.registerToJson());
        return users;
      }
      print('authuser:"${_auth.currentUser!.email}');
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      return Future.error(e.message ?? 'Registration failed');
    } catch (e) {
      debugPrint('Unexpected error in AuthService: $e');
      return null;
    }
  }

  Future<String?> userSignIn(String email, String password) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      final user = credential.user;
      if (user != null) {
        if (user.emailVerified) {
          return "verified";
        } else {
          return "your email is not verified Please Register with New Email ";
        }
      }
      return 'Something Went Wrong';
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      switch (e.code) {
        case 'user-not-found':
          return 'No user found with that email.';
        case 'wrong-password':
          return 'Incorrect password for that email.';
        case 'invalid-email':
          return 'The email address is not valid.';
        case 'invalid-credential':
          return 'Invalid credentials. Please check your email and password.';
        case 'too-many-requests':
          return 'Too many login attempts. Please try again later.';
        default:
          return e.message ?? 'Sign-in failed. Please try again.';
      }
    } catch (e) {
      debugPrint('Unexpected error: $e');
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<String?> resetUserPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return null;
    } on FirebaseAuthException catch (e) {
      debugPrint('Firebase Auth Error: ${e.code} - ${e.message}');
      return e.message ?? 'Something Went Wrong Please Try Again';
    } catch (e) {
      debugPrint('Unexpected error: $e');
      return 'An unexpected error occurred. Please try again.';
    }
  }

  Future<bool> isUserEmailVerified() async {
    try {
      final user = _auth.currentUser;
      if (user == null) {
        return false;
      }

      await user.reload();
      final refreshedUser = _auth.currentUser;

      return refreshedUser?.emailVerified ?? false;
    } catch (e) {
      debugPrint('error happen emailverified: $e');
      return false;
    }
  }

  Future<bool> sendEmailVerification() async {
    try {
      final isVerifyUser = _auth.currentUser;
      if (isVerifyUser != null && !isVerifyUser.emailVerified) {
        await isVerifyUser.updateDisplayName(isVerifyUser.displayName);
        await isVerifyUser.sendEmailVerification();
        return true;
      }
      return true;
    } catch (e) {
      debugPrint('error happen send  emailverified: $e');
      return false;
    }
  }

  Future<void> isRoleSelected(String role) async {
    try {
      final id = _auth.currentUser?.uid;
      final data = {'role': role, "deviceToken": Appcontext.instance.fcmToken};
      await usersCollection.doc(id).set(data, SetOptions(merge: true));
    } catch (e) {
      debugPrint('error occur on the roleselection $e');
    }
  }

  Future<bool> checkUserCompleteProfile() async {
    bool? isProfileDone;

    try {
      final user = _auth.currentUser?.uid;
      if (user == null) throw Exception("User not signed in");

      final docSnapshot = await usersCollection.doc(user).get();

      if (docSnapshot.exists) {
        final data = docSnapshot.get('isProfileDone');
        isProfileDone = data;
      }
    } catch (e) {
      debugPrint('error occur on profile compelete$e');
      return false;
    }
    return isProfileDone ?? false;
  }

  // Future<AppUser> getUserDetsils() async {
  //   AppUser? userData;
  //   try {
  //     final user = _auth.currentUser?.uid;
  //     if (user == null) throw Exception("User not signed in");
  //     final docSnapshot = await usersCollection.doc(user).get();
  //     if (docSnapshot.exists) {
  //       final data = docSnapshot.data();
  //       final result = data as Map<String, dynamic>;
  //       userData = AppUser.fromJson(result);
  //       print('get user data $data');
  //       print('get user data from json${result}');
  //     }
  //   } catch (e) {
  //     debugPrint('error occur on get user details$e');
  //   }
  //   return userData ?? AppUser();
  // }
}
