import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/utils/core_utils.dart';

class ForgetpasswordScreen extends ConsumerStatefulWidget {
  final bool? isEmailVerify;
  ForgetpasswordScreen({super.key, this.isEmailVerify});
  static const String path = '/forget_password';
  @override
  ConsumerState<ForgetpasswordScreen> createState() =>
      _ForgetpasswordScreenState();
}

class _ForgetpasswordScreenState extends ConsumerState<ForgetpasswordScreen> {
  int _attempts = 0;
  Timer? _verificationTimer;
  bool changePassword = false;
  @override
  void initState() {
    super.initState();

    _verificationTimer = Timer.periodic(const Duration(seconds: 3), (_) async {
      _attempts++;

      final isVerified =
          await ref.read(authProvider.notifier).isUserEmailVerified();
      if (isVerified || _attempts > 40) {
        _verificationTimer?.cancel();
      }
    });
  }

  @override
  void dispose() {
    _verificationTimer?.cancel();
    super.dispose();
  }

  final emailController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);
    final isLoading = state.isLoading ?? false;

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
                      widget.isEmailVerify ?? false
                          ? Text(
                            'Email Verification',
                            style: TextStyle(
                              color: Colors.white,
                              fontFamily: 'Inter',
                              fontWeight: FontWeight.w700,
                              fontSize: 22,
                            ),
                          )
                          : Text(
                            'Reset Password',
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
                    child:
                        widget.isEmailVerify ?? false
                            ? Padding(
                              padding: const EdgeInsets.all(12.0),
                              child: Column(
                                spacing: 50,
                                children: [
                                  SizedBox(height: 20),
                                  Text(
                                    'Please verify your email. Check your inbox/spam for a link',
                                    style: TextStyle(
                                      fontSize: 20,
                                      fontFamily: 'Lato',
                                    ),
                                  ),
                                  state.isEmailVerified ?? false
                                      ? ElevatedButton(
                                        style: ElevatedButton.styleFrom(
                                          shape: RoundedRectangleBorder(
                                            borderRadius: BorderRadius.circular(
                                              10,
                                            ),
                                          ),
                                          minimumSize: Size(30, 40),
                                          padding: EdgeInsets.all(10),
                                        ),
                                        onPressed: () async {
                                          final isVerified =
                                              await ref
                                                  .read(authProvider.notifier)
                                                  .isUserEmailVerified();
                                          if (isVerified) {
                                            CoreUtils.showtoast(
                                              context,
                                              'user verified successfully',
                                              Colors.green,
                                            );
                                            context.go(LoginScreen.path);
                                            return;
                                          } else {
                                            CoreUtils.showtoast(
                                              context,
                                              'Your email is not verified yet. Please check your inbox/spam.',
                                              Colors.red,
                                            );
                                          }
                                        },
                                        child:
                                            isLoading
                                                ? SizedBox(
                                                  width: context.width,
                                                  height: 30,
                                                  child: CoreUtils.buttonLoader(
                                                    context,
                                                  ),
                                                )
                                                : Text(
                                                  'I Verified',
                                                  style:
                                                      TextStyles
                                                          .elevatedButtonTextStyle,
                                                ),
                                      )
                                      : SizedBox(),
                                  ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      padding: EdgeInsets.all(10),
                                      minimumSize: Size(30, 40),
                                    ),
                                    onPressed: () async {
                                      final sendEmailLink =
                                          await ref
                                              .read(authProvider.notifier)
                                              .sendVerificationemail();
                                      if (sendEmailLink) {
                                        CoreUtils.showtoast(
                                          context,
                                          'User Vrification Email Link Send Successfully',
                                          Colors.green,
                                        );
                                        return;
                                      } else {
                                        CoreUtils.showtoast(
                                          context,
                                          'Something Went Wrong Please Try Again',
                                          Colors.red,
                                        );
                                      }
                                    },
                                    child: Text(
                                      'Resend Verification Email',
                                      style: TextStyles.elevatedButtonTextStyle,
                                    ),
                                  ),
                                ],
                              ),
                            )
                            : Form(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                spacing: 18,
                                children: [
                                  Entryfield(
                                    controller: emailController,
                                    hintText: 'example@gmail.com',
                                    prefixIcon: Icon(
                                      Icons.mail_outline_rounded,
                                      color: ColorsTheme.layoutTheme,
                                    ),
                                  ),
                                  SizedBox(height: 8),
                                  ElevatedButton(
                                    onPressed: () async {
                                      if (emailController.text.isEmpty) {
                                        return CoreUtils.showtoast(
                                          context,
                                          'Please enter email address',
                                          Colors.red,
                                        );
                                      }
                                      final result = await ref
                                          .read(authProvider.notifier)
                                          .userResetPassword(
                                            emailController.text.trim(),
                                          );
                                      setState(() {
                                        changePassword = true;
                                      });
                                      if (result) {
                                        CoreUtils.showtoast(
                                          context,
                                          'successfull',
                                          Colors.green,
                                        );
                                      }
                                    },

                                    child:
                                        isLoading
                                            ? SizedBox(
                                              width: context.width,
                                              height: 30,
                                              child: CoreUtils.buttonLoader(
                                                context,
                                              ),
                                            )
                                            : Text(
                                              'Reset Password',
                                              style:
                                                  TextStyles
                                                      .elevatedButtonTextStyle,
                                            ),
                                  ),
                                  SizedBox(height: 12),
                                  changePassword
                                      ? Text(
                                        "Please check spam section of your email account for password change ",
                                        style:
                                            TextStyles.entryFieldHintTextStyle,
                                      )
                                      : SizedBox(),

                                  SizedBox(height: 12),
                                  InkWell(
                                    onTap: () => context.go(LoginScreen.path),
                                    child: Text(
                                      "Back to SignIn",
                                      style: TextStyles.onboardingContents,
                                    ),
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
