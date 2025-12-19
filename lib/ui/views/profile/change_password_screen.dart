import 'package:billboards/feature/service/firebase_service.dart';
import 'package:billboards/ui/widgets/buttons.dart';
import 'package:billboards/ui/widgets/colors.dart';
import 'package:billboards/ui/widgets/dashboard/appbar.dart';
import 'package:flutter/material.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _firebaseService = FirebaseService();
  bool _isLoading = false;

  @override
  void dispose() {
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _submitChangePassword() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() { _isLoading = true; });
    final messenger = ScaffoldMessenger.of(context);

    try {
      final isReauthenticated = await _firebaseService.reauthenticateUser(_currentPasswordController.text);

      if (!isReauthenticated) {
        messenger.showSnackBar(const SnackBar(
          content: Text('Error: Your current password is not correct.'),
          backgroundColor: AppColors.error,
        ));
        setState(() { _isLoading = false; });
        return;
      }

      await _firebaseService.changeUserPassword(_newPasswordController.text);

      messenger.showSnackBar(const SnackBar(
        content: Text('Password changed successfully!'),
        backgroundColor: AppColors.success,
      ));
      Navigator.of(context).pop();

    } catch (e) {
      messenger.showSnackBar(SnackBar(
        content: Text('An error occurred: ${e.toString()}'),
        backgroundColor: AppColors.error,
      ));
    } finally {
      if (mounted) {
        setState(() { _isLoading = false; });
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;

    return Scaffold(
      backgroundColor: AppColors.backgoundclr,
      appBar: CustomAppBar(title: 'Change Password'),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 70,),
            Container(
              margin: EdgeInsets.symmetric(horizontal: 16),
              padding: EdgeInsets.all(24.0),
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(20.0),
              ),
              child:  Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const SizedBox(height: 16),
                    _buildPasswordField(
                      label: 'Current Password',
                      controller: _currentPasswordController,
                      validator: (val) => val!.isEmpty ? 'This field is required' : null,
                    ),
                    const SizedBox(height: 24),
                    _buildPasswordField(
                      label: 'New Password',
                      controller: _newPasswordController,
                      validator: (val) => (val?.length ?? 0) < 6 ? 'Password must be at least 6 characters' : null,
                    ),
                    const SizedBox(height: 24),
                    _buildPasswordField(
                      label: 'Confirm New Password',
                      controller: _confirmPasswordController,
                      validator: (val) => val != _newPasswordController.text ? 'Passwords do not match' : null,
                    ),
                    const SizedBox(height: 24),
                    Buttons(
                      screenWidth: size.width * 0.7,
                      text: _isLoading ? 'Saving...' : 'Save Changes',
                      onPressed: _isLoading ? null : _submitChangePassword,
                      isPrimary: true,
                      icon: _isLoading
                          ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                          color: AppColors.surface,
                          strokeWidth: 2.5,
                        ),
                      )
                          : const Icon(Icons.arrow_forward, color: AppColors.surface,),
                    )


                  ],
                ),
              ),

            ),


          ],
        ),
      ),
    );
  }


}

Widget _buildPasswordField({
  required String label,
  required TextEditingController controller,
  bool obscure = true,
  String? Function(String?)? validator,
}) {
  return Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black54)),
      TextFormField(
        controller: controller,
        obscureText: obscure,
        validator: validator,
        style: const TextStyle(fontSize: 18),
        decoration: InputDecoration(
          enabledBorder: UnderlineInputBorder(borderSide: BorderSide(color: Colors.grey.shade300)),
          focusedBorder: const UnderlineInputBorder(borderSide: BorderSide(color: AppColors.primary)),
        ),
      ),
    ],
  );
}
