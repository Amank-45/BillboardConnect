import 'package:billboards/ui/common/navigation_utils.dart';
import 'package:billboards/ui/views/signup/signup_screen.dart';
import 'package:billboards/ui/widgets/app_logo.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import '../ui/views/login/login_screen.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});
  final   int _selectedTab = 0; // 0 for Login, 1 for SignUp

  // Color(0xFFFFF3E5),
  @override
  Widget build(BuildContext context) {
    final size = MediaQuery
        .of(context)
        .size;
    return Scaffold(

      backgroundColor: AppColors.backgoundclr,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16,vertical: 60),
            child: Column(
              children: [
                AppLogo(screenHeight: size.height, screenWidth: size.width * 0.7),
                Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 50),
                    Text(
                      'Welcome to Billboard Connect',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Discover and book billboards easily, anywhere.',
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.grey[600],
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 70),

                    // 🔘 Log In Button
                    Buttons(
                      screenWidth: size.width * 0.7,
                      text: 'Log In',

                      onPressed: () {
                        NavigationUtils.navigateToScreen(context, LoginScreen());
                      },
                      isPrimary: false,
                    ),
                    const SizedBox(height: 20),

                    // 🧾 Sign Up Button
                    Buttons(
                      screenWidth: size.width * 0.7,
                      text: 'Sign Up',
                      onPressed: () {
                        NavigationUtils.navigateToScreen(context, SignupScreen());
                      },
                      icon: const Icon(Icons.arrow_forward, color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

