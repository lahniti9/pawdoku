import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../domain/models/game_models.dart';
import '../../domain/models/puzzle.dart';
import '../../l10n/app_localizations.dart';
import 'cat_face_icon.dart';
import 'game_icons.dart';

/// The colored region grid with cats / X marks.
class PuzzleGrid extends StatelessWidget {
  const PuzzleGrid({
    super.key,
    required this.board,
    required this.onTap,
    required this.onDoubleTap,
    this.glowCell,
    this.mistakeCell,
    this.hintCell,
    this.pulseCell,
  });

  final BoardState board;
  final void Function(int row, int col) onTap;
  final void Function(int row, int col) onDoubleTap;
  final CellPos? glowCell;
  final CellPos? mistakeCell;
  final CellPos? hintCell;
  final CellPos? pulseCell;

  @override
  Widget build(BuildContext context) {
    final size = board.puzzle.size;
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth < constraints.maxHeight
            ? constraints.maxWidth
            : constraints.maxHeight;
        return Center(
          child: Container(
            width: side,
            height: side,
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: AppColors.surface,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.07),
                  blurRadius: 16,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: AspectRatio(
              aspectRatio: 1,
              child: GridView.builder(
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: size,
                  mainAxisSpacing: size >= 8 ? 3 : 5,
                  crossAxisSpacing: size >= 8 ? 3 : 5,
                ),
                itemCount: size * size,
                itemBuilder: (context, index) {
                  final row = index ~/ size;
                  final col = index % size;
                  final pos = CellPos(row, col);
                  return PuzzleTile(
                    color: AppColors.regionPalette[
                        board.puzzle.regions[row][col] %
                            AppColors.regionPalette.length],
                    mark: board.markAt(row, col),
                    glowing: glowCell == pos,
                    mistaken: mistakeCell == pos,
                    hinted: hintCell == pos,
                    pulsing: pulseCell == pos,
                    compact: size >= 8,
                    onTap: () => onTap(row, col),
                    onDoubleTap: () => onDoubleTap(row, col),
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}

class PuzzleTile extends StatefulWidget {
  const PuzzleTile({
    super.key,
    required this.color,
    required this.mark,
    required this.onTap,
    required this.onDoubleTap,
    this.glowing = false,
    this.mistaken = false,
    this.hinted = false,
    this.pulsing = false,
    this.compact = false,
  });

  final Color color;
  final CellMark mark;
  final VoidCallback onTap;
  final VoidCallback onDoubleTap;
  final bool glowing;
  final bool mistaken;
  final bool hinted;
  final bool pulsing;
  final bool compact;

  @override
  State<PuzzleTile> createState() => _PuzzleTileState();
}

class _PuzzleTileState extends State<PuzzleTile>
    with TickerProviderStateMixin {
  late final AnimationController _pulse;
  late final AnimationController _press;
  late final AnimationController _mistakeShake;

  @override
  void initState() {
    super.initState();
    _pulse = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _press = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
      lowerBound: 0.92,
      upperBound: 1,
      value: 1,
    );
    _mistakeShake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    if (widget.pulsing) _pulse.repeat(reverse: true);
    if (widget.mistaken) _mistakeShake.forward(from: 0);
  }

  @override
  void didUpdateWidget(covariant PuzzleTile oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.pulsing && !_pulse.isAnimating) {
      _pulse.repeat(reverse: true);
    } else if (!widget.pulsing && _pulse.isAnimating) {
      _pulse.stop();
      _pulse.value = 0;
    }
    if (widget.mistaken && !oldWidget.mistaken) {
      _mistakeShake.forward(from: 0);
    }
  }

  @override
  void dispose() {
    _pulse.dispose();
    _press.dispose();
    _mistakeShake.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final radius = widget.compact ? 8.0 : 12.0;

    return GestureDetector(
      onTapDown: (_) => _press.reverse(),
      onTapUp: (_) {
        _press.forward();
        widget.onTap();
      },
      onTapCancel: () => _press.forward(),
      onDoubleTap: widget.onDoubleTap,
      child: AnimatedBuilder(
        animation: Listenable.merge([_pulse, _press, _mistakeShake]),
        builder: (context, child) {
          final glowStrength =
              widget.pulsing ? 0.35 + _pulse.value * 0.45 : 0.0;
          final shake = widget.mistaken
              ? math.sin(_mistakeShake.value * math.pi * 6) *
                  5 *
                  (1 - _mistakeShake.value)
              : 0.0;
          return Transform.translate(
            offset: Offset(shake, 0),
            child: Transform.scale(
              scale: _press.value,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(radius),
                  boxShadow: [
                    if (widget.glowing)
                      BoxShadow(
                        color: AppColors.glowSuccess.withValues(alpha: 0.9),
                        blurRadius: 10,
                        spreadRadius: 1,
                      ),
                    if (widget.mistaken)
                      BoxShadow(
                        color: AppColors.heart.withValues(alpha: 0.65),
                        blurRadius: 14,
                        spreadRadius: 2,
                      ),
                    if (widget.pulsing)
                      BoxShadow(
                        color:
                            AppColors.glowBlue.withValues(alpha: glowStrength),
                        blurRadius: 12,
                        spreadRadius: 1,
                      ),
                  ],
                ),
                child: child,
              ),
            ),
          );
        },
        child: Material(
          color: widget.color,
          borderRadius: BorderRadius.circular(radius),
          child: Semantics(
            button: true,
            label: switch (widget.mark) {
              CellMark.cat =>
                AppLocalizations.of(context).cellCatSemantic,
              CellMark.blocked =>
                AppLocalizations.of(context).cellBlockedSemantic,
              CellMark.empty =>
                AppLocalizations.of(context).cellEmptySemantic,
            },
            child: Center(child: _buildContent()),
          ),
        ),
      ),
    );
  }

  Widget _buildContent() {
    if (widget.mistaken && widget.mark != CellMark.cat) {
      return BrokenHeartIcon(size: widget.compact ? 22 : 30);
    }
    switch (widget.mark) {
      case CellMark.cat:
        return CatFaceIcon(
          size: widget.compact ? 28 : 40,
          glow: widget.glowing,
        );
      case CellMark.blocked:
        return Text(
          '✕',
          style: TextStyle(
            fontSize: widget.compact ? 20 : 28,
            fontWeight: FontWeight.w800,
            color: Colors.white.withValues(alpha: 0.95),
            height: 1,
            shadows: [
              Shadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 2,
              ),
            ],
          ),
        );
      case CellMark.empty:
        if (widget.hinted) {
          return Text(
            '?',
            style: AppFonts.style(
              fontSize: widget.compact ? 22 : 28,
              fontWeight: FontWeight.w700,
              color: Colors.white.withValues(alpha: 0.95),
            ),
          );
        }
        return const SizedBox.shrink();
    }
  }
}
