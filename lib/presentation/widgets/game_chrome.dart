import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../l10n/app_localizations.dart';
import '../../core/utils/adaptive_icons.dart';
import 'cat_face_icon.dart';
import 'circular_icon_button.dart';
import 'game_icons.dart';

/// Top bar: back, level + score + timer, pause.
class GameHeader extends StatelessWidget {
  const GameHeader({
    super.key,
    required this.level,
    required this.score,
    required this.onBack,
    required this.onPause,
    this.elapsedListenable,
  });

  final int level;
  final int score;
  final VoidCallback onBack;
  final VoidCallback onPause;
  final ValueNotifier<int>? elapsedListenable;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Row(
        children: [
          CircularIconButton(
            icon: AdaptiveIcons.back,
            onPressed: onBack,
            tooltip: l10n.back,
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  l10n.levelLabel(level),
                  textAlign: TextAlign.center,
                  style: AppFonts.style(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                Text(
                  l10n.scoreLabel(score),
                  textAlign: TextAlign.center,
                  style: AppFonts.style(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    height: 1.1,
                  ),
                ),
                if (elapsedListenable != null)
                  ValueListenableBuilder<int>(
                    valueListenable: elapsedListenable!,
                    builder: (context, seconds, _) {
                      final m = seconds ~/ 60;
                      final s = seconds % 60;
                      final label =
                          '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
                      return Semantics(
                        liveRegion: true,
                        label: label,
                        child: Text(
                          label,
                          style: AppFonts.style(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      );
                    },
                  ),
              ],
            ),
          ),
          CircularIconButton(
            icon: AdaptiveIcons.pause,
            onPressed: onPause,
            tooltip: l10n.pause,
          ),
        ],
      ),
    );
  }
}

/// Progress (cats) + fish lives.
class StatusPills extends StatelessWidget {
  const StatusPills({
    super.key,
    required this.placed,
    required this.total,
    required this.hearts,
    required this.maxHearts,
  });

  final int placed;
  final int total;
  final int hearts;
  final int maxHearts;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _Pill(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CatFaceIcon(size: 30),
                const SizedBox(width: 8),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$placed',
                        style: AppFonts.style(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.progress,
                        ),
                      ),
                      TextSpan(
                        text: '/$total',
                        style: AppFonts.style(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          _Pill(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(maxHearts, (i) {
                final filled = i < hearts;
                return Padding(
                  padding: EdgeInsets.only(left: i == 0 ? 0 : 6),
                  child: FishIcon(
                    size: 22,
                    filled: filled,
                    sparkle: filled && i == hearts - 1,
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
      ),
      child: child,
    );
  }
}

/// Three rule cards with mini diagrams.
class RuleCards extends StatelessWidget {
  const RuleCards({
    super.key,
    required this.rules,
    this.activeIndex = -1,
  });

  final List<String> rules;
  final int activeIndex;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Row(
        children: List.generate(rules.length, (i) {
          final active = i == activeIndex;
          return Expanded(
            child: Padding(
              padding: EdgeInsets.only(
                left: i == 0 ? 0 : 5,
                right: i == rules.length - 1 ? 0 : 5,
              ),
              child: AnimatedContainer(
                duration: AppMotion.fast,
                curve: AppMotion.standard,
                padding: const EdgeInsets.fromLTRB(6, 8, 6, 8),
                decoration: BoxDecoration(
                  color: active
                      ? AppColors.surface
                      : AppColors.surfaceMuted,
                  borderRadius: BorderRadius.circular(AppSpacing.radiusSm),
                  border: active
                      ? Border.all(
                          color: AppColors.ruleHighlight.withValues(alpha: 0.35),
                          width: 1.5,
                        )
                      : null,
                ),
                child: Column(
                  children: [
                    _RuleDiagram(kind: i),
                    const SizedBox(height: 6),
                    Text(
                      rules[i],
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: AppFonts.style(
                        fontSize: 10.5,
                        height: 1.15,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }),
      ),
    );
  }
}

class _RuleDiagram extends StatelessWidget {
  const _RuleDiagram({required this.kind});

  final int kind;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 44,
      height: 32,
      child: CustomPaint(painter: _RuleDiagramPainter(kind)),
    );
  }
}

class _RuleDiagramPainter extends CustomPainter {
  _RuleDiagramPainter(this.kind);

  final int kind;

  @override
  void paint(Canvas canvas, Size size) {
    final cell = size.width / 3.2;
    final gap = 1.5;
    final colors = [
      const Color(0xFFFFD77D),
      const Color(0xFF9589D7),
      const Color(0xFFE391A4),
    ];

    for (var r = 0; r < 2; r++) {
      for (var c = 0; c < 3; c++) {
        final rect = RRect.fromRectAndRadius(
          Rect.fromLTWH(
            c * (cell + gap),
            r * (cell + gap) + 2,
            cell,
            cell,
          ),
          const Radius.circular(3),
        );
        canvas.drawRRect(rect, Paint()..color = colors[c]);
      }
    }

    final cat = Paint()..color = const Color(0xFF3E2723);
    void drawCat(int r, int c) {
      final cx = c * (cell + gap) + cell / 2;
      final cy = r * (cell + gap) + 2 + cell / 2;
      canvas.drawCircle(Offset(cx, cy), cell * 0.28, cat);
      canvas.drawCircle(
        Offset(cx, cy),
        cell * 0.16,
        Paint()..color = Colors.white,
      );
    }

    switch (kind) {
      case 0: // one per color
        drawCat(0, 0);
        drawCat(1, 1);
        drawCat(0, 2);
      case 1: // row/col
        drawCat(0, 1);
        // highlight row/col lightly
        canvas.drawRect(
          Rect.fromLTWH(0, 2, size.width, cell),
          Paint()..color = Colors.white.withValues(alpha: 0.2),
        );
      case 2: // cannot touch
        drawCat(0, 1);
        final xPaint = Paint()
          ..color = Colors.white
          ..strokeWidth = 1.6
          ..strokeCap = StrokeCap.round;
        for (final p in [(0, 0), (0, 2), (1, 1)]) {
          final cx = p.$2 * (cell + gap) + cell / 2;
          final cy = p.$1 * (cell + gap) + 2 + cell / 2;
          canvas.drawLine(
            Offset(cx - 3, cy - 3),
            Offset(cx + 3, cy + 3),
            xPaint,
          );
          canvas.drawLine(
            Offset(cx + 3, cy - 3),
            Offset(cx - 3, cy + 3),
            xPaint,
          );
        }
    }
  }

  @override
  bool shouldRepaint(covariant _RuleDiagramPainter oldDelegate) =>
      oldDelegate.kind != kind;
}

/// Bottom cat (undo) + hint circular action buttons.
class GameActionBar extends StatelessWidget {
  const GameActionBar({
    super.key,
    required this.undosLeft,
    required this.hintsLeft,
    required this.onUndo,
    required this.onHint,
  });

  final int undosLeft;
  final int hintsLeft;
  final VoidCallback? onUndo;
  final VoidCallback? onHint;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(48, 4, 48, 8),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Tooltip(
            message: undosLeft > 0 ? l10n.undo : l10n.watchAdForUndo,
            child: _BadgeAction(
              badge: undosLeft,
              enabled: onUndo != null,
              onTap: onUndo,
              child: const CatFaceIcon(size: 48),
            ),
          ),
          Tooltip(
            message: hintsLeft > 0 ? l10n.hint : l10n.watchAdForHint,
            child: _BadgeAction(
              badge: hintsLeft,
              enabled: onHint != null,
              onTap: onHint,
              child: const LightbulbIcon(size: 40),
            ),
          ),
        ],
      ),
    );
  }
}

class _BadgeAction extends StatefulWidget {
  const _BadgeAction({
    required this.child,
    required this.badge,
    required this.enabled,
    this.onTap,
  });

  final Widget child;
  final int badge;
  final bool enabled;
  final VoidCallback? onTap;

  @override
  State<_BadgeAction> createState() => _BadgeActionState();
}

class _BadgeActionState extends State<_BadgeAction> {
  double _scale = 1;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: widget.enabled ? (_) => setState(() => _scale = 0.92) : null,
      onTapUp: widget.enabled
          ? (_) {
              setState(() => _scale = 1);
              widget.onTap?.call();
            }
          : null,
      onTapCancel: () => setState(() => _scale = 1),
      child: AnimatedScale(
        scale: _scale,
        duration: AppMotion.instant,
        curve: AppMotion.standard,
        child: Opacity(
          opacity: widget.enabled ? 1 : 0.45,
          child: SizedBox(
            width: 72,
            height: 72,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: 72,
                  height: 72,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: AppColors.surfaceMuted,
                  ),
                  child: Center(child: widget.child),
                ),
                if (widget.badge > 0)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      constraints: const BoxConstraints(minWidth: 22),
                      height: 22,
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: AppColors.badge,
                        borderRadius: BorderRadius.circular(11),
                      ),
                      child: Text(
                        '${widget.badge}',
                        style: AppFonts.style(
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                        ),
                      ),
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
