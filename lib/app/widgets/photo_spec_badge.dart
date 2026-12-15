import 'package:flutter/material.dart';
import '../core/constants/app_colors.dart';

/// Minimal pill badge for displaying photo size, background, or ML Kit status.
class PhotoSpecBadge extends StatelessWidget {
  const PhotoSpecBadge({
    super.key,
    required this.label,
    this.backgroundColor = AppColors.softPurple,
    this.textColor = AppColors.purple,
    this.dotColor,
    this.icon,
  });

  final String label;
  final Color backgroundColor;
  final Color textColor;
  final Color? dotColor;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: textColor.withValues(alpha: 0.14),
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotColor != null) ...[
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: dotColor,
                shape: BoxShape.circle,
                border: dotColor == AppColors.white
                    ? Border.all(color: AppColors.border)
                    : null,
              ),
            ),
            const SizedBox(width: 6),
          ] else if (icon != null) ...[
            Icon(icon, size: 13, color: textColor),
            const SizedBox(width: 5),
          ],
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.5,
                fontWeight: FontWeight.w600,
                color: textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
