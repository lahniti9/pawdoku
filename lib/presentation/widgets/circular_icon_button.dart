import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/haptics.dart';
import 'pressable.dart';

/// Soft circular nav button — 44pt target, no border/shadow noise.
class CircularIconButton extends StatelessWidget {
  const CircularIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.tooltip,
    this.size = AppSpacing.minTap,
  });

  final IconData icon;
  final VoidCallback onPressed;
  final String? tooltip;
  final double size;

  @override
  Widget build(BuildContext context) {
    final button = Pressable(
      onPressed: () {
        AppHaptics.selection();
        onPressed();
      },
      haptic: AppHapticKind.none,
      scale: AppMotion.softPressScale,
      child: Container(
        width: size,
        height: size,
        alignment: Alignment.center,
        decoration: const BoxDecoration(
          shape: BoxShape.circle,
          color: AppColors.surfaceMuted,
        ),
        child: Icon(
          icon,
          color: AppColors.textPrimary,
          size: size * 0.45,
        ),
      ),
    );

    if (tooltip == null) return button;
    return Semantics(
      button: true,
      label: tooltip,
      child: Tooltip(message: tooltip!, child: button),
    );
  }
}
