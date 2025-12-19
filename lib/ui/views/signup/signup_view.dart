import 'package:billboards/ui/views/login/login_screen.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Authentication
import 'package:billboards/ui/common/form_input.dart'; // For FormInputField widget
import 'package:billboards/ui/common/navigation_utils.dart'; // For NavigationUtils
import 'package:billboards/ui/common/validations.dart'; // For validation functions
import 'package:billboards/ui/views/verification/verify_email.dart'; // For EmailVerificationScreen
import 'package:billboards/ui/common/helper/auth_helpers.dart';
import 'package:billboards/ui/common/helper/loading_provider.dart';

class SignupCard extends ConsumerStatefulWidget {
  final GlobalKey<FormState> formKey;
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final FocusNode nameFocus;
  final FocusNode phoneFocus;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final FocusNode confirmPasswordFocus;
  final void Function(bool) setLoading;

  const SignupCard({
    Key? key,
    required this.formKey,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.nameFocus,
    required this.phoneFocus,
    required this.emailFocus,
    required this.passwordFocus,
    required this.confirmPasswordFocus,
    required this.setLoading,
  }) : super(key: key);

  @override
  _SignupCardState createState() => _SignupCardState();
}

class _SignupCardState extends ConsumerState<SignupCard> {
  // SignUp Function
  Future<void> _signup(WidgetRef ref) async {
    widget.setLoading(true);

    if (!widget.formKey.currentState!.validate()) {
      widget.setLoading(false);
      return;
    }

    String email = widget.emailController.text;
    String password = widget.passwordController.text;
    String confirmPassword = widget.confirmPasswordController.text;
    String name = widget.nameController.text;
    String phone = widget.phoneController.text;

    if (password != confirmPassword) {
      widget.setLoading(false);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Passwords do not match')));
      return;
    }

    try {
      // Signup with Firebase AuthHelper
      UserCredential? userCredential = await AuthHelper.signupWithFirebase({
        'name': name,
        'phone': phone,
        'email': email,
        'password': password,
      });

      if (userCredential != null) {
        await userCredential.user!.sendEmailVerification();

        if (mounted) {
          // Aise badal dein:
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => EmailVerificationScreen(
                user: userCredential.user!,
              ),
            ),
          );
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Error during sign up. Please try again later.'),
            ),
          );
        }
      }
    } catch (e) {
      String errorMessage = e.toString();
      if (e is FirebaseAuthException && e.code == 'email-already-in-use') {
        errorMessage =
            'This email is already registered. Please log in or use a different email.';
      }
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(errorMessage)));
      }
    } finally {
      widget.setLoading(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final passwordVisible = ref.watch(
      passwordVisibilityProvider,
    ); // Watch password visibility state
    final confirmPasswordVisible = ref.watch(
      confirmPasswordVisibilityProvider,
    ); // Watch confirm password visibility state

    final size = MediaQuery.of(context).size;

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 30),
      decoration: BoxDecoration(
        color: AppColors.backgoundclr,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 10,
            spreadRadius: 2,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Form(
        key: widget.formKey,
        child: Column(
          children: [
            // Name Field
            FormInputField(
              filled: true,
              controller: widget.nameController,
              focusNode: widget.nameFocus,
              icon: Icons.person,
              label: 'Full Name',
              validator: validateName,
            ),
            SizedBox(height: size.height * 0.02),

            // Phone Field
            FormInputField(
              filled: true,
              controller: widget.phoneController,
              focusNode: widget.phoneFocus,
              icon: Icons.phone,
              label: 'Phone',
              keyboardType: TextInputType.phone,
              validator: validatePhoneNumber,
            ),
            SizedBox(height: size.height * 0.02),

            // Email Field
            FormInputField(
              filled: true,
              controller: widget.emailController,
              focusNode: widget.emailFocus,
              icon: Icons.email,
              label: 'Email',
              keyboardType: TextInputType.emailAddress,
              validator: validateEmail,
            ),
            SizedBox(height: size.height * 0.02),

            // Password Field
            FormInputField(
              filled: true,
              controller: widget.passwordController,
              focusNode: widget.passwordFocus,
              icon: Icons.lock,
              label: 'Password',
              isPassword: !passwordVisible,
              suffixIcon: IconButton(
                icon: Icon(
                  passwordVisible ? Icons.visibility : Icons.visibility_off,
                ),
                onPressed: () {
                  ref.read(passwordVisibilityProvider.notifier).state =
                      !passwordVisible;
                },
              ),
              validator: validatePassword,
            ),
            SizedBox(height: size.height * 0.02),

            // Confirm Password Field
            FormInputField(
              filled: true,
              controller: widget.confirmPasswordController,
              focusNode: widget.confirmPasswordFocus,
              icon: Icons.lock,
              label: 'Confirm Password',
              isPassword: !confirmPasswordVisible,
              suffixIcon: IconButton(
                icon: Icon(
                  confirmPasswordVisible
                      ? Icons.visibility
                      : Icons.visibility_off,
                ),
                onPressed: () {
                  ref.read(confirmPasswordVisibilityProvider.notifier).state =
                      !confirmPasswordVisible;
                },
              ),
              validator: validatePassword,
            ),
            SizedBox(height: size.height * 0.03),

            // Sign Up Button
              Buttons(
              screenWidth: size.width * 0.7,
              text: ref.watch(loadingProvider) ? 'Signing Up...' : 'SIGN UP',
              onPressed: ref.watch(loadingProvider) ? null : () => _signup(ref),
              isPrimary: true,
                icon: const Icon(Icons.arrow_forward, color: Colors.white),

              ),


          ],
        ),
      ),
    );
  }
}
