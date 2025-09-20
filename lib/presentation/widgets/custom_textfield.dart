import 'package:flutter/material.dart';

class CustomTextField extends StatelessWidget {
  final TextEditingController controller;
  final String hintText;
  final IconData prefixIcon;
  final bool isPassword;
  final bool isVisible;
  final VoidCallback? onVisibilityToggle;

  const CustomTextField({
    super.key,
    required this.controller,
    required this.hintText,
    required this.prefixIcon,
    this.isPassword = false,
    this.isVisible = false,
    this.onVisibilityToggle,
  });

  @override
  Widget build(BuildContext context) {
    // Using the theme makes the widget adapt to global style changes.
    final theme = Theme.of(context);

    return TextField(
      controller: controller,
      obscureText: isPassword && !isVisible,
      decoration: InputDecoration(
        hintText: hintText,
        prefixIcon: Icon(prefixIcon, color: theme.hintColor),
        suffixIcon: isPassword
            ? IconButton(
                icon: Icon(
                  isVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: theme.hintColor,
                ),
                onPressed: onVisibilityToggle,
              )
            : null,
        filled: true,
        
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12.0),
          // Connecting the border to the primary theme color.
          borderSide: BorderSide(color: theme.colorScheme.primary),
        ),
        
      ),
    );
  }
}