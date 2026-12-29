import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/service/auth_service.dart';

class AuthState {
  String? errorMessage;
  AppUser? currentUser;
  bool? isLoading;
  final bool? isEmailVerified;
  final bool? isProfileDone;
  AuthState({
    this.errorMessage,
    this.currentUser,
    this.isLoading = false,
    this.isEmailVerified = false,
    this.isProfileDone,
  });
  AuthState copyWith({
    String? errorMessage,
    AppUser? currentUser,
    bool? isLoading,
    bool? isEmailVerified,
    bool? isProfileDone,
  }) {
    return AuthState(
      errorMessage: errorMessage ?? this.errorMessage,
      currentUser: currentUser ?? this.currentUser,
      isLoading: isLoading ?? this.isLoading,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      isProfileDone: isProfileDone ?? this.isProfileDone,
    );
  }
}

class AuthstateProvider extends StateNotifier<AuthState> {
  final AuthService service;
  AuthstateProvider(this.service) : super(AuthState());
  Future<bool?> userRegister(
    String email,
    String password,
    AppUser user,
  ) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final registeredUser = await service.registerUser(email, password, user);
      if (registeredUser != null) {
        state = state.copyWith(
          currentUser: registeredUser,
          isLoading: false,
          errorMessage: null,
        );
        return true;
      } else {
        state = state.copyWith(
          errorMessage: 'Registration failed. Please try again.',
          isLoading: false,
        );
      }
      return false;
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message ?? 'unknown error',
      );
      return false;
    } catch (e) {
      state = state.copyWith(errorMessage: e.toString(), isLoading: false);
      print('error provider: $e');
      return false;
    }
  }

  Future<bool?> userSignIn(String email, String password) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final result = await service.userSignIn(email, password);
      if (result == 'verified') {
        state = state.copyWith(isLoading: false, errorMessage: null);
        return true;
      } else {
        state = state.copyWith(isLoading: false, errorMessage: result);
        return false;
      }
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message ?? 'unknown error',
      );
      return false;
    } catch (e) {
      debugPrint('Error on sign in: $e');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> userResetPassword(String email) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await service.resetUserPassword(email);
      if (result == null) {
        state = state.copyWith(isLoading: false, errorMessage: null);
        return true;
      } else {
        state = state.copyWith(isLoading: true, errorMessage: result);
        return false;
      }
    } on FirebaseAuthException catch (e) {
      state = state.copyWith(
        isLoading: false,
        errorMessage: e.message ?? 'unknown error',
      );
      return false;
    } catch (e) {
      debugPrint('Error on RestPassword in: $e');
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return false;
    }
  }

  Future<bool> isUserEmailVerified() async {
    try {
      final result = await service.isUserEmailVerified();
      state = state.copyWith(isEmailVerified: result);
      return result;
    } catch (e) {
      debugPrint('error occur on verifedemail provider$e');
      state = state.copyWith(isEmailVerified: false);
      return false;
    }
  }

  Future<bool> sendVerificationemail() async {
    try {
      final result = await service.sendEmailVerification();
      return result;
    } catch (e) {
      debugPrint('error occur on sendemail provider$e');
      return false;
    }
  }

  Future<void> isRoleSelected(String role) async {
    try {
      await service.isRoleSelected(role);
    } catch (e) {
      debugPrint('error occur on role selected provider$e');
    }
  }

  Future<bool> isUserCompleteInfo() async {
    bool? isDoneOrNot;
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final result = await service.checkUserCompleteProfile();
      isDoneOrNot = result;
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        isProfileDone: result,
      );
    } catch (e) {
      debugPrint('error occur onauth provider profile check $e');
    }
    return isDoneOrNot ?? false;
  }

  // Future<void> getUserProfileInfo() async {
  //   state = state.copyWith(isLoading: true, errorMessage: null);
  //   await Future.delayed(Duration(seconds: 3));
  //   try {
  //     final data = await service.getUserDetsils();
  //     if (data == null) return;
  //     state = state.copyWith(
  //       isLoading: false,
  //       errorMessage: null,
  //       currentUser: data,
  //     );
  //   } catch (e) {
  //     state = state.copyWith(isLoading: false, errorMessage: e.toString());
  //     debugPrint('error occur on get user provider data $e');
  //   }
  // }
}

final authProvider = StateNotifierProvider<AuthstateProvider, AuthState>((ref) {
  final service = AuthService();
  return AuthstateProvider(service);
});
