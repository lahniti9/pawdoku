import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../theme/app_colors.dart';
import '../theme/rbx_colors.dart';
import 'pressable.dart';

/// Borderless selectable row used in onboarding, language, favorites, quiz.
class SelectableTile extends StatelessWidget {
  const SelectableTile({
    super.key,
    required this.selected,
    required this.onTap,
    required this.child,
    this.enabled = true,
    this.trailing,
    this.padding = const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
    this.selectedBackground,
    this.error = false,
  });

  final bool selected;
  final VoidCallback onTap;
  final Widget child;
  final bool enabled;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;
  final Color? selectedBackground;
  final bool error;

  @override
  Widget build(BuildContext context) {
    final c = context.rbx;
    final bg = error
        ? AppColors.danger.withValues(alpha: 0.14)
        : selected
            ? (selectedBackground ?? c.accentDim)
            : c.card;
    final accent = error ? AppColors.danger : AppColors.accent;

    return Pressable(
      enabled: enabled,
      onTap: onTap,
      haptic: PressHaptic.selection,
      scale: 0.985,
      borderRadius: BorderRadius.circular(18),
      child: AnimatedContainer(
        duration: AppMotion.of(context, duration: AppMotion.fast),
        curve: AppMotion.curve(context),
        padding: padding,
        constraints: const BoxConstraints(minHeight: 56),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(18),
          border: selected || error
              ? Border.all(color: accent.withValues(alpha: 0.7), width: 1.2)
              : null,
        ),
        child: Row(
          children: [
            Expanded(child: child),
            if (trailing != null) ...[
              const SizedBox(width: 10),
              trailing!,
            ] else
              AnimatedSwitcher(
                duration: AppMotion.of(context, duration: AppMotion.fast),
                child: Icon(
                  selected
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  key: ValueKey('$selected$error'),
                  color: selected || error ? accent : c.textMuted,
                  size: 22,
                ),
              ),
          ],
        ),
      ),
    );
  }
}
