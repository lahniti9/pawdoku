import 'package:flutter/material.dart';

import '../cat_face_icon.dart';
import '../tutorial_hand.dart';
import '../../../core/theme/app_fonts.dart';

/// Shared palette for the beginner tutorial (matches reference flow).
abstract final class TutorialPalette {
  static const cream = Color(0xFFFDF8F5);
  static const dark = Color(0xFF3A3A3A);
  static const card = Colors.white;
  static const text = Color(0xFF5C4038);
  static const highlight = Color(0xFFC45C5C);
  static const button = Color(0xFFF29325);
  static const teal = Color(0xFF4EB1C1);
  static const orange = Color(0xFFFBA145);
  static const pink = Color(0xFFD47788);
  static const green = Color(0xFF98D18C);
  static const cyan = Color(0xFF5BC4D6);
}

/// White rounded instruction balloon with optional rich highlight spans.
class TutorialBalloon extends StatelessWidget {
  const TutorialBalloon({
    super.key,
    required this.spans,
    this.padding = const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
  });

  final List<InlineSpan> spans;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: TutorialPalette.card,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Text.rich(
        TextSpan(children: spans),
        textAlign: TextAlign.center,
      ),
    );
  }
}

TextSpan tutorialText(
  String text, {
  bool highlight = false,
  double size = 17,
  FontWeight weight = FontWeight.w700,
}) {
  return TextSpan(
    text: text,
    style: AppFonts.style(
      fontSize: size,
      fontWeight: weight,
      height: 1.25,
      color: highlight ? TutorialPalette.highlight : TutorialPalette.text,
    ),
  );
}

class TutorialPillButton extends StatelessWidget {
  const TutorialPillButton({
    super.key,
    required this.label,
    required this.onPressed,
  });

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: onPressed,
        style: ElevatedButton.styleFrom(
          backgroundColor: TutorialPalette.button,
          foregroundColor: Colors.white,
          elevation: 4,
          shadowColor: TutorialPalette.button.withValues(alpha: 0.45),
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(40),
          ),
          textStyle: AppFonts.style(
            fontSize: 20,
            fontWeight: FontWeight.w800,
          ),
        ),
        child: Text(label),
      ),
    );
  }
}

enum TutorialCellMark { empty, cat, blocked }

class TutorialCell {
  const TutorialCell({
    required this.color,
    this.mark = TutorialCellMark.empty,
    this.emphasis = false,
  });

  final Color color;
  final TutorialCellMark mark;
  final bool emphasis;

  TutorialCell copyWith({
    Color? color,
    TutorialCellMark? mark,
    bool? emphasis,
  }) {
    return TutorialCell(
      color: color ?? this.color,
      mark: mark ?? this.mark,
      emphasis: emphasis ?? this.emphasis,
    );
  }
}

typedef TutorialCellTap = void Function(int row, int col);
typedef TutorialCellDoubleTap = void Function(int row, int col);

/// 4×4 demo board used across beginner tutorial steps.
class TutorialBoard extends StatelessWidget {
  const TutorialBoard({
    super.key,
    required this.cells,
    this.onTap,
    this.onDoubleTap,
    this.handAt,
    this.showPulseAt,
    this.framed = true,
    this.dimmed = false,
  });

  final List<List<TutorialCell>> cells;
  final TutorialCellTap? onTap;
  final TutorialCellDoubleTap? onDoubleTap;
  final (int, int)? handAt;
  final (int, int)? showPulseAt;
  final bool framed;
  final bool dimmed;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final side = constraints.maxWidth.clamp(0.0, 360.0);
        final gap = side * 0.025;
        final cell = (side - gap * 5) / 4;

        Widget board = SizedBox(
          width: side,
          height: side,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              for (var r = 0; r < 4; r++)
                for (var c = 0; c < 4; c++)
                  Positioned(
                    left: gap + c * (cell + gap),
                    top: gap + r * (cell + gap),
                    width: cell,
                    height: cell,
                    child: _Tile(
                      cell: cells[r][c],
                      size: cell,
                      pulse: showPulseAt == (r, c),
                      onTap: onTap == null ? null : () => onTap!(r, c),
                      onDoubleTap:
                          onDoubleTap == null ? null : () => onDoubleTap!(r, c),
                    ),
                  ),
              if (handAt != null)
                Positioned(
                  left: gap + handAt!.$2 * (cell + gap) + cell * 0.35,
                  top: gap + handAt!.$1 * (cell + gap) + cell * 0.35,
                  child: IgnorePointer(
                    child: TutorialPointer(size: cell * 1.15),
                  ),
                ),
            ],
          ),
        );

        if (framed) {
          board = Container(
            padding: EdgeInsets.all(gap),
            decoration: BoxDecoration(
              color: dimmed ? const Color(0xFF4A4A4A) : Colors.white,
              borderRadius: BorderRadius.circular(22),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: dimmed ? 0.25 : 0.08),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: board,
          );
        }

        return Center(child: board);
      },
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.cell,
    required this.size,
    required this.pulse,
    this.onTap,
    this.onDoubleTap,
  });

  final TutorialCell cell;
  final double size;
  final bool pulse;
  final VoidCallback? onTap;
  final VoidCallback? onDoubleTap;

  @override
  Widget build(BuildContext context) {
    final child = AnimatedContainer(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOut,
      decoration: BoxDecoration(
        color: cell.emphasis ? TutorialPalette.cyan : cell.color,
        borderRadius: BorderRadius.circular(size * 0.18),
        boxShadow: cell.emphasis || pulse
            ? [
                BoxShadow(
                  color: (cell.emphasis ? TutorialPalette.cyan : cell.color)
                      .withValues(alpha: 0.55),
                  blurRadius: 10,
                  spreadRadius: 1,
                ),
              ]
            : null,
      ),
      child: Center(
        child: switch (cell.mark) {
          TutorialCellMark.cat => CatFaceIcon(size: size * 0.72),
          TutorialCellMark.blocked => Text(
              '✕',
              style: TextStyle(
                fontSize: size * 0.48,
                fontWeight: FontWeight.w800,
                color: Colors.white.withValues(alpha: 0.92),
                height: 1,
              ),
            ),
          TutorialCellMark.empty => const SizedBox.shrink(),
        },
      ),
    );

    return GestureDetector(
      onTap: onTap,
      onDoubleTap: onDoubleTap,
      child: pulse ? _PulseRing(child: child) : child,
    );
  }
}

class _PulseRing extends StatefulWidget {
  const _PulseRing({required this.child});

  final Widget child;

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    )..repeat();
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
        final t = Curves.easeOut.transform(_c.value);
        return Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: [
            Transform.scale(
              scale: 1 + 0.35 * t,
              child: Opacity(
                opacity: (1 - t).clamp(0.0, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 3),
                  ),
                ),
              ),
            ),
            child!,
          ],
        );
      },
      child: widget.child,
    );
  }
}

/// Animated pointing hand with tap ripple (for double-tap coaching).
class TutorialPointer extends StatefulWidget {
  const TutorialPointer({super.key, this.size = 72});

  final double size;

  @override
  State<TutorialPointer> createState() => _TutorialPointerState();
}

class _TutorialPointerState extends State<TutorialPointer>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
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
        final bob = (1 - _c.value) * 10;
        return Transform.translate(
          offset: Offset(6, bob),
          child: child,
        );
      },
      child: TutorialHand(size: widget.size),
    );
  }
}
