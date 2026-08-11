import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:lottie/lottie.dart';
import 'package:provider/provider.dart';

import '../../../core/animation/animation_manager.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_fonts.dart';
import '../../../core/theme/app_motion.dart';
import '../cat_face_icon.dart';

/// Listens to [AnimationManager] and paints fullscreen event overlays.
class AnimationHost extends StatefulWidget {
  const AnimationHost({super.key, required this.child});

  final Widget child;

  @override
  State<AnimationHost> createState() => _AnimationHostState();
}

class _AnimationHostState extends State<AnimationHost> {
  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        Consumer<AnimationManager>(
          builder: (context, anims, _) {
            final req = anims.overlay;
            if (req == null) return const SizedBox.shrink();
            return EventAnimationOverlay(
              key: ValueKey(req.id),
              request: req,
              onFinished: () => anims.dismiss(req.id),
            );
          },
        ),
      ],
    );
  }
}

class EventAnimationOverlay extends StatefulWidget {
  const EventAnimationOverlay({
    super.key,
    required this.request,
    required this.onFinished,
  });

  final AnimationRequest request;
  final VoidCallback onFinished;

  @override
  State<EventAnimationOverlay> createState() => _EventAnimationOverlayState();
}

class _EventAnimationOverlayState extends State<EventAnimationOverlay>
    with TickerProviderStateMixin {
  late final AnimationController _enter;
  late final ConfettiController _confetti;
  bool _finishing = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );

    _confetti = ConfettiController(
      duration: const Duration(milliseconds: 1800),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _reduceMotion = MediaQuery.disableAnimationsOf(context);
      if (_reduceMotion) {
        _enter.value = 1;
        final max = widget.request.duration ?? const Duration(milliseconds: 400);
        Future<void>.delayed(
          Duration(milliseconds: (max.inMilliseconds * 0.35).round().clamp(120, 500)),
          () {
            if (mounted) _finish();
          },
        );
      } else {
        _enter.forward();
        if (widget.request.showConfetti) {
          _confetti.play();
        }
        final max = widget.request.duration;
        if (max != null &&
            max.inMilliseconds < const Duration(days: 1).inMilliseconds) {
          Future<void>.delayed(max, () {
            if (mounted) _finish();
          });
        }
      }
      setState(() {});
    });
  }

  void _finish() {
    if (_finishing || !mounted) return;
    _finishing = true;
    _enter.reverse().whenComplete(() {
      if (mounted) widget.onFinished();
    });
  }

  @override
  void dispose() {
    _enter.dispose();
    _confetti.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final req = widget.request;
    final primary = AnimationAssets.primaryFor(req.event);
    final secondary = AnimationAssets.secondaryFor(req.event);
    final anims = context.read<AnimationManager>();

    // Must expand: as a Stack child, Material otherwise shrink-wraps to the
    // Lottie + label and sits in the top-left as a grey blob.
    return SizedBox.expand(
      child: Material(
        color: Colors.black.withValues(alpha: 0.28),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          child: Stack(
            alignment: Alignment.center,
            children: [
              if (req.showConfetti && !_reduceMotion) ...[
                Align(
                  alignment: Alignment.topCenter,
                  child: ConfettiWidget(
                    confettiController: _confetti,
                    blastDirectionality: BlastDirectionality.explosive,
                    emissionFrequency: 0.08,
                    numberOfParticles: 18,
                    maxBlastForce: 28,
                    minBlastForce: 10,
                    gravity: 0.22,
                    colors: const [
                      Color(0xFFF48FB1),
                      Color(0xFF81D4FA),
                      Color(0xFFFFC107),
                      Color(0xFFCE93D8),
                      Color(0xFFC5E1A5),
                    ],
                  ),
                ),
              ],
              AnimatedBuilder(
                animation: _enter,
                builder: (context, child) {
                  final t = Curves.easeOutBack.transform(_enter.value);
                  final fade = Curves.easeOut.transform(_enter.value);
                  var scale = 1.0;
                  var opacity = fade;
                  var dy = 0.0;

                  switch (req.preset) {
                    case MotionPreset.none:
                      opacity = 1;
                    case MotionPreset.fade:
                      break;
                    case MotionPreset.scale:
                      scale = 0.72 + 0.28 * t;
                    case MotionPreset.bounce:
                      scale = 0.7 + 0.3 * t;
                      dy = (1 - t) * 24;
                    case MotionPreset.fadeScale:
                      scale = 0.78 + 0.22 * t;
                  }

                  return Opacity(
                    opacity: opacity.clamp(0.0, 1.0),
                    child: Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.scale(scale: scale, child: child),
                    ),
                  );
                },
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: req.size,
                      height: req.size,
                      child: _EventVisual(
                        event: req.event,
                        size: req.size,
                        loop: req.loop,
                        primary: primary,
                        secondary: secondary,
                        composition: anims.compositionFor(primary),
                        secondaryComposition: secondary == null
                            ? null
                            : anims.compositionFor(secondary),
                      ),
                    ),
                    if (req.message != null) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.surface.withValues(alpha: 0.95),
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Text(
                          req.message!,
                          textAlign: TextAlign.center,
                          style: AppFonts.style(
                            fontSize: 18,
                            fontWeight: FontWeight.w800,
                            color: AppColors.textPrimary,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Level-start / onboarding use the animated cat; other events keep Lottie.
class _EventVisual extends StatelessWidget {
  const _EventVisual({
    required this.event,
    required this.size,
    required this.loop,
    required this.primary,
    this.secondary,
    this.composition,
    this.secondaryComposition,
  });

  final GameAnimEvent event;
  final double size;
  final bool loop;
  final String primary;
  final String? secondary;
  final LottieComposition? composition;
  final LottieComposition? secondaryComposition;

  bool get _useCat =>
      event == GameAnimEvent.levelStart || event == GameAnimEvent.onboarding;

  @override
  Widget build(BuildContext context) {
    if (_useCat) {
      return Center(
        child: DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: AppColors.glowSuccess.withValues(alpha: 0.45),
                blurRadius: size * 0.28,
                spreadRadius: size * 0.04,
              ),
            ],
          ),
          child: CatFaceIcon(
            size: size * 0.82,
            glow: true,
            animated: true,
          ),
        ),
      );
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        _LottieBox(
          path: primary,
          composition: composition,
          size: size,
          loop: loop,
        ),
        if (secondary != null && event != GameAnimEvent.failure)
          IgnorePointer(
            child: _LottieBox(
              path: secondary!,
              composition: secondaryComposition,
              size: size * 1.15,
              loop: false,
            ),
          ),
      ],
    );
  }
}

class _LottieBox extends StatelessWidget {
  const _LottieBox({
    required this.path,
    required this.size,
    required this.loop,
    this.composition,
  });

  final String path;
  final LottieComposition? composition;
  final double size;
  final bool loop;

  @override
  Widget build(BuildContext context) {
    if (composition != null) {
      return Lottie(
        composition: composition,
        width: size,
        height: size,
        fit: BoxFit.contain,
        repeat: loop,
      );
    }
    return Lottie.asset(
      path,
      width: size,
      height: size,
      fit: BoxFit.contain,
      repeat: loop,
    );
  }
}

/// Soft bounce + scale used for tile / button delight.
class BounceScale extends StatefulWidget {
  const BounceScale({
    super.key,
    required this.child,
    this.trigger = false,
    this.duration = const Duration(milliseconds: 420),
  });

  final Widget child;
  final bool trigger;
  final Duration duration;

  @override
  State<BounceScale> createState() => _BounceScaleState();
}

class _BounceScaleState extends State<BounceScale>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didUpdateWidget(covariant BounceScale oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.trigger && !oldWidget.trigger) {
      _c.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _c,
      builder: (context, child) {
        final t = _c.value;
        final scale = 1 + 0.12 * math.sin(t * math.pi);
        return Transform.scale(scale: scale, child: child);
      },
      child: widget.child,
    );
  }
}

/// Fade + gentle rise page route — premium, short, reduce-motion aware.
///
/// [opaque] must be false: with an opacity fade on an opaque route, Flutter
/// does not paint the route underneath during pop, which shows a full black
/// frame when leaving GameScreen (and other fades).
class FadeSlidePageRoute<T> extends PageRouteBuilder<T> {
  FadeSlidePageRoute({required Widget page})
      : super(
          opaque: false,
          pageBuilder: (context, animation, secondaryAnimation) => page,
          transitionDuration: AppMotion.page,
          reverseTransitionDuration: AppMotion.pageReverse,
          transitionsBuilder: (context, animation, secondaryAnimation, child) {
            if (MediaQuery.disableAnimationsOf(context)) {
              return child;
            }
            final curved = CurvedAnimation(
              parent: animation,
              curve: AppMotion.standard,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.028),
                  end: Offset.zero,
                ).animate(curved),
                child: child,
              ),
            );
          },
        );
}
