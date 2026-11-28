import 'package:flutter/material.dart';
import '../constants/app_colors.dart';
import '../constants/app_typography.dart';

enum AppButtonVariant { primary, secondary, outline, text, danger }

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final bool isLoading;
  final IconData? icon;
  final double? width;
  final double height;

  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.isLoading = false,
    this.icon,
    this.width,
    this.height = 52,
  });

  @override
  Widget build(BuildContext context) {
    Color getBgColor() {
      if (onPressed == null || isLoading) return Colors.grey.shade300;
      switch (variant) {
        case AppButtonVariant.primary:
          return AppColors.primary;
        case AppButtonVariant.secondary:
          return AppColors.secondary;
        case AppButtonVariant.outline:
        case AppButtonVariant.text:
          return Colors.transparent;
        case AppButtonVariant.danger:
          return AppColors.error;
      }
    }

    Color getTextColor() {
      if (onPressed == null || isLoading) return Colors.grey.shade600;
      switch (variant) {
        case AppButtonVariant.primary:
        case AppButtonVariant.secondary:
        case AppButtonVariant.danger:
          return AppColors.textLight;
        case AppButtonVariant.outline:
          return AppColors.primary;
        case AppButtonVariant.text:
          return AppColors.secondary;
      }
    }

    BorderSide getBorder() {
      if (variant == AppButtonVariant.outline) {
        return BorderSide(
          color: (onPressed == null || isLoading) ? Colors.grey.shade300 : AppColors.borderFocused,
          width: 1.5,
        );
      }
      return BorderSide.none;
    }

    return SizedBox(
      width: width,
      height: height,
      child: Material(
        color: getBgColor(),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: getBorder(),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: (isLoading || onPressed == null) ? null : onPressed,
          child: Center(
            child: isLoading
                ? SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(getTextColor()),
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (icon != null) ...[
                        Icon(icon, size: 20, color: getTextColor()),
                        const SizedBox(width: 8),
                      ],
                      Text(
                        label,
                        style: AppTypography.labelLarge.copyWith(
                          color: getTextColor(),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}
