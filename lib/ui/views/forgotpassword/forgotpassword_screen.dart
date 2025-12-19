import 'package:billboards/ui/views/forgotpassword/forgotpassword_view.dart';
import 'package:billboards/ui/widgets/app_logo.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart'; // Import Riverpod


class ForgotpasswordScreen extends ConsumerStatefulWidget {
  @override
  ConsumerState<ForgotpasswordScreen> createState() =>
      _ForgotpasswordScreenState();
}

class _ForgotpasswordScreenState extends ConsumerState<ForgotpasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  // Declare controllers & focus nodes
  late TextEditingController _forgotPasswordController;
  late FocusNode _forgotPasswordFocus;

  @override
  void initState() {
    super.initState();
    //  Initialize controllers and focus nodes
    _forgotPasswordController = TextEditingController();
    _forgotPasswordFocus = FocusNode();
  }

  @override
  void dispose() {
    //  Dispose controllers & focus nodes to prevent memory leaks
    super.dispose();
    _forgotPasswordController.dispose();
    _forgotPasswordFocus.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    double Width = size.width;
    double Height = size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: Height * 0.07),
            AppLogo(screenHeight: size.height * 1, screenWidth: size.width),
            SizedBox(height: Height * 0.05),
            Container(
              padding: EdgeInsets.symmetric(horizontal: 20, vertical: 40),

              decoration: BoxDecoration(
                color: AppColors.backgoundclr,
                borderRadius: BorderRadius.circular(15),
                boxShadow: [
                  BoxShadow(
                    color: Colors.grey.withOpacity(0.5),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: ForgotpasswordView(
                forgotPasswordController: _forgotPasswordController,
                forgotPasswordFocus: _forgotPasswordFocus,
                formKey: _formKey,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
