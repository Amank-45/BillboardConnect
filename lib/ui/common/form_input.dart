import 'package:billboards/ui/widgets/colors.dart';
import 'package:flutter/material.dart';

class FormInputField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode focusNode;
  final IconData icon;
  final String label;
  final bool isPassword;
  final TextInputType keyboardType;
  final Widget? suffixIcon;
  final FormFieldValidator<String>? validator;


  const FormInputField({
    Key? key,
    required this.controller,
    required this.focusNode,
    required this.icon,
    required this.label,
    this.isPassword = false,
    this.keyboardType = TextInputType.text,
    this.suffixIcon,
    this.validator, required bool filled,
  }) : super(key: key);

  @override
  _FormInputFieldState createState() => _FormInputFieldState();
}

class _FormInputFieldState extends State<FormInputField> {
  bool _passwordVisible = false;

  @override
  void initState() {
    super.initState();
    _passwordVisible = false;
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      focusNode: widget.focusNode,
      obscureText: widget.isPassword ? !_passwordVisible : false,
      keyboardType: widget.keyboardType,
      textInputAction: TextInputAction.next,
      validator: widget.validator,
      decoration: InputDecoration(
        filled: true,
        fillColor: AppColors.surface,
        contentPadding: const EdgeInsets.symmetric(vertical: 16, horizontal: 20),
        prefixIcon: Icon(widget.icon, color: Colors.grey),
        suffixIcon: widget.isPassword
            ? IconButton(
          icon: Icon(
            _passwordVisible ? Icons.visibility : Icons.visibility_off,
            color: Colors.grey,
          ),
          onPressed: () => setState(() => _passwordVisible = !_passwordVisible),
        )
            : widget.suffixIcon,
        labelText: widget.label.toUpperCase(),
        labelStyle: const TextStyle(fontSize: 14, color: Colors.blueGrey),
        enabledBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.border, width: 1.5),
        ),
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary, width: 1.5),
        ),
      ),
    );
  }
}
