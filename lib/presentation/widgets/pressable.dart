import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/haptics.dart';

/// Soft press scale + optional haptic — use for CTAs, tiles, and icon buttons.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    required this.onPressed,
    this.enabled = true,
    this.haptic = AppHapticKind.selection,
    this.scale = AppMotion.pressScale,
    this.borderRadius,
  });

  final Widget child;
  final VoidCallback? onPressed;
  final bool enabled;
  final AppHapticKind haptic;
  final double scale;
  final BorderRadius? borderRadius;

  @override
  State<Pressable> createState() => _PressableState();
}

enum AppHapticKind { none, selection, light, medium }

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  void _fireHaptic() {
    switch (widget.haptic) {
      case AppHapticKind.none:
        break;
      case AppHapticKind.selection:
        AppHaptics.selection();
      case AppHapticKind.light:
        AppHaptics.light();
      case AppHapticKind.medium:
        AppHaptics.medium();
    }
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.enabled && widget.onPressed != null;
    final reduce = MediaQuery.disableAnimationsOf(context);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: enabled ? (_) => _setPressed(true) : null,
      onTapCancel: enabled ? () => _setPressed(false) : null,
      onTapUp: enabled
          ? (_) {
              _setPressed(false);
              _fireHaptic();
              widget.onPressed?.call();
            }
          : null,
      child: AnimatedScale(
        scale: !enabled || reduce
            ? 1
            : (_pressed ? widget.scale : 1),
        duration: AppMotion.fast,
        curve: AppMotion.standard,
        child: AnimatedOpacity(
          opacity: enabled ? 1 : 0.45,
          duration: AppMotion.fast,
          child: widget.child,
        ),
      ),
    );
  }
}

/// Soft filled surface without heavy shadows — premium minimal depth.
class SoftSurface extends StatelessWidget {
  const SoftSurface({
    super.key,
    required this.child,
    this.padding,
    this.borderRadius,
    this.color,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final BorderRadius? borderRadius;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final radius = borderRadius ?? BorderRadius.circular(AppSpacing.radiusMd);
    final body = AnimatedContainer(
      duration: AppMotion.fast,
      curve: AppMotion.standard,
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? AppColors.surfaceMuted,
        borderRadius: radius,
      ),
      child: child,
    );

    if (onTap == null) return body;
    return Pressable(
      onPressed: onTap,
      borderRadius: radius,
      child: body,
    );
  }
}
