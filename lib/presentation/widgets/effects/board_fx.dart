import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../domain/models/game_models.dart';
import '../../../core/theme/app_fonts.dart';

/// Transient FX emitted by [GameController] for board feedback.
class BoardFxEvent {
  const BoardFxEvent({
    required this.id,
    required this.cell,
    this.scoreDelta,
    this.kind = BoardFxKind.place,
  });

  final int id;
  final CellPos cell;
  final int? scoreDelta;
  final BoardFxKind kind;
}

enum BoardFxKind { place, mistake, hint }

/// Floating +score and shooting-star trail over the puzzle grid.
class BoardFxOverlay extends StatefulWidget {
  const BoardFxOverlay({
    super.key,
    required this.event,
    required this.gridSize,
    required this.boardSide,
  });

  final BoardFxEvent? event;
  final int gridSize;
  final double boardSide;

  @override
  State<BoardFxOverlay> createState() => _BoardFxOverlayState();
}

class _BoardFxOverlayState extends State<BoardFxOverlay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c;
  BoardFxEvent? _active;

  @override
  void initState() {
    super.initState();
    _c = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
    _consume(widget.event);
  }

  @override
  void didUpdateWidget(covariant BoardFxOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.event?.id != oldWidget.event?.id) {
      _consume(widget.event);
    }
  }

  void _consume(BoardFxEvent? event) {
    if (event == null) return;
    _active = event;
    _c.forward(from: 0);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  Offset _cellCenter(CellPos cell) {
    final n = widget.gridSize;
    final pad = 10.0;
    final gap = n >= 8 ? 3.0 : 4.0;
    final inner = widget.boardSide - pad * 2;
    final cellSize = (inner - gap * (n - 1)) / n;
    final x = pad + cell.col * (cellSize + gap) + cellSize / 2;
    final y = pad + cell.row * (cellSize + gap) + cellSize / 2;
    return Offset(x, y);
  }

  @override
  Widget build(BuildContext context) {
    final event = _active;
    if (event == null) return const SizedBox.shrink();

    final start = _cellCenter(event.cell);
    final end = Offset(widget.boardSide * 0.5, -8);

    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = Curves.easeOutCubic.transform(_c.value);
          final pos = Offset.lerp(start, end, t)!;
          final fade = (1 - _c.value).clamp(0.0, 1.0);

          return Stack(
            clipBehavior: Clip.none,
            children: [
              if (event.kind == BoardFxKind.place)
                CustomPaint(
                  size: Size(widget.boardSide, widget.boardSide),
                  painter: _TrailPainter(
                    start: start,
                    end: pos,
                    progress: t,
                  ),
                ),
              Positioned(
                left: pos.dx - 14,
                top: pos.dy - 14,
                child: Opacity(
                  opacity: fade,
                  child: Icon(
                    Icons.star_rounded,
                    size: 28,
                    color: const Color(0xFFFFD54F).withValues(alpha: 0.95),
                    shadows: const [
                      Shadow(color: Color(0xFFFFF59D), blurRadius: 12),
                    ],
                  ),
                ),
              ),
              if (event.scoreDelta != null)
                Positioned(
                  left: start.dx - 28,
                  top: start.dy - 36 - 40 * t,
                  child: Opacity(
                    opacity: fade,
                    child: Text(
                      '+${event.scoreDelta}',
                      style: AppFonts.style(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.scorePop.withValues(alpha: 0.85),
                        shadows: [
                          Shadow(
                            color: Colors.white.withValues(alpha: 0.8),
                            blurRadius: 4,
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _TrailPainter extends CustomPainter {
  _TrailPainter({
    required this.start,
    required this.end,
    required this.progress,
  });

  final Offset start;
  final Offset end;
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0.02) return;
    final path = Path()
      ..moveTo(start.dx, start.dy)
      ..quadraticBezierTo(
        (start.dx + end.dx) / 2 + 24,
        (start.dy + end.dy) / 2,
        end.dx,
        end.dy,
      );

    final metric = path.computeMetrics().first;
    final extract = metric.extractPath(0, metric.length * progress);

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..shader = ui.Gradient.linear(
        start,
        end,
        [
          const Color(0x00FFD54F),
          const Color(0xFFFFCA28),
          const Color(0xFFFFF59D),
        ],
        const [0.0, 0.55, 1.0],
      );
    canvas.drawPath(extract, paint);

    // Spark dots along trail
    for (var i = 0; i < 5; i++) {
      final d = metric.length * progress * (i / 5);
      final tangent = metric.getTangentForOffset(d);
      if (tangent == null) continue;
      canvas.drawCircle(
        tangent.position,
        2.2 + math.sin(i + progress * 6) * 1.2,
        Paint()..color = const Color(0xFFFFF59D).withValues(alpha: 0.7),
      );
    }
  }

  @override
  bool shouldRepaint(covariant _TrailPainter oldDelegate) =>
      oldDelegate.progress != progress ||
      oldDelegate.start != start ||
      oldDelegate.end != end;
}
