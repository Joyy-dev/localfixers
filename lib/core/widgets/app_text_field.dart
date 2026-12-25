import 'package:flutter/material.dart';

class AppTextField extends StatelessWidget {
  final TextEditingController controller;
  final String? label;
  final String hintText;
  final String? Function(String?)? validator;
  final bool obscureText;
  final Widget? suffixIcon;
  final Widget? labelTrailing;
  final TextInputType? keyboardType;

  const AppTextField({
    super.key,
    required this.controller,
    this.label,
    required this.hintText,
    this.validator,
    this.obscureText = false,
    this.suffixIcon,
    this.labelTrailing,
    this.keyboardType,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (label != null || labelTrailing != null)
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              if (label != null)
                Text(
                  label!,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              if (labelTrailing != null) labelTrailing!,
            ],
          ),
        Card(
          color: Colors.blueGrey[50],
          child: TextFormField(
            controller: controller,
            obscureText: obscureText,
            keyboardType: keyboardType,
            decoration: InputDecoration(
              hintText: hintText,
              border: InputBorder.none,
              suffixIcon: suffixIcon,
              contentPadding: const EdgeInsets.all(15.0),
            ),
            validator: validator,
          ),
        ),
      ],
    );
  }
}
