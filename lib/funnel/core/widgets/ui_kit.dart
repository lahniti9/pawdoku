import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/rbx_colors.dart';
import 'pressable.dart';

class GlassCard extends StatelessWidget {
  const GlassCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpacing.lg),
    this.onTap,
    this.onLongPress,
    this.borderColor,
    this.color,
    this.radius = AppSpacing.cardRadius,
    this.outlined = false,
    this.haptic = PressHaptic.selection,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final Color? borderColor;
  final Color? color;
  final double radius;
  /// When true, draws a hairline border. Default is borderless surface contrast.
  final bool outlined;
  final PressHaptic haptic;

  @override
  Widget build(BuildContext context) {
    final c = context.rbx;
    final isDark = context.isDark;
    final radiusGeom = BorderRadius.circular(radius);
    // Light: flat surface contrast only. Borders/shadows only when requested.
    final showBorder = outlined || borderColor != null;
    final content = AnimatedContainer(
      duration: AppMotion.of(context, duration: AppMotion.fast),
      curve: AppMotion.curve(context),
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? c.card,
        borderRadius: radiusGeom,
        border: showBorder
            ? Border.all(
                color: borderColor ?? c.border.withValues(alpha: isDark ? 0.55 : 1),
                width: 0.8,
              )
            : null,
      ),
      child: child,
    );

    if (onTap == null && onLongPress == null) return content;
    return Pressable(
      onTap: onTap,
      onLongPress: onLongPress,
      haptic: haptic,
      borderRadius: radiusGeom,
      scale: 0.985,
      child: content,
    );
  }
}

class NeonButton extends StatelessWidget {
  const NeonButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.enabled = true,
    this.expand = true,
    this.height = 52,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool expand;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.rbx;
    final isOn = enabled && onPressed != null;
    final radius = BorderRadius.circular(AppSpacing.pillRadius);
    final child = AnimatedContainer(
      duration: AppMotion.of(context, duration: AppMotion.fast),
      height: height,
      alignment: Alignment.center,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: isOn ? AppColors.accent : c.field,
        borderRadius: radius,
      ),
      child: Text(
        label.toUpperCase(),
        style: TextStyle(
          color: isOn
              ? AppColors.textOnAccent
              : c.textMuted.withValues(alpha: 0.75),
          fontWeight: FontWeight.w800,
          fontSize: 14,
          letterSpacing: 0.5,
        ),
      ),
    );

    return Pressable(
      enabled: isOn,
      onTap: onPressed,
      haptic: PressHaptic.medium,
      borderRadius: radius,
      scale: 0.96,
      child: expand ? SizedBox(width: double.infinity, child: child) : child,
    );
  }
}

class IconTile extends StatelessWidget {
  const IconTile({
    super.key,
    required this.icon,
    this.size = 42,
    this.iconSize = 22,
    this.color,
    this.iconColor,
  });

  final IconData icon;
  final double size;
  final double iconSize;
  final Color? color;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final c = context.rbx;
    final fill = color ?? c.iconTile;
    return AnimatedContainer(
      duration: AppMotion.of(context, duration: AppMotion.fast),
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(AppSpacing.iconTileRadius),
      ),
      child: Icon(icon, size: iconSize, color: iconColor ?? AppColors.accent),
    );
  }
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(
    this.text, {
    super.key,
    this.trailing,
    this.color,
  });

  final String text;
  final Widget? trailing;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final c = context.rbx;
    // Light: muted labels; Dark: keep brand accent for pop.
    final labelColor = color ??
        (context.isDark ? AppColors.accent : c.textMuted);
    return Row(
      children: [
        Expanded(
          child: Text(
            text.toUpperCase(),
            style: TextStyle(
              color: labelColor,
              fontSize: 11,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.0,
              height: 1.2,
            ),
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class SectionTitle extends StatelessWidget {
  const SectionTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: TextStyle(
        color: context.rbx.textPrimary,
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.2,
      ),
    );
  }
}
