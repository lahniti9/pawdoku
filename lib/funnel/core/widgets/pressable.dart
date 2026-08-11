import 'package:flutter/material.dart';

import '../motion/app_motion.dart';
import '../ux/app_feedback.dart';

enum PressHaptic { none, selection, light, medium }

/// Scale-on-press wrapper with optional haptic — keeps taps feeling native.
class Pressable extends StatefulWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.enabled = true,
    this.scale = 0.97,
    this.haptic = PressHaptic.selection,
    this.borderRadius,
    this.behavior = HitTestBehavior.opaque,
    this.minSize = 44,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final bool enabled;
  final double scale;
  final PressHaptic haptic;
  final BorderRadius? borderRadius;
  final HitTestBehavior behavior;
  final double minSize;

  @override
  State<Pressable> createState() => _PressableState();
}

class _PressableState extends State<Pressable> {
  bool _pressed = false;

  Future<void> _haptic() async {
    switch (widget.haptic) {
      case PressHaptic.none:
        return;
      case PressHaptic.selection:
        await AppFeedback.selection(context);
      case PressHaptic.light:
        await AppFeedback.lightTap(context);
      case PressHaptic.medium:
        await AppFeedback.mediumTap(context);
    }
  }

  void _setPressed(bool value) {
    if (!widget.enabled || widget.onTap == null && widget.onLongPress == null) {
      return;
    }
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final duration = AppMotion.of(context, duration: AppMotion.fast);
    final child = AnimatedScale(
      scale: _pressed ? widget.scale : 1,
      duration: duration,
      curve: AppMotion.curve(context),
      child: AnimatedOpacity(
        opacity: widget.enabled ? 1 : 0.45,
        duration: duration,
        child: widget.child,
      ),
    );

    return Semantics(
      button: widget.onTap != null,
      enabled: widget.enabled,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.minSize,
          minHeight: widget.minSize,
        ),
        child: GestureDetector(
          behavior: widget.behavior,
          onTapDown: (_) => _setPressed(true),
          onTapUp: (_) => _setPressed(false),
          onTapCancel: () => _setPressed(false),
          onTap: widget.enabled && widget.onTap != null
              ? () async {
                  await _haptic();
                  if (!mounted) return;
                  widget.onTap!();
                }
              : null,
          onLongPress: widget.enabled && widget.onLongPress != null
              ? () async {
                  await AppFeedback.mediumTap(context);
                  if (!mounted) return;
                  widget.onLongPress!();
                }
              : null,
          child: widget.borderRadius == null
              ? child
              : ClipRRect(borderRadius: widget.borderRadius!, child: child),
        ),
      ),
    );
  }
}
