import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:local_auth/local_auth.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/layout/bottom_nav_bar/provider/dashboard_provider.dart';
import 'package:nurse_care/profile/enums/respective_navigate_pages_enum.dart';
import 'package:nurse_care/profile/screen/delete_account.dart';
import 'package:nurse_care/profile/screen/medical_history_page.dart';
import 'package:nurse_care/profile/screen/privacy_policy_page.dart';
import 'package:nurse_care/profile/screen/profile_page.dart';
import 'package:nurse_care/profile/screen/terms_condition_page.dart';

class SettingPage extends ConsumerStatefulWidget {
  const SettingPage({super.key});
  static const String path = '/profile_setting';

  @override
  ConsumerState<SettingPage> createState() => _SettingPageState();
}

class _SettingPageState extends ConsumerState<SettingPage> {
  final LocalAuthentication auth = LocalAuthentication();
  bool biometricAvailable = false;
  bool isLoading = false;

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _checkBiometricAvailablity();
    });
  }

  Future<void> _checkBiometricAvailablity() async {
    try {
      bool available = await auth.canCheckBiometrics;
      setState(() {
        biometricAvailable = available;
      });
    } catch (e) {
      debugPrint('error occur on $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTamil = ref.watch(languageProvider);
    return Container(
      // Width and dynamic height
      width: context.width,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(25),
          topRight: Radius.circular(25),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min, // Very important: makes it responsive
        children: [
          // --- Modern Drag Handle ---
          const SizedBox(height: 12),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.grey[300],
              borderRadius: BorderRadius.circular(10),
            ),
          ),
          const SizedBox(height: 20),

          // --- Header ---
          Text(
            isTamil ? "அமைப்புகள்" : 'Settings',
            style: TextStyles.commonHeading.copyWith(fontSize: 20),
          ),
          const SizedBox(height: 10),

          // --- The List Content ---
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: SettingsListWidget(
              settingData: isTamil ? settingDataTamil : settingData,
              navigateToRespectivePages: navigateToRespectivePages,
              biometricAvailable: biometricAvailable,
              auth: auth,
            ),
          ),
          const SizedBox(height: 30), // Extra space for bottom safe area
        ],
      ),
    );
  }

  Future<void> navigateToRespectivePages(NavigateToPages page) async {
    final isTamil = ref.watch(languageProvider);
    switch (page) {
      case NavigateToPages.medicalHistory:
        context.push(SettingPage.path);
        break;
      case NavigateToPages.privacyPolicy:
        context.push(PrivacyPolicyPage.path);
        break;
      case NavigateToPages.termsCondition:
        context.push(TermsConditionPage.path);
        break;
      case NavigateToPages.logout:
        showDialog(
          context: context,
          builder:
              (context) => AlertDialog(
                title: Text(
                  isTamil ? "வெளியேறுவதை உறுதிப்படுத்தவும்" : "Confirm Logout",
                ),
                content: Text(
                  isTamil
                      ? "நீங்கள் நிச்சயமாக வெளியேற விரும்புகிறீர்களா?"
                      : "Are you sure you want to logout?",
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: Text(isTamil ? "ரத்து செய்" : "Cancel"),
                  ),
                  ElevatedButton(
                    // style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
                    onPressed: () async {
                      await Appcontext.instance.clearUserRole();
                      await Appcontext.instance.setUserSignInTrue(false);
                      DashboardProvider.instance.changeIndex(0);
                      context.go(LoginScreen.path);
                    },
                    child: Text(
                      isTamil ? "வெளியேறு" : "Logout",
                      style: TextStyles.elevatedButtonTextStyle,
                    ),
                  ),
                ],
              ),
        );

        break;
      case NavigateToPages.deleteAccount:
        context.push(DeleteAccount.path);
        break;
    }
  }
}

class SettingCardData {
  final IconData? leadingIcon;
  final String? title;
  final IconData? trailingIcon;
  final bool? isMedicalReport;
  final NavigateToPages? navigateToPages;

  SettingCardData({
    this.leadingIcon,
    this.title,
    this.trailingIcon,
    this.isMedicalReport,
    this.navigateToPages,
  });
}

final List<SettingCardData> settingData = [
  SettingCardData(
    leadingIcon: (Icons.history),
    title: 'Medical History',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: true,
  ),
  SettingCardData(
    leadingIcon: (Icons.privacy_tip),
    title: 'Privacy & Policy',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.privacyPolicy,
  ),
  SettingCardData(
    leadingIcon: (Icons.description),
    title: 'Terms & condition',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.termsCondition,
  ),
  SettingCardData(
    leadingIcon: (Icons.logout_rounded),
    title: 'Logout',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.logout,
  ),
  SettingCardData(
    leadingIcon: (Icons.delete),
    title: 'Delete Account',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.deleteAccount,
  ),
];
final List<SettingCardData> settingDataTamil = [
  SettingCardData(
    leadingIcon: (Icons.history),
    title: 'மருத்துவ வரலாறு',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: true,
  ),
  SettingCardData(
    leadingIcon: (Icons.privacy_tip),
    title: 'தனியுரிமை & கொள்கை',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.privacyPolicy,
  ),
  SettingCardData(
    leadingIcon: (Icons.description),
    title: 'விதிமுறைகள் & நிபந்தனை',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.termsCondition,
  ),
  SettingCardData(
    leadingIcon: (Icons.logout_rounded),
    title: 'வெளியேறு',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.logout,
  ),
  SettingCardData(
    leadingIcon: (Icons.delete),
    title: 'கணக்கை நீக்கு',
    trailingIcon: (Icons.navigate_next),
    isMedicalReport: false,
    navigateToPages: NavigateToPages.deleteAccount,
  ),
];

class SettingsListWidget extends ConsumerWidget {
  final List<dynamic> settingData; // Pass your data list here
  final Function(NavigateToPages) navigateToRespectivePages;
  final bool biometricAvailable;
  final dynamic auth;

  const SettingsListWidget({
    super.key,
    required this.settingData,
    required this.navigateToRespectivePages,
    required this.biometricAvailable,
    required this.auth,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isTamil = ref.watch(languageProvider);
    return ListView.separated(
      shrinkWrap: true,
      physics:
          const NeverScrollableScrollPhysics(), // Let the parent handle scrolling
      itemCount: settingData.length,
      separatorBuilder:
          (context, index) => const SizedBox(height: 12), // Gap between cards
      itemBuilder: (context, index) {
        final data = settingData[index];

        return TweenAnimationBuilder<double>(
          duration: Duration(
            milliseconds: 400 + (index * 100),
          ), // Staggered entry effect
          tween: Tween(begin: 0.0, end: 1.0),
          builder: (context, value, child) {
            return Transform.translate(
              offset: Offset(0, 20 * (1 - value)),
              child: Opacity(opacity: value, child: child),
            );
          },
          child: Container(
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Material(
              color: Colors.transparent,
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap:
                    data.isMedicalReport == false
                        ? () => navigateToRespectivePages(
                          data.navigateToPages ??
                              NavigateToPages.medicalHistory,
                        )
                        : () async {
                          if (!biometricAvailable) return;
                          try {
                            bool authenticated = await auth.authenticate(
                              localizedReason:
                                  isTamil
                                      ? "அணுகல் விவரங்களை அங்கீகரிக்கவும்"
                                      : 'Please Authenticate to Access Details',
                              options: const AuthenticationOptions(
                                biometricOnly: true,
                                stickyAuth: true,
                              ),
                            );
                            if (authenticated) {
                              context.push(MedicalHistoryPage.path);
                            }
                          } catch (e) {
                            debugPrint('Biometric Error: $e');
                          }
                        },
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Row(
                    children: [
                      // Modern Rounded Icon Container
                      Container(
                        padding: const EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: ColorsTheme.layoutTheme.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Icon(
                          data.leadingIcon,
                          color: ColorsTheme.layoutTheme,
                          size: 24,
                        ),
                      ),
                      const SizedBox(width: 16),
                      // Text Content
                      Expanded(
                        child: Text(
                          '${data.title}',
                          style: TextStyles.profiledetailsValue.copyWith(
                            fontWeight: FontWeight.w600,
                            fontSize: 16,
                          ),
                        ),
                      ),
                      // Minimalist Arrow
                      Icon(
                        Icons.chevron_right_rounded,
                        color: Colors.grey.shade400,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
