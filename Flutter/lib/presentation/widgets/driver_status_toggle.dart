import 'package:flutter/material.dart';
import 'package:driver_delivery_app/core/theme/app_colors.dart';
import 'package:driver_delivery_app/core/theme/app_text_styles.dart';

/// Driver status toggle (Online / Offline) — appears on home screen
/// Matches Stitch design: glowing green when online, grey when offline
class DriverStatusToggle extends StatelessWidget {
  final bool isOnline;
  final VoidCallback onToggle;

  const DriverStatusToggle({
    super.key,
    required this.isOnline,
    required this.onToggle,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onToggle,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeInOut,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: BoxDecoration(
          color: isOnline
              ? AppColors.successContainer.withOpacity(0.8)
              : AppColors.surfaceVariant,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: isOnline ? AppColors.online : AppColors.outline,
            width: 1.5,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Animated indicator dot
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: isOnline ? AppColors.online : AppColors.offline,
                boxShadow: isOnline
                    ? [
                        BoxShadow(
                          color: AppColors.online.withOpacity(0.4),
                          blurRadius: 6,
                          spreadRadius: 2,
                        )
                      ]
                    : null,
              ),
            ),
            const SizedBox(width: 10),
            Text(
              isOnline ? "You're Online" : "You're Offline",
              style: AppTextStyles.labelLarge.copyWith(
                color: isOnline ? AppColors.online : AppColors.textSecondary,
              ),
            ),
            const SizedBox(width: 12),
            // Switch
            Transform.scale(
              scale: 0.85,
              child: Switch(
                value: isOnline,
                onChanged: (_) => onToggle(),
                activeColor: Colors.white,
                activeTrackColor: AppColors.online,
                inactiveThumbColor: AppColors.textTertiary,
                inactiveTrackColor: AppColors.surfaceVariant,
                trackOutlineColor: MaterialStateProperty.all(Colors.transparent),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
