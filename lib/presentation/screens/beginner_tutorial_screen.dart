import 'dart:math' as math;

import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/haptics.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/effects/animation_host.dart';
import '../widgets/tutorial/tutorial_kit.dart';
import 'daily_streak_screen.dart';
import 'game_screen.dart';
import 'home_screen.dart';

/// First-launch interactive tutorial that teaches Pawdoku rules.
class BeginnerTutorialScreen extends StatefulWidget {
  const BeginnerTutorialScreen({
    super.key,
    this.isFirstLaunch = false,
  });

  /// When true (cold start), finishing replaces the route with home/game.
  /// When false (replay from settings), finishing simply pops.
  final bool isFirstLaunch;

  @override
  State<BeginnerTutorialScreen> createState() => _BeginnerTutorialScreenState();
}

enum _Step {
  colorRule,
  doubleTap,
  rowColumn,
  adjacent,
  placeLast,
  complete,
}

class _BeginnerTutorialScreenState extends State<BeginnerTutorialScreen>
    with TickerProviderStateMixin {
  static const _solution = <(int, int)>{
    (0, 2),
    (1, 0),
    (2, 3),
    (3, 1),
  };

  late List<List<TutorialCell>> _cells;
  _Step _step = _Step.colorRule;
  late final AnimationController _enter;
  late final ConfettiController _confetti;
  final Set<(int, int)> _requiredMarks = {};
  bool _adBusy = false;

  @override
  void initState() {
    super.initState();
    _cells = _baseBoard(prefilled: {(0, 2)});
    _enter = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 480),
    )..forward();
    _confetti = ConfettiController(duration: const Duration(seconds: 2));
    AdManager.instance.loadInterstitial();
  }

  @override
  void dispose() {
    _enter.dispose();
    _confetti.dispose();
    super.dispose();
  }

  List<List<TutorialCell>> _baseBoard({
    Set<(int, int)> prefilled = const {},
    Set<(int, int)> blocked = const {},
    Set<(int, int)> emphasis = const {},
  }) {
    const colors = [
      [
        TutorialPalette.teal,
        TutorialPalette.orange,
        TutorialPalette.green,
        TutorialPalette.orange,
      ],
      [
        TutorialPalette.teal,
        TutorialPalette.orange,
        TutorialPalette.orange,
        TutorialPalette.orange,
      ],
      [
        TutorialPalette.teal,
        TutorialPalette.teal,
        TutorialPalette.pink,
        TutorialPalette.orange,
      ],
      [
        TutorialPalette.teal,
        TutorialPalette.pink,
        TutorialPalette.pink,
        TutorialPalette.orange,
      ],
    ];

    return List.generate(4, (r) {
      return List.generate(4, (c) {
        final pos = (r, c);
        final mark = prefilled.contains(pos)
            ? TutorialCellMark.cat
            : blocked.contains(pos)
                ? TutorialCellMark.blocked
                : TutorialCellMark.empty;
        return TutorialCell(
          color: colors[r][c],
          mark: mark,
          emphasis: emphasis.contains(pos),
        );
      });
    });
  }

  bool get _isDark => switch (_step) {
        _Step.colorRule || _Step.complete => false,
        _ => true,
      };

  Future<void> _go(_Step next) async {
    await _enter.reverse();
    if (!mounted) return;
    setState(() {
      _step = next;
      _configureStep(next);
    });
    await _enter.forward();
  }

  /// Mid-tutorial natural break (same sparse pattern as onboarding ad-break).
  Future<void> _leaveColorRule() async {
    if (_adBusy) return;
    _adBusy = true;
    try {
      await AdManager.instance.showInterstitialAtNaturalBreak(
        reason: 'tutorial_color_rule',
        maxCooldownWait: const Duration(seconds: 4),
        fillWait: const Duration(milliseconds: 1200),
      );
      if (!mounted) return;
      await _go(_Step.doubleTap);
    } finally {
      _adBusy = false;
    }
  }

  Future<void> _finish({required bool startGame}) async {
    if (_adBusy) return;
    _adBusy = true;
    final game = context.read<GameController>();
    final nav = Navigator.of(context);

    try {
      await AdManager.instance.showInterstitialAtNaturalBreak(
        reason: 'tutorial_complete',
        maxCooldownWait: const Duration(seconds: 4),
        fillWait: const Duration(milliseconds: 1200),
      );
      if (!mounted) return;

      await game.completeBeginnerTutorial();
      if (!mounted) return;

      if (!widget.isFirstLaunch) {
        nav.pop(); // leave tutorial
        if (startGame) {
          nav.pop(); // leave settings
          nav.push(FadeSlidePageRoute(page: const GameScreen(level: 1)));
        }
        return;
      }

      if (startGame) {
        if (!game.hasCheckedInToday) {
          nav.pushReplacement(
            FadeSlidePageRoute(
              page: const DailyStreakScreen(
                isLaunchGate: true,
                afterContinue: GameScreen(level: 1),
              ),
            ),
          );
        } else {
          nav.pushReplacement(
            FadeSlidePageRoute(page: const GameScreen(level: 1)),
          );
        }
      } else if (!game.hasCheckedInToday) {
        nav.pushReplacement(
          FadeSlidePageRoute(
            page: const DailyStreakScreen(isLaunchGate: true),
          ),
        );
      } else {
        nav.pushReplacement(
          FadeSlidePageRoute(page: const HomeScreen()),
        );
      }
    } finally {
      _adBusy = false;
    }
  }

  void _configureStep(_Step step) {
    _requiredMarks.clear();
    switch (step) {
      case _Step.colorRule:
        _cells = _baseBoard(prefilled: {(0, 2)});
      case _Step.doubleTap:
        _cells = _baseBoard();
      case _Step.rowColumn:
        _cells = _baseBoard(prefilled: {(0, 2)});
        // Same row + one cell below — enough to teach without busywork.
        _requiredMarks.addAll({
          (0, 0),
          (0, 1),
          (0, 3),
          (1, 2),
        });
        _applyEmphasis(_requiredMarks);
      case _Step.adjacent:
        _cells = _baseBoard(
          prefilled: {(0, 2), (3, 1)},
          blocked: {
            (0, 0),
            (0, 1),
            (0, 3),
            (1, 2),
            (2, 2),
            (3, 2),
            (1, 1),
            (2, 3),
            (3, 3),
          },
        );
        _requiredMarks.addAll({(2, 0), (2, 1), (3, 0)});
        _applyEmphasis(_requiredMarks);
      case _Step.placeLast:
        _cells = _baseBoard(
          prefilled: {(0, 2), (3, 1)},
          blocked: {
            (0, 0),
            (0, 1),
            (0, 3),
            (1, 1),
            (1, 2),
            (1, 3),
            (2, 0),
            (2, 1),
            (2, 2),
            (3, 0),
            (3, 2),
            (3, 3),
          },
        );
      case _Step.complete:
        _cells = _baseBoard(
          prefilled: _solution,
          blocked: {
            for (var r = 0; r < 4; r++)
              for (var c = 0; c < 4; c++)
                if (!_solution.contains((r, c))) (r, c),
          },
        );
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _confetti.play();
        });
    }
  }

  void _applyEmphasis(Set<(int, int)> positions) {
    _cells = List.generate(4, (r) {
      return List.generate(4, (c) {
        final cell = _cells[r][c];
        return cell.copyWith(emphasis: positions.contains((r, c)));
      });
    });
  }

  void _setMark(int r, int c, TutorialCellMark mark) {
    setState(() {
      _cells[r][c] = _cells[r][c].copyWith(
        mark: mark,
        emphasis: false,
      );
    });
  }

  Future<void> _onTap(int r, int c) async {
    final game = context.read<GameController>();
    switch (_step) {
      case _Step.rowColumn:
      case _Step.adjacent:
        if (!_requiredMarks.contains((r, c))) return;
        if (_cells[r][c].mark != TutorialCellMark.empty) return;
        AppHaptics.selection();
        await game.audio.mark();
        _setMark(r, c, TutorialCellMark.blocked);
        _requiredMarks.remove((r, c));
        if (_requiredMarks.isEmpty) {
          if (_step == _Step.rowColumn) {
            // Fill the rest of the column so the rule reads clearly.
            for (final pos in {(2, 2), (3, 2)}) {
              _setMark(pos.$1, pos.$2, TutorialCellMark.blocked);
            }
          }
          await Future<void>.delayed(const Duration(milliseconds: 350));
          if (!mounted) return;
          if (_step == _Step.rowColumn) {
            await _go(_Step.adjacent);
          } else {
            await _go(_Step.placeLast);
          }
        }
      default:
        break;
    }
  }

  Future<void> _onDoubleTap(int r, int c) async {
    final game = context.read<GameController>();
    switch (_step) {
      case _Step.doubleTap:
        if (r != 0 || c != 2) return;
        AppHaptics.success();
        await game.audio.placeCat();
        _setMark(r, c, TutorialCellMark.cat);
        await Future<void>.delayed(const Duration(milliseconds: 420));
        if (mounted) await _go(_Step.rowColumn);
      case _Step.placeLast:
        final target = _nextEmptySolution();
        if (target == null || target != (r, c)) return;
        AppHaptics.success();
        await game.audio.placeCat();
        _setMark(r, c, TutorialCellMark.cat);
        if (_nextEmptySolution() == null) {
          await Future<void>.delayed(const Duration(milliseconds: 420));
          if (mounted) await _go(_Step.complete);
        } else {
          setState(() {});
        }
      default:
        break;
    }
  }

  (int, int)? _nextEmptySolution() {
    for (final pos in _solution) {
      if (_cells[pos.$1][pos.$2].mark != TutorialCellMark.cat) return pos;
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final dark = _isDark;
    return Scaffold(
      backgroundColor: dark ? TutorialPalette.dark : TutorialPalette.cream,
      body: SafeArea(
        child: Stack(
          children: [
            FadeTransition(
              opacity: CurvedAnimation(parent: _enter, curve: Curves.easeOut),
              child: SlideTransition(
                position: Tween<Offset>(
                  begin: const Offset(0, 0.04),
                  end: Offset.zero,
                ).animate(
                  CurvedAnimation(parent: _enter, curve: Curves.easeOutCubic),
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
                  child: Column(
                    children: [
                      Expanded(child: _buildStepBody(dark)),
                      // Bottom banner, clear of step controls (≥16px top padding).
                      const BannerAdWidget(),
                    ],
                  ),
                ),
              ),
            ),
            if (_step == _Step.complete) ...[
              Align(
                alignment: Alignment.topCenter,
                child: ConfettiWidget(
                  confettiController: _confetti,
                  blastDirectionality: BlastDirectionality.explosive,
                  emissionFrequency: 0.06,
                  numberOfParticles: 14,
                  maxBlastForce: 22,
                  minBlastForce: 8,
                  gravity: 0.2,
                  colors: const [
                    Color(0xFFF48FB1),
                    Color(0xFF81D4FA),
                    Color(0xFFFFC107),
                    Color(0xFFCE93D8),
                    Color(0xFFC5E1A5),
                  ],
                ),
              ),
              ..._floatingConfettiSquares(),
            ],
          ],
        ),
      ),
    );
  }

  List<Widget> _floatingConfettiSquares() {
    const bits = [
      (0.12, 0.08, Color(0xFFE57373), 10.0),
      (0.78, 0.1, Color(0xFF64B5F6), 12.0),
      (0.22, 0.16, Color(0xFFFFD54F), 8.0),
      (0.85, 0.18, Color(0xFF81C784), 9.0),
      (0.08, 0.42, Color(0xFFBA68C8), 7.0),
      (0.9, 0.48, Color(0xFFFF8A65), 10.0),
    ];
    return [
      for (final b in bits)
        Positioned(
          left: MediaQuery.sizeOf(context).width * b.$1,
          top: MediaQuery.sizeOf(context).height * b.$2,
          child: Transform.rotate(
            angle: b.$1 * math.pi,
            child: Container(
              width: b.$4,
              height: b.$4,
              color: b.$3,
            ),
          ),
        ),
    ];
  }

  Widget _buildStepBody(bool dark) {
    final l10n = AppLocalizations.of(context);
    final placed = _solution
        .where((p) => _cells[p.$1][p.$2].mark == TutorialCellMark.cat)
        .length;
    return switch (_step) {
      _Step.colorRule => _InfoStep(
          top: TutorialBalloon(
            spans: [
              tutorialText('${l10n.wellDone}\n', size: 18),
              tutorialText(l10n.onlyOneCatPer),
              tutorialText(l10n.color, highlight: true),
              tutorialText('.'),
            ],
          ),
          board: TutorialBoard(cells: _cells, dimmed: false),
          bottom: TutorialPillButton(
            label: l10n.gotIt,
            onPressed: _leaveColorRule,
          ),
        ),
      _Step.doubleTap => _InfoStep(
          top: TutorialBalloon(
            spans: [
              tutorialText(l10n.doubleTap, highlight: true),
              tutorialText(l10n.toPlaceCat),
            ],
          ),
          board: TutorialBoard(
            cells: _cells,
            dimmed: true,
            handAt: (0, 2),
            showPulseAt: (0, 2),
            onDoubleTap: _onDoubleTap,
          ),
          bottom: Text(
            l10n.tryGlowingCell,
            style: AppFonts.style(
              color: Colors.white70,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      _Step.rowColumn => _InfoStep(
          top: TutorialBalloon(
            spans: [
              tutorialText(l10n.nice, highlight: true),
              tutorialText(l10n.catsCantSame),
              tutorialText(l10n.sameRowCol, highlight: true),
              tutorialText('.'),
            ],
          ),
          board: TutorialBoard(
            cells: _cells,
            dimmed: true,
            onTap: _onTap,
          ),
          bottom: TutorialBalloon(
            spans: [
              tutorialText(l10n.tapEmptyExclude),
            ],
          ),
        ),
      _Step.adjacent => _InfoStep(
          top: TutorialBalloon(
            spans: [
              tutorialText(l10n.noCatsCanBe),
              tutorialText(l10n.adjacent, highlight: true),
              tutorialText(l10n.toEachOther),
            ],
          ),
          board: TutorialBoard(
            cells: _cells,
            dimmed: true,
            onTap: _onTap,
          ),
          bottom: TutorialBalloon(
            spans: [
              tutorialText(l10n.tapGlowingExclude),
            ],
          ),
        ),
      _Step.placeLast => _InfoStep(
          top: TutorialBalloon(
            spans: [
              tutorialText(l10n.findThe),
              tutorialText(l10n.last, highlight: true),
              tutorialText('${l10n.catsExclaim}\n'),
              tutorialText(l10n.doubleTap, highlight: true, size: 16),
              tutorialText(l10n.toPlaceACat, size: 16),
            ],
          ),
          board: TutorialBoard(
            cells: _cells,
            dimmed: true,
            handAt: _nextEmptySolution(),
            showPulseAt: _nextEmptySolution(),
            onDoubleTap: _onDoubleTap,
          ),
          bottom: Text(
            l10n.catsPlaced(placed, _solution.length),
            style: AppFonts.style(
              color: Colors.white70,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      _Step.complete => _InfoStep(
          top: TutorialBalloon(
            spans: [
              tutorialText(l10n.excellentMastered, size: 18),
            ],
          ),
          board: TutorialBoard(cells: _cells, dimmed: false),
          bottom: TutorialPillButton(
            label: l10n.startGame,
            onPressed: () => _finish(startGame: true),
          ),
        ),
    };
  }
}

class _InfoStep extends StatelessWidget {
  const _InfoStep({
    required this.top,
    required this.board,
    required this.bottom,
  });

  final Widget top;
  final Widget board;
  final Widget bottom;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        top,
        const SizedBox(height: 20),
        Expanded(child: Center(child: board)),
        const SizedBox(height: 20),
        bottom,
        const SizedBox(height: 8),
      ],
    );
  }
}
