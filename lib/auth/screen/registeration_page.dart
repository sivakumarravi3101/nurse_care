import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:nurse_care/appcontext.dart';
import 'package:nurse_care/auth/models/user.dart';
import 'package:nurse_care/auth/provider/auth_provider.dart';
import 'package:nurse_care/auth/screen/forgetpassword_screen.dart';
import 'package:nurse_care/auth/screen/login_screen.dart';
import 'package:nurse_care/core/extension/context_extension.dart';
import 'package:nurse_care/core/extension/gender_extension.dart';
import 'package:nurse_care/core/res/media.dart';
import 'package:nurse_care/core/style/colors.dart';
import 'package:nurse_care/core/style/text.dart';
import 'package:nurse_care/modules/appointment_book/widgets/entryfield.dart';
import 'package:nurse_care/modules/appointment_book/widgets/common_use_widget.dart';
import 'package:nurse_care/profile/enums/gender_enum.dart';
import 'package:nurse_care/utils/core_utils.dart';
import 'package:uuid/uuid.dart';

class RegisterationPage extends ConsumerStatefulWidget {
  const RegisterationPage({super.key});
  static const String path = '/register_page';
  @override
  ConsumerState<RegisterationPage> createState() => _RegisterationPageState();
}

class _RegisterationPageState extends ConsumerState<RegisterationPage> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _finalPasswordController =
      TextEditingController();
  Gender? selectedGender;
  final _formKey = GlobalKey<FormState>();
  FocusNode emailFocus = FocusNode();
  FocusNode phoneFocus = FocusNode();
  FocusNode pass1Focus = FocusNode();
  FocusNode pass2Focus = FocusNode();
  FocusNode genderFocus = FocusNode();
  FocusNode dobFocus = FocusNode();
  DateTime? selectedStartDate;
  bool passwordObsecure = true;
  bool confirmPasswordObsecure = true;
  String? nameCheck(String? value) {
    if (value == null || value.isEmpty) {
      return 'Field cannot be empty';
    }
    if (value.startsWith(' ')) {
      return 'Name cannot start with space';
    } else if (value.length < 4) {
      return 'please provide a valid name the length should be\n greater than 4 letters';
    }
    return null;
  }

  String? emailValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please enter an email';
    }
    final emailRegExp = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
    if (!emailRegExp.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    final comCheck = value.split(".").last;

    if (!comCheck.contains('com') && !comCheck.contains('in')) {
      return 'Please check the email field once again';
    }
    return null;
  }

  String? passwordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Field cannot be empty';
    } else if (value.length < 8) {
      return 'password length should be greater than 8';
    } else if (!RegExp(r'[A-Z]').hasMatch(value)) {
      return 'atleat one Caps letter';
    } else if (!RegExp(r'[!₹@#\$%^&*(),.?":{}|<>]').hasMatch(value)) {
      return 'Include at least one special character(eg:@#!)';
    } else if (_passwordController.text.trim() !=
        _finalPasswordController.text.trim()) {
      return 'Passwords not match';
    }

    return null;
  }

  String? confirmPasswordValidator(String? value) {
    if (value == null || value.isEmpty) {
      return 'Field cannot be empty';
    }
    if (value != _passwordController.text.trim()) {
      return 'Passwords  not match';
    }
    return null;
  }

  String? phoneValidation(String? value) {
    if (value == null || value.isEmpty) {
      return 'Please Enter Your Mobile Number ';
    } else if (value.length < 10) {
      return 'Phone number must be exactly 10 digits long';
    } else if (value.contains('.')) {
      return 'Please Check Your Phone Number';
    }
    final String trimmed = value.trim();
    if (trimmed.contains(' ')) {
      return 'Phone number must not contain spaces';
    }
    return null;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    _finalPasswordController.dispose();
    selectedGender = null;
    selectedStartDate = DateTime.now();
    super.dispose();
  }

  final userId = Uuid();
  @override
  Widget build(BuildContext context) {
    final state = ref.watch(authProvider);
    final isLoading = state.isLoading ?? false;
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Align(
          alignment: Alignment.center,
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                spacing: 20,
                children: [
                  Image.asset(
                    Media.themeIcon,
                    color: ColorsTheme.themeColour,
                    width: context.width / 4,
                  ),
                  Text('Create Account', style: TextStyles.commonHeading),
                  Form(
                    key: _formKey,
                    child: Column(
                      spacing: 18,
                      children: [
                        Entryfield(
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r"[a-zA-ZÀ-ÿ\s]"),
                            ),
                          ],
                          nextFocusNode: emailFocus,
                          controller: _nameController,
                          hintText: 'FullName',
                          validator: (p0) => nameCheck(p0),
                          prefixIcon: Icon(
                            Icons.person,
                            color: ColorsTheme.layoutTheme,
                          ),
                        ),
                        Entryfield(
                          initialFocusNode: emailFocus,
                          nextFocusNode: phoneFocus,
                          controller: _emailController,
                          validator: (p0) => emailValidator(p0),
                          hintText: 'Email',
                          keyBoardtype: TextInputType.emailAddress,
                          prefixIcon: Icon(
                            Icons.email,
                            color: ColorsTheme.layoutTheme,
                          ),
                        ),
                        Entryfield(
                          initialFocusNode: phoneFocus,
                          nextFocusNode: pass1Focus,
                          controller: _phoneController,
                          validator: (p0) => phoneValidation(p0),
                          hintText: 'PhoneNumber',
                          inputFormatters: [
                            LengthLimitingTextInputFormatter(10),
                          ],
                          prefixIcon: Icon(
                            Icons.call,
                            color: ColorsTheme.layoutTheme,
                          ),
                          keyBoardtype: TextInputType.phone,
                        ),
                        SizedBox(
                          height: 54,
                          child: Entryfield(
                            initialFocusNode: pass1Focus,
                            nextFocusNode: pass2Focus,
                            controller: _passwordController,
                            obsecureText: passwordObsecure,
                            validator: (p0) => passwordValidator(p0),
                            hintText: 'Password',
                            prefixIcon: Icon(
                              Icons.password_outlined,
                              color: ColorsTheme.layoutTheme,
                            ),
                            iconButton: IconButton(
                              onPressed: () {
                                setState(() {
                                  passwordObsecure = false;
                                });
                              },
                              icon:
                                  passwordObsecure
                                      ? Icon(
                                        Icons.visibility_off,
                                        color: ColorsTheme.layoutTheme,
                                      )
                                      : GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            passwordObsecure = true;
                                          });
                                        },
                                        child: Icon(
                                          Icons.visibility,
                                          color: ColorsTheme.layoutTheme,
                                        ),
                                      ),
                            ),
                          ),
                        ),
                        SizedBox(
                          height: 54,
                          child: Entryfield(
                            initialFocusNode: pass2Focus,
                            nextFocusNode: genderFocus,
                            obsecureText: confirmPasswordObsecure,
                            controller: _finalPasswordController,
                            validator: (p0) => confirmPasswordValidator(p0),
                            hintText: 'ConfirmPassword',
                            prefixIcon: Icon(
                              Icons.lock_outline,
                              color: ColorsTheme.layoutTheme,
                            ),
                            iconButton: IconButton(
                              onPressed: () {
                                setState(() {
                                  confirmPasswordObsecure = false;
                                });
                              },
                              icon:
                                  confirmPasswordObsecure
                                      ? Icon(
                                        Icons.visibility_off,
                                        color: ColorsTheme.layoutTheme,
                                      )
                                      : GestureDetector(
                                        onTap: () {
                                          setState(() {
                                            confirmPasswordObsecure = true;
                                          });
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
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,

                          children: [
                            Column(
                              spacing: 8,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Gender',
                                  style: TextStyles.entryFieldHintTextStyle,
                                ),
                                SizedBox(
                                  width: context.width * 0.48,
                                  child: CategoryList(
                                    categoryFocus: genderFocus,
                                    nextFocus: dobFocus,
                                    hintText: 'select gender',
                                    fieldImage: Media.genderIcon,
                                    data: Gender.values,
                                    validator: (p0) {
                                      if (selectedGender == null) {
                                        return 'please select gender';
                                      }
                                      return null;
                                    },
                                    onChanged: (value) {
                                      setState(() {
                                        selectedGender = value;
                                      });
                                    },
                                  ),
                                ),
                              ],
                            ),
                            Column(
                              spacing: 8,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Date Of Birth',
                                  style: TextStyles.entryFieldHintTextStyle,
                                ),
                                Calender(
                                  startDate: DateTime(1900),
                                  endDate: DateTime(2040),
                                  onDateSelected: (date) {
                                    setState(() {
                                      selectedStartDate = date;
                                    });
                                  },
                                  selectedDate: selectedStartDate,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 2),
                  ElevatedButton(
                    onPressed:
                        isLoading
                            ? null
                            : () async {
                              if (_formKey.currentState!.validate()) {
                                final appUser = AppUser(
                                  name: _nameController.text.trim(),
                                  email: _emailController.text.trim(),
                                  phone: _phoneController.text.trim(),
                                  gender: selectedGender?.value,
                                  dob: selectedStartDate,
                                  createdAt: DateTime.now(),
                                );
                                final result = await ref
                                    .read(authProvider.notifier)
                                    .userRegister(
                                      _emailController.text,
                                      _passwordController.text,
                                      appUser,
                                    );
                                if (result == true) {
                                  CoreUtils.showtoast(
                                    context,
                                    'Registration Successfull',
                                    Colors.green,
                                  );
                                  context.go(
                                    ForgetpasswordScreen.path,
                                    extra: result,
                                  );
                                } else {
                                  CoreUtils.showtoast(
                                    context,
                                    ref.read(authProvider).errorMessage ??
                                        'Unknown error',
                                    Colors.red,
                                  );
                                }
                              }
                            },
                    child:
                        isLoading
                            ? SizedBox(
                              width: context.width,
                              height: 30,
                              child: CoreUtils.buttonLoader(context),
                            )
                            : Text(
                              'Register',
                              style: TextStyles.elevatedButtonTextStyle,
                            ),
                  ),
                  GestureDetector(
                    onTap: () => context.go(LoginScreen.path),
                    child: Text('Already have an account? Login'),
                  ),
                  SizedBox(height: 20),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
