import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class Appcontext with ChangeNotifier {
  factory Appcontext() => instance;

  Appcontext._internal();

  static final Appcontext instance = Appcontext._internal();

  late final SharedPreferences _prefs;
  //final FirebaseAuth _auth = FirebaseAuth.instance;
  Future<void> initialize() async {
    _prefs = await SharedPreferences.getInstance();
  }

  static const _hasSeenOnboardingKey = 'hasSeenOnboarding';

  bool get hasSeenOnboarding => _prefs.getBool(_hasSeenOnboardingKey) ?? false;

  Future<void> setHasSeenOnboarding(bool value) async {
    await _prefs.setBool(_hasSeenOnboardingKey, value);
  }

  static const userSignInSuccessfull = 'User SIgin Successfully';
  bool get isSignedIn => _prefs.getBool(userSignInSuccessfull) ?? false;

  Future<void> setUserSignInTrue(bool value) async {
    await _prefs.setBool(userSignInSuccessfull, value);
    notifyListeners();
  }

  static const _hasSetupCompeleted = 'setIntoHomeScreen';
  bool get hasSetupCompeleted => _prefs.getBool(_hasSetupCompeleted) ?? false;
  Future<void> isUserSetupTheirRole(bool value) async {
    await _prefs.setBool(_hasSetupCompeleted, value);
  }

  static const _userRole = 'userRole';

  String? get userRole => _prefs.getString(_userRole);

  Future<void> setUserRole(String role) async {
    await _prefs.setString(_userRole, role);
    notifyListeners();
  }

  Future<void> clearUserRole() async {
    await _prefs.remove(_userRole);
  }

  Future<void> getFCMToken(String token) async {
    await _prefs.setString('userFCM', token);
  }

  String? get fcmToken => _prefs.getString('userFCM');

  static const userCompleteInfo = 'isProfileDone';
  bool get isProfileDone => _prefs.getBool(userCompleteInfo) ?? false;

  Future<void> setProfileComplete(bool value) async {
    await _prefs.setBool(userCompleteInfo, value);
    notifyListeners();
  }

  ///change the language
  static const nativeLanguage = 'changeLanguage';
  bool get isNativeLanguage => _prefs.getBool(nativeLanguage) ?? false;

  Future<void> setNativeLanguage(bool value) async {
    await _prefs.setBool(nativeLanguage, value);
    notifyListeners();
  }
}

final languageProvider = StateProvider<bool>(
  (ref) => Appcontext.instance.isNativeLanguage,
);
