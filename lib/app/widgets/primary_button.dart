import 'package:flutter/material.dart';

import 'gradient_button.dart';

/// Primary CTA button delegating to the brand gradient button style.
class PrimaryButton extends StatelessWidget {
  const PrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.isLoading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool isLoading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    return GradientButton(
      label: label,
      onPressed: onPressed,
      icon: icon,
      isLoading: isLoading,
      expand: expand,
    );
  }
}
