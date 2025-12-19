import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'package:billboards/ui/common/validations.dart';

import '../../common/form_input.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Firebase Authentication

// Riverpod provider for managing loading state
final loadingProvider = StateProvider<bool>((ref) => false);

class ForgotpasswordView extends ConsumerStatefulWidget {
  final TextEditingController forgotPasswordController;
  final FocusNode forgotPasswordFocus;
  final GlobalKey<FormState> formKey;

  ForgotpasswordView({
    Key? key,
    required this.forgotPasswordController,
    required this.forgotPasswordFocus,
    required this.formKey,
  }) : super(key: key);

  @override
  ConsumerState<ForgotpasswordView> createState() => _ForgotpasswordViewState();
}

class _ForgotpasswordViewState extends ConsumerState<ForgotpasswordView> {
  Future<void> sendResetLink() async {
    final email = widget.forgotPasswordController.text.trim();

    // Email validation
    final emailError = validateEmail(email);
    if (emailError != null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(emailError)));
      return;
    }

    try {
      // Send direct password reset email (no dynamic link)
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password reset link sent to your email!'),
        ),
      );
    } catch (e) {
      String errorMessage = 'Error sending reset link: ${e.toString()}';

      // Handle specific FirebaseAuth exceptions
      if (e is FirebaseAuthException) {
        if (e.code == 'user-not-found') {
          errorMessage = 'No user found with this email address.';
        } else if (e.code == 'invalid-email') {
          errorMessage = 'The email address is not valid.';
        }
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(errorMessage)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final Width = size.width;
    final Height = size.height;
    final isLoading = ref.watch(
      loadingProvider,
    ); // Watch the loading state from Riverpod

    return Column(
      children: [
        Text(
          'Forgot Password',
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: AppColors.textSecondary,
          ),
        ),
        SizedBox(height: Height * 0.03),
        Form(
          key: widget.formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              FormInputField(
                filled: true,
                controller: widget.forgotPasswordController,
                focusNode: widget.forgotPasswordFocus,
                icon: Icons.email,
                label: 'Email',
                keyboardType: TextInputType.emailAddress,
                suffixIcon: Icon(Icons.check, color: Colors.orange),
              ),
              SizedBox(height: Height * 0.05),
              // Send Reset Link Button with loading indicator
              Buttons(
                screenWidth: Width * 0.7,
                text: isLoading ? 'Sending Reset Link...' : 'SEND RESET LINK',
                onPressed: isLoading
                    ? null
                    : () async {
                        ref.read(loadingProvider.notifier).state =
                            true; // Set loading to true
                        await sendResetLink();
                        ref.read(loadingProvider.notifier).state =
                            false; // Set loading to false after operation
                      },
                isPrimary: true,
                icon: const Icon(Icons.arrow_forward, color: Colors.white),

              ),
              SizedBox(height: Height * 0.01),
              // Back to Login
              GestureDetector(
                onTap: () => Navigator.pop(context),
                child: const Text.rich(
                  TextSpan(
                    text: 'Remember your password? ',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                    children: [
                      TextSpan(
                        text: 'Back to Login',
                        style: TextStyle(
                          color: Colors.redAccent,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
