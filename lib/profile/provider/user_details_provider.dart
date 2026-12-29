import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/profile/service/user_details_service.dart';

class UserState {
  String? errorMessage;
  AppUser? updateUser;
  bool? isLoading;
  final bool? isEmailVerified;
  final List<AppUser>? nurses;
  final AppUser? admin;
  final AppUser? nurse;
  UserState({
    this.errorMessage,
    this.updateUser,
    this.isLoading = false,
    this.isEmailVerified = false,
    this.nurses,
    this.admin,
    this.nurse,
  });
  UserState copyWith({
    String? errorMessage,
    AppUser? updateUser,
    bool? isLoading,
    bool? isEmailVerified,
    List<AppUser>? nurses,
    AppUser? admin,
    AppUser? nurse,
  }) {
    return UserState(
      errorMessage: errorMessage ?? this.errorMessage,
      updateUser: updateUser ?? this.updateUser,
      isLoading: isLoading ?? this.isLoading,
      isEmailVerified: isEmailVerified ?? this.isEmailVerified,
      nurses: nurses ?? this.nurses,
      admin: admin ?? this.admin,
      nurse: nurse ?? this.nurse,
    );
  }
}

class UserDetailsProvider extends StateNotifier<UserState> {
  final UserDetailsService service;
  UserDetailsProvider(this.service) : super(UserState());

  Future<void> updateUserDetails(AppUser updateUser) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await service.updateUserDetails(updateUser);
      state = state.copyWith(isLoading: false, updateUser: updateUser);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on updateuser $e');
    }
  }

  Future<AppUser> getUserProfileInfo() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final data = await service.getUserDetsils();
      if (data == null) return AppUser();

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: data,
      );
      return data;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user provider data $e');
      return AppUser();
    }
  }

  Future<AppUser> getUserAdminInfo() async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final data = await service.getUserAdminDetsils();
      final user = await service.getUserDetsils();
      if (data == null) return AppUser();
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
        admin: AppUser(
          name: data.name,
          email: data.email,
          phone: data.phone,
          deviceToken: data.deviceToken,
        ),
      );
      return data;
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user provider data $e');
      return AppUser();
    }
  }

  Future<void> updateUserProfileImage(String? image) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await service.updateProfileImage(image);

      state = state.copyWith(isLoading: false, errorMessage: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user provider data $e');
    }
  }

  Future<AppUser> getPatientById(String? id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await service.getPatientDetsilsById(id);
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
      );
      return user;
    } catch (e) {
      debugPrint("error occur on getuser by id$e");
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return AppUser();
    }
  }

  Future<AppUser> getNurseById(String? id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final user = await service.getPatientDetsilsById(id);
      state = state.copyWith(isLoading: false, errorMessage: null, nurse: user);
      return user;
    } catch (e) {
      debugPrint("error occur on getuser by id$e");
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      return AppUser();
    }
  }

  Future<void> updateAllergies(String allergies, String? fieldName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final user = await service.getUserDetsils();
      await service.addMedications(allergies, fieldName ?? '');

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user allergies provider data $e');
    }
  }

  Future<void> deleteItemsByIndex(int allergies, String? fieldName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      final user = await service.getUserDetsils();
      await service.deleteItemsByIndex(allergies, fieldName);

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user allergies provider data $e');
    }
  }

  Future<void> deleteDocsByIndex(int allergies, String? fieldName) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await service.deleteDocsByIndex(allergies, fieldName);
      final user = await service.getUserDetsils();
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user allergies provider data $e');
    }
  }

  Future<void> uploadMedicalDocs(
    MedicalHistory allergies, {
    String? key,
  }) async {
    state = state.copyWith(isLoading: true, errorMessage: null);

    try {
      await service.uploadMedicalDoc(allergies, key: key ?? "");
      final user = await service.getUserDetsils();

      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
      debugPrint('error occur on get user medical doc  provider data $e');
    }
  }

  Future<void> getListOfNurses() async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      final data = await service.getNearbyNurses();
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        nurses: data,
      );
      print("the list of nurses in provider ${data.length}");
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> updateNurseDetails(AppUser data) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await service.updateNurseDetails(data);
      state = state.copyWith(isLoading: false, errorMessage: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> updateNurseAvailable(bool data, String id) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await service.updateIsAvailable(data);
      final user = await service.getPatientDetsilsById(id);
      state = state.copyWith(
        isLoading: false,
        errorMessage: null,
        updateUser: user,
      );
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }

  Future<void> updateFcmToken(String data) async {
    state = state.copyWith(isLoading: true, errorMessage: null);
    try {
      await service.updateFcmToken(data);
      state = state.copyWith(isLoading: false, errorMessage: null);
    } catch (e) {
      state = state.copyWith(isLoading: false, errorMessage: e.toString());
    }
  }
}

final userdetailsProvider =
    StateNotifierProvider<UserDetailsProvider, UserState>((ref) {
      final service = UserDetailsService();
      return UserDetailsProvider(service);
    });

final nurseDetailsProvider = FutureProvider.family<AppUser, String>((
  ref,
  nurseId,
) async {
  final service = UserDetailsService();
  final data = await service.getPatientDetsilsById(nurseId);
  return data;
});
