import 'package:billboards/ui/common/navigation_utils.dart';
import 'package:billboards/ui/views/login/login_screen.dart';
import 'package:billboards/ui/widgets/app_logo.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/views/signup/signup_view.dart';
import 'package:flutter/material.dart';
import 'package:modal_progress_hud_nsn/modal_progress_hud_nsn.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:billboards/ui/common/helper/loading_provider.dart';

class SignupScreen extends ConsumerStatefulWidget {
  // Changed to ConsumerStatefulWidget
  @override
  _SignupScreenState createState() => _SignupScreenState();
}

class _SignupScreenState extends ConsumerState<SignupScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _emailController;
  late TextEditingController _passwordController;
  late TextEditingController _confirmPasswordController;
  late FocusNode _nameFocus;
  late FocusNode _phoneFocus;
  late FocusNode _emailFocus;
  late FocusNode _passwordFocus;
  late FocusNode _confirmPasswordFocus;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _emailController = TextEditingController();
    _passwordController = TextEditingController();
    _confirmPasswordController = TextEditingController();
    _nameFocus = FocusNode();
    _phoneFocus = FocusNode();
    _emailFocus = FocusNode();
    _passwordFocus = FocusNode();
    _confirmPasswordFocus = FocusNode();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _nameFocus.dispose();
    _phoneFocus.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    _confirmPasswordFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final isLoading = ref.watch(
      loadingProvider,
    ); // Watch the loading state from Riverpod

    return ModalProgressHUD(
      inAsyncCall:
          isLoading, // Show the loading indicator when isLoading is true
      child: Scaffold(
        backgroundColor: Colors.white,
        body: SingleChildScrollView(
          child: Column(
            children: [
              SizedBox(height: size.height * 0.07),
              AppLogo(screenHeight: size.height * 1, screenWidth: size.width),
              SizedBox(height: size.height * 0.05),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Buttons(
                    screenWidth: size.width * 0.4,
                    text: 'Log In',
                    onPressed: () {
                      NavigationUtils.navigateAndReplace(context, LoginScreen());
                    },
                    isPrimary: false,
                  ),
                  SizedBox(width: size.width *0.05,),
                  // 🧾 Sign Up Button
                  Buttons(
                    screenWidth: size.width * 0.4 ,
                    text: 'Sign Up',
                    onPressed: () {
                      NavigationUtils.navigateAndReplace(context, SignupScreen());
                    },
                  ),
                ],
              ),
              SizedBox(height: size.height * 0.03),

              SignupCard(
                emailController: _emailController,
                phoneController: _phoneController,
                nameController: _nameController,
                passwordController: _passwordController,
                confirmPasswordController: _confirmPasswordController,
                nameFocus: _nameFocus,
                phoneFocus: _phoneFocus,
                emailFocus: _emailFocus,
                passwordFocus: _passwordFocus,
                confirmPasswordFocus: _confirmPasswordFocus,
                formKey: _formKey,
                setLoading: (value) =>
                    ref.read(loadingProvider.notifier).state =
                        value, // Use Riverpod to manage loading state
              ),
            ],
          ),
        ),
      ),
    );
  }
}
