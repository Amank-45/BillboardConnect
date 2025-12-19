import 'package:billboards/ui/views/home/home_screen.dart';
import 'package:billboards/ui/views/verification/verify_email.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:billboards/ui/common/form_input.dart';
import 'package:billboards/ui/views/forgotpassword/forgotpassword_screen.dart';
import 'package:billboards/ui/common/helper/auth_helpers.dart'; // Import AuthHelper
import 'package:billboards/ui/common/helper/loading_provider.dart'; // Import loading provider
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod for state management
import 'package:firebase_auth/firebase_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Now using ConsumerStatefulWidget to interact with Riverpod
class LoginCard extends ConsumerStatefulWidget {
  final TextEditingController emailController;
  final TextEditingController passwordController;
  final FocusNode emailFocus;
  final FocusNode passwordFocus;
  final GlobalKey<FormState> formKey;

  const LoginCard({
    Key? key,
    required this.emailController,
    required this.passwordController,
    required this.emailFocus,
    required this.passwordFocus,
    required this.formKey,
  }) : super(key: key);

  @override
  _LoginCardState createState() => _LoginCardState();
}

class _LoginCardState extends ConsumerState<LoginCard> {
  bool _passwordVisible = false;

  // SignIn Function
  Future<void> _login(WidgetRef ref) async {
    ref.read(loadingProvider.notifier).state = true; // Set loading to true

    if (!widget.formKey.currentState!.validate()) {
      ref.read(loadingProvider.notifier).state = false;
      return;
    }

    String email = widget.emailController.text;
    String password = widget.passwordController.text;

    try {
      // Firebase Login Function
      UserCredential? userCredential = await AuthHelper.signInWithEmail({
        'email': email,
        'password': password,
      });

      if (userCredential != null) {
        await userCredential.user!.reload();

        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('isLoggedIn', true);
        print("✅ Billboard app login successful. 'isLoggedIn' flag set to true.");

        if (userCredential.user!.emailVerified) {
          // Agar verified hai to Home Screen par jayein
          if (mounted) {
            Navigator.pushAndRemoveUntil(
              context,
              MaterialPageRoute(
                builder: (context) => HomeScreen(),
              ),
                  (Route<dynamic> route) => false,
            );
          }
        }  else {
          // Agar verified NAHI hai, to Verification Screen par jayein
          if (mounted) {
            // Snackbar ki jagah, navigation karein
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmailVerificationScreen(user: userCredential.user!),
              ),
            );
            // Ek message bhi dikha dein
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text('Please verify your email to continue.')),
            );
          }
        }
      } else {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Invalid credentials, please try again.')),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Login failed: ${e.toString()}')),
        );
      }
    } finally {
      ref.read(loadingProvider.notifier).state = false; // Set loading to false
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Container(
      height: size.height * 0.45,
      padding: EdgeInsets.symmetric(horizontal: 15, vertical: 30),
      decoration: BoxDecoration(
        color: AppColors.backgoundclr,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(25),
            blurRadius: 15,
            spreadRadius: 2,
            offset: Offset(1, 4),
          ),
        ],
      ),

      child: Column(
        children: [
          Form(
            key: widget.formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // Email Field
                FormInputField(
                  controller: widget.emailController,
                  focusNode: widget.emailFocus,
                  icon: Icons.email,
                  label: 'Email',
                  keyboardType: TextInputType.emailAddress,
                  filled: true,
                ),
                SizedBox(height: size.height * 0.01),

                // Password Field
                FormInputField(
                  filled: true,
                  controller: widget.passwordController,
                  focusNode: widget.passwordFocus,
                  icon: Icons.lock,
                  label: 'Password',
                  isPassword: !_passwordVisible,
                  suffixIcon: IconButton(
                    icon: Icon(
                      _passwordVisible ? Icons.visibility : Icons.visibility_off,
                    ),
                    onPressed: () {
                      setState(() {
                        _passwordVisible = !_passwordVisible;
                      });
                    },
                  ),
                ),
                SizedBox(height: size.height * 0.02),

                // Forgot Password Button
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => ForgotpasswordScreen(),
                        ),
                      );
                    },
                    child: const Text(
                      'Forgot password?',
                      style: TextStyle(
                        color: AppColors.primary,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                SizedBox(height: size.height * 0.06),

                // Login Button
                Buttons(
                  screenWidth: size.width * 0.7,
                  text: ref.watch(loadingProvider) ? 'Logging In...' : 'Log In',
                  onPressed: ref.watch(loadingProvider) ? null : () => _login(ref),
                  isPrimary: true,
                  icon: const Icon(Icons.arrow_forward, color: Colors.white),

                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
