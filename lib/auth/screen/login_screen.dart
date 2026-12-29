import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:geolocator/geolocator.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/admin/view/admin_dashboard.dart';
import 'package:nurse_care/admin/view/admin_home_page.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/appointment/screen/nurse_form.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/auth/screen/forgetpassword_screen.dart';
import 'package:nurse_care/auth/screen/registeration_page.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/helper/location_finder.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/view/role_selection_view.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/modules/constant/user_role.dart';
import 'package:nurse_care/nurse/view/home_view.dart';
import 'package:nurse_care/profile/provider/user_details_provider.dart';
import 'package:nurse_care/user/views/patient_home_screen.dart';
import 'package:nurse_care/utils/core_utils.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});
  static const String path = '/login_page';
  @override
  ConsumerState<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  bool obsecure = true;
  bool stateLoading = false;
  String? token;
  FocusNode email = FocusNode();
  FocusNode password = FocusNode();
  final _formKey = GlobalKey<FormState>();
  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'isNot be empty';
    } else if (value.length < 8) {
      return 'password length should be greater than 8';
    } else if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'atleat one Caps letter';
    } else if (!RegExp(r'[!@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Include at least one special character';
    }
    return null;
  }

  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    getfcmToken();
  }

  Future<void> getfcmToken() async {
    final tkn = await FirebaseMessaging.instance.getToken();
    debugPrint('the user token is $tkn');
    token = tkn;
  }

  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  @override
  Widget build(BuildContext context) {
    final authSignin = ref.watch(authProvider);
    final state = ref.watch(userdetailsProvider);
    final isLoading = authSignin.isLoading ?? false;
    final loading = state.isLoading ?? false;
    return Scaffold(
      resizeToAvoidBottomInset: true,
      body: SingleChildScrollView(
        child: SizedBox(
          height: context.height,
          child: Stack(
            children: [
              Container(
                width: context.width,
                color: ColorsTheme.themeColour,
                child: SafeArea(
                  child: Column(
                    children: [
                      Container(
                        width: context.width / 6,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        margin: EdgeInsets.all(20),
                        child: Padding(
                          padding: const EdgeInsets.all(10.0),
                          child: Image.asset(
                            Media.themeIcon,
                            color: ColorsTheme.themeColour,
                          ),
                        ),
                      ),
                      RichText(
                        textAlign: TextAlign.center,
                        text: TextSpan(
                          children: [
                            TextSpan(
                              text: 'CareConnect\n',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w300,
                                fontSize: 18,
                              ),
                            ),
                            TextSpan(
                              text: 'Nurses',
                              style: TextStyle(
                                color: Colors.white,
                                fontFamily: 'Inter',
                                fontWeight: FontWeight.w100,
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 26),
                      Text(
                        'Welcome Back!',
                        style: TextStyle(
                          color: Colors.white,
                          fontFamily: 'Inter',
                          fontWeight: FontWeight.w700,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Align(
                alignment: Alignment.bottomCenter,
                child: Container(
                  height: context.height * 0.70,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(16.0),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        spacing: 18,
                        children: [
                          Entryfield(
                            initialFocusNode: email,
                            nextFocusNode: password,
                            controller: _emailController,
                            hintText: 'Email',
                            prefixIcon: Icon(
                              Icons.mail_outline_rounded,
                              color: ColorsTheme.layoutTheme,
                            ),
                          ),
                          SizedBox(
                            height: 54,
                            child: Entryfield(
                              initialFocusNode: password,
                              controller: _passwordController,
                              hintText: 'Password',
                              validator: (p0) => passwordValidator(p0),
                              obsecureText: obsecure,
                              prefixIcon: Icon(
                                Icons.lock,
                                color: ColorsTheme.layoutTheme,
                              ),
                              iconButton: IconButton(
                                onPressed: () {
                                  setState(() {
                                    obsecure = false;
                                  });
                                },
                                icon:
                                    obsecure
                                        ? Icon(
                                          Icons.visibility_off,
                                          color: ColorsTheme.layoutTheme,
                                        )
                                        : GestureDetector(
                                          onTap: () {
                                            obsecure = true;
                                            setState(() {});
                                          },
                                          child: Icon(
                                            Icons.visibility,
                                            color: ColorsTheme.layoutTheme,
                                          ),
                                        ),
                              ),
                            ),
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              InkWell(
                                onTap:
                                    () => context.go(ForgetpasswordScreen.path),
                                child: Text(
                                  'Forget Password?',
                                  style: TextStyle(
                                    color: ColorsTheme.themeColour,
                                    decoration: TextDecoration.underline,
                                    decorationColor: ColorsTheme.themeColour,
                                    decorationThickness: 2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                final result = await ref
                                    .read(authProvider.notifier)
                                    .userSignIn(
                                      _emailController.text.trim(),
                                      _passwordController.text.trim(),
                                    );
                                final isProfileDone =
                                    await ref
                                        .read(authProvider.notifier)
                                        .isUserCompleteInfo();
                                if (result == true) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Login Successfully'),
                                      backgroundColor: Colors.green,
                                    ),
                                  );
                                  await Appcontext.instance.setUserSignInTrue(
                                    result ?? false,
                                  );
                                  final user =
                                      await ref
                                          .read(userdetailsProvider.notifier)
                                          .getUserProfileInfo();
                                  // final user =
                                  //     ref.watch(userdetailsProvider).updateUser;

                                  final userRole = user.role ?? "";

                                  await Appcontext.instance.setUserRole(
                                    userRole,
                                  );
                                  await Appcontext.instance.setProfileComplete(
                                    isProfileDone,
                                  );
                                  if (!mounted) return;
                                  debugPrint(
                                    "the user role in login page $userRole",
                                  );
                                  switch (userRole) {
                                    case UserRole.nurse:
                                      Appcontext.instance.getFCMToken(
                                        token ?? "",
                                      );
                                      if (Appcontext.instance.isProfileDone !=
                                          true) {
                                        return context.go(
                                          NurseSetupScreen.path,
                                        );
                                      }
                                      context.go(DashboardScreen.path);
                                      break;
                                    case UserRole.patient:
                                      Appcontext.instance.getFCMToken(
                                        token ?? "",
                                      );
                                      context.go(PatientHomeScreen.path);
                                      break;
                                    case UserRole.admin:
                                      Appcontext.instance.getFCMToken(
                                        token ?? "",
                                      );
                                      context.go(AdminDashboardScreen.path);
                                      break;
                                    default:
                                      context.go(RoleSelectionView.path);
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text(
                                        ref.read(authProvider).errorMessage ??
                                            'Unknown error',
                                      ),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }
                              }
                            },

                            child:
                                (isLoading || loading)
                                    ? CoreUtils.buttonLoader(context)
                                    : Text(
                                      'Login',
                                      style: TextStyles.elevatedButtonTextStyle,
                                    ),
                          ),
                          SizedBox(height: 20),
                          GestureDetector(
                            onTap: () {
                              context.go(RegisterationPage.path);
                            },
                            child: Text("Don't have an account? Sign up"),
                          ),

                          SizedBox(height: 90),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
