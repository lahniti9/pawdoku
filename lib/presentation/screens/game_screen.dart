import 'dart:async';
import 'dart:io';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/constants/app_constants.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/utils/haptics.dart';
import '../../domain/models/game_models.dart';
import '../../domain/models/puzzle.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/cat_face_icon.dart';
import '../widgets/effects/board_fx.dart';
import '../widgets/game_chrome.dart';
import '../widgets/lose_celebration.dart';
import '../widgets/pause_sheet.dart';
import '../widgets/puzzle_grid.dart';
import '../widgets/tutorial_hand.dart';
import '../widgets/win_celebration.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key, required this.level});

  final int level;

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  bool _resultDialogShown = false;
  final GlobalKey _gridKey = GlobalKey();
  double _boardSide = 320;

  @override
  void initState() {
    super.initState();
    AdManager.instance.setGameplayActive(true);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final game = context.read<GameController>();
      final l10n = AppLocalizations.of(context);
      game.startLevel(
        widget.level,
        levelMessage: l10n.levelStartMessage(widget.level),
        tutorialMessage: l10n.findTheCats,
      );
    });
  }

  @override
  void dispose() {
    AdManager.instance.setGameplayActive(false);
    super.dispose();
  }

  void _measureBoard() {
    final box = _gridKey.currentContext?.findRenderObject() as RenderBox?;
    if (box == null || !box.hasSize) return;
    final side = box.size.shortestSide;
    if ((side - _boardSide).abs() > 1) {
      setState(() => _boardSide = side);
    }
  }

  Future<void> _openPause(GameController game) async {
    if (game.board?.status != GameStatus.playing &&
        game.board?.status != GameStatus.paused) {
      return;
    }
    await game.pauseGame();
    if (!mounted) return;
    await showPauseSheet(
      context,
      onHome: () {
        unawaited(_leaveToHome(game));
      },
    );
  }

  /// Pop the game route first, then show an interstitial on the destination.
  /// Showing the ad before pop left a black frame (opaque fade + fullscreen ad).
  Future<void> _leaveToHome(GameController game) async {
    await game.flushSession();
    if (!mounted) return;
    Navigator.of(context).pop();
    await AdManager.instance.showInterstitialIfAvailable(reason: 'pause_home');
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final board = game.board;
    final l10n = AppLocalizations.of(context);

    if (game.awaitingResultDialog && !_resultDialogShown && board != null) {
      _resultDialogShown = true;
      final won = board.status == GameStatus.won;
      final elapsed = board.elapsed;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        game.acknowledgeResultDialog();
        _showResult(won, elapsed);
      });
    }

    WidgetsBinding.instance.addPostFrameCallback((_) => _measureBoard());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: MediaQuery.textScalerOf(context).clamp(
            minScaleFactor: 0.9,
            maxScaleFactor: 1.2,
          ),
        ),
        child: SafeArea(
        child: Stack(
          children: [
            Column(
              children: [
                const SizedBox(height: 6),
                GameHeader(
                  level: game.level,
                  score: game.score,
                  elapsedListenable: game.elapsedSeconds,
                  onBack: () => _handleBack(context, game),
                  onPause: () => _openPause(game),
                ),
                const SizedBox(height: 12),
                if (board == null)
                  const Expanded(
                    child: Center(
                      child: CatFaceIcon(size: 120, glow: true, animated: true),
                    ),
                  )
                else ...[
                  StatusPills(
                    placed: board.placedCats,
                    total: board.puzzle.catCount,
                    hearts: board.hearts,
                    maxHearts: AppConstants.maxHearts,
                  ),
                  const SizedBox(height: 12),
                  RuleCards(
                    rules: [l10n.ruleColor, l10n.ruleRowCol, l10n.ruleTouch],
                    activeIndex: game.settings.highlightRules
                        ? board.highlightedRule
                        : -1,
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: AbsorbPointer(
                        absorbing: board.status == GameStatus.paused,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            KeyedSubtree(
                              key: _gridKey,
                              child: PuzzleGrid(
                                board: board,
                                glowCell: game.glowCell,
                                mistakeCell: board.lastMistake,
                                hintCell:
                                    game.showTutorial && game.tutorialStep == 0
                                        ? _firstEmptySolution(board)
                                        : null,
                                pulseCell: game.showTutorial
                                    ? _firstEmptySolution(board)
                                    : null,
                                onTap: game.onTileTap,
                                onDoubleTap: game.onTileDoubleTap,
                              ),
                            ),
                            BoardFxOverlay(
                              event: game.boardFx,
                              gridSize: board.puzzle.size,
                              boardSide: _boardSide,
                            ),
                            if (game.showTutorial)
                              TutorialCoach(
                                step: game.tutorialStep,
                                onSkip: game.dismissTutorial,
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  GameActionBar(
                    undosLeft: game.undosLeft,
                    hintsLeft: game.hintsLeft,
                    onUndo: board.status == GameStatus.playing
                        ? () {
                            if (game.undosLeft > 0) {
                              game.undo();
                            } else {
                              unawaited(_offerRewardedUndo());
                            }
                          }
                        : null,
                    onHint: board.status == GameStatus.playing
                        ? () {
                            if (game.hintsLeft > 0) {
                              game.useHint();
                            } else {
                              unawaited(_offerRewardedHint());
                            }
                          }
                        : null,
                  ),
                  const SizedBox(height: 6),
                ],
              ],
            ),
            if (board?.status == GameStatus.paused)
              Positioned.fill(
                child: IgnorePointer(
                  child: ColoredBox(
                    color: Colors.black.withValues(alpha: 0.18),
                    child: Center(
                      child: Text(
                        l10n.paused,
                        style: AppFonts.style(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          shadows: const [
                            Shadow(blurRadius: 8, color: Colors.black45),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
      ),
    );
  }

  CellPos? _firstEmptySolution(BoardState board) {
    for (final pos in board.puzzle.solutionPositions) {
      if (board.markAt(pos.row, pos.col) != CellMark.cat) return pos;
    }
    return null;
  }

  Future<void> _handleBack(BuildContext context, GameController game) async {
    final board = game.board;
    if (board != null &&
        (board.status == GameStatus.playing ||
            board.status == GameStatus.paused) &&
        game.settings.confirmExit &&
        board.placedCats > board.puzzle.prefilled.length) {
      final l10n = AppLocalizations.of(context);
      final bool? leave;
      if (Platform.isIOS) {
        leave = await showCupertinoDialog<bool>(
          context: context,
          builder: (ctx) => CupertinoAlertDialog(
            title: Text(l10n.leavePuzzle),
            content: Text(l10n.leaveProgress),
            actions: [
              CupertinoDialogAction(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.stay),
              ),
              CupertinoDialogAction(
                isDestructiveAction: true,
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.leave),
              ),
            ],
          ),
        );
      } else {
        leave = await showDialog<bool>(
          context: context,
          builder: (ctx) => AlertDialog(
            title: Text(l10n.leavePuzzle),
            content: Text(l10n.leaveProgress),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx, false),
                child: Text(l10n.stay),
              ),
              TextButton(
                onPressed: () => Navigator.pop(ctx, true),
                child: Text(l10n.leave),
              ),
            ],
          ),
        );
      }
      if (leave != true || !context.mounted) return;
    }
    await game.flushSession();
    if (!context.mounted) return;
    Navigator.of(context).pop();
    await AdManager.instance.showInterstitialIfAvailable(reason: 'leave_game');
  }

  void _showResult(bool won, Duration elapsed) {
    final game = context.read<GameController>();
    AppHaptics.light();
    if (won) {
      final result = game.lastResult;
      final perfect =
          result?.perfect ?? game.board?.hearts == AppConstants.maxHearts;
      final hasNext = game.level < game.totalLevels;
      showGeneralDialog<void>(
        context: context,
        barrierDismissible: false,
        barrierColor: Colors.transparent,
        pageBuilder: (ctx, animation, secondary) {
          return WinCelebrationOverlay(
            level: game.level,
            perfect: perfect,
            result: result,
            nextLevel: hasNext ? game.level + 1 : null,
            onPrimary: () {
              AppHaptics.selection();
              unawaited(_leaveResult(ctx, () async {
                if (hasNext) {
                  await game.nextLevel();
                } else if (mounted) {
                  Navigator.of(context).pop();
                }
              }, leavingRoute: !hasNext));
            },
            onReplay: () {
              AppHaptics.selection();
              unawaited(_leaveResult(ctx, () => game.restartLevel()));
            },
            onHome: () {
              AppHaptics.selection();
              unawaited(_leaveResult(ctx, () {
                if (mounted) Navigator.of(context).pop();
              }, leavingRoute: true));
            },
          );
        },
        transitionBuilder: (ctx, animation, secondary, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
        transitionDuration: const Duration(milliseconds: 380),
      );
      return;
    }

    showGeneralDialog<void>(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.transparent,
      pageBuilder: (ctx, animation, secondary) {
        return LoseCelebrationOverlay(
          level: game.level,
          score: game.score,
          onRetry: () {
            AppHaptics.selection();
            unawaited(_leaveResult(ctx, () => game.restartLevel()));
          },
          onHome: () {
            AppHaptics.selection();
            unawaited(_leaveResult(ctx, () {
              if (mounted) Navigator.of(context).pop();
            }, leavingRoute: true));
          },
        );
      },
      transitionBuilder: (ctx, animation, secondary, child) {
        final curved = CurvedAnimation(
          parent: animation,
          curve: Curves.easeOutCubic,
        );
        return FadeTransition(
          opacity: curved,
          child: SlideTransition(
            position: Tween<Offset>(
              begin: const Offset(0, 0.04),
              end: Offset.zero,
            ).animate(curved),
            child: child,
          ),
        );
      },
      transitionDuration: const Duration(milliseconds: 380),
    );
  }

  /// Natural break after a result dialog.
  ///
  /// When [leavingRoute] is true, pop/navigate first so the fade does not
  /// paint black under an opaque route, then show the interstitial.
  Future<void> _leaveResult(
    BuildContext dialogContext,
    FutureOr<void> Function() action, {
    bool leavingRoute = false,
  }) async {
    if (dialogContext.mounted) {
      Navigator.pop(dialogContext);
    }
    _resultDialogShown = false;
    if (!mounted) return;

    if (leavingRoute) {
      await action();
      await AdManager.instance.showInterstitialIfAvailable(
        reason: 'level_result',
      );
      return;
    }

    await AdManager.instance.showInterstitialIfAvailable(reason: 'level_result');
    if (!mounted) return;
    await action();
  }

  Future<void> _offerRewardedHint() async {
    final l10n = AppLocalizations.of(context);
    final game = context.read<GameController>();

    if (!AdManager.instance.isRewardedReady) {
      AdManager.instance.loadRewarded();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adNotReady)),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.watchAdForHintTitle),
        content: Text(l10n.watchAdForHintBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.watchAd),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final earned = await AdManager.instance.showRewarded(
      onUserEarnedReward: (_) => game.grantExtraHint(),
    );
    if (!mounted) return;
    if (earned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.extraHintGranted)),
      );
    }
  }

  Future<void> _offerRewardedUndo() async {
    final l10n = AppLocalizations.of(context);
    final game = context.read<GameController>();

    if (!AdManager.instance.isRewardedReady) {
      AdManager.instance.loadRewarded();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.adNotReady)),
      );
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.watchAdForUndoTitle),
        content: Text(l10n.watchAdForUndoBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: Text(l10n.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: Text(l10n.watchAd),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final earned = await AdManager.instance.showRewarded(
      onUserEarnedReward: (_) => game.grantExtraUndo(),
    );
    if (!mounted) return;
    if (earned) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.extraUndoGranted)),
      );
    }
  }
}

/// Lightweight tutorial overlay messaging.
class TutorialCoach extends StatelessWidget {
  const TutorialCoach({
    super.key,
    required this.step,
    required this.onSkip,
  });

  final int step;
  final VoidCallback onSkip;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final messages = [
      l10n.coachDoubleTap,
      l10n.coachMarkX,
      l10n.coachNoTouch,
    ];
    final msg = messages[step.clamp(0, messages.length - 1)];

    return Positioned(
      bottom: 8,
      left: 8,
      right: 8,
      child: Material(
        color: Colors.transparent,
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 12, 8, 12),
          decoration: BoxDecoration(
            color: AppColors.surface.withValues(alpha: 0.96),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.08),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              const TutorialHand(size: 40),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  msg,
                  style: AppFonts.style(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
              TextButton(onPressed: onSkip, child: Text(l10n.skip)),
            ],
          ),
        ),
      ),
    );
  }
}
