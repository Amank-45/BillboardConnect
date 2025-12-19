import 'package:billboards/ui/common/navigation_utils.dart';
import 'package:billboards/ui/views/signup/signup_screen.dart';
import 'package:billboards/ui/widgets/app_logo.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod
import 'login_view.dart';

class LoginScreen extends ConsumerStatefulWidget {
  // Change this to ConsumerStatefulWidget
  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends ConsumerState<LoginScreen> {
  // Correct the type here to _LoginScreenState
  final _formKey = GlobalKey<FormState>();
  // Declare controllers & focus nodes
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late FocusNode _emailFocus;
  late FocusNode _passwordFocus;
  int _selectedTab = 0; // 0 for Login, 1 for SignUp


  @override
  void initState() {
    super.initState();
    //  Initialize controllers and focus nodes
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
  }

  @override
  void dispose() {
    //  Dispose controllers & focus nodes to prevent memory leaks
    _emailController.dispose();
    _passwordController.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double Width = size.width;
    double Height = size.height;

    return Scaffold(
      backgroundColor: AppColors.surface,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: Height * 0.07),
            AppLogo(screenHeight: size.height * 1, screenWidth: size.width),
            SizedBox(height: Height * 0.05),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Buttons(
                  screenWidth: size.width * 0.4,
                  text: 'Log In',
                  isPrimary: _selectedTab == 0,

                  onPressed: () {
                    setState(() {
                      _selectedTab = 0;
                    });
                    NavigationUtils.navigateAndReplace(context, LoginScreen());
                  },
                ),
                SizedBox(width: size.width *0.05,),
                // 🧾 Sign Up Button
                Buttons(
                  screenWidth: size.width * 0.4 ,
                  text: 'Sign Up',
                  isPrimary: _selectedTab == 1,

                  onPressed: () {
                    setState(() {
                      _selectedTab = 1;
                    });
                    NavigationUtils.navigateAndReplace(context, SignupScreen());
                  },
                ),
              ],
            ),
            SizedBox(height: Height * 0.03),
            LoginCard(
              emailController: _emailController,
              passwordController: _passwordController,
              emailFocus: _emailFocus,
              passwordFocus: _passwordFocus,
              formKey: _formKey,
            ),

          ],
        ),
      ),
    );
  }
}
