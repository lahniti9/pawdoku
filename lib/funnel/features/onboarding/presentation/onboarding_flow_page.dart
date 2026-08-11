import 'dart:async';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../../core/ads/ad_manager.dart';
import '../../../core/ads/widgets/adaptive_banner_ad.dart';
import '../../../core/l10n/l10n.dart';
import '../../../core/l10n/language_picker.dart';
import '../../../core/motion/app_motion.dart';
import '../../../core/storage/app_state.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/rbx_colors.dart';
import '../../../core/ux/app_feedback.dart';
import '../../../core/widgets/selectable_tile.dart';
import '../../../core/widgets/ui_kit.dart';
import '../data/onboarding_boosts.dart';
import '../data/onboarding_moments.dart';
import '../data/questionnaire.dart';
import 'onboarding_moment_step.dart';

/// Multi-step questionnaire + ad funnel (no paywall in Pawdoku).
///
/// Between questions, animated [OnboardingMoment] screens hold attention while
/// interstitials warm — never a frozen "Please wait…" CTA.
class OnboardingFlowPage extends StatefulWidget {
  const OnboardingFlowPage({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<OnboardingFlowPage> createState() => _OnboardingFlowPageState();
}

class _OnboardingFlowPageState extends State<OnboardingFlowPage> {
  final _answers = <String, String>{};

  /// -1 = language picker, 0..n-1 = questionnaire.
  int _index = -1;

  /// Celebration screen after selected questions.
  OnboardingBoost? _boost;

  /// Animated bridge between steps (replaces ad-break + wait freezes).
  OnboardingMoment? _moment;

  /// Continue on moment is enabled after [OnboardingMoment.minVisible].
  bool _momentReady = false;

  /// Index we leave when the current moment finishes (−1 = finish funnel).
  int? _momentFromIndex;

  Timer? _momentTimer;

  int get _questionCount => OnboardingQuestionnaire.questions.length;
  int get _boostCount => OnboardingQuestionnaire.questions
      .where((q) => OnboardingBoosts.afterQuestion(q.id) != null)
      .length;
  int get _momentCount => OnboardingMoments.bridgeCount;
  int get _totalSteps => _questionCount + 1 + _boostCount + _momentCount;

  int get _stepNumber {
    if (_index < 0) return 1;
    var n = _index + 2;
    for (var i = 0; i <= _index; i++) {
      final id = OnboardingQuestionnaire.questions[i].id;
      if (OnboardingBoosts.afterQuestion(id) != null) {
        if (i < _index || _boost != null) n++;
      }
      if (OnboardingMoments.afterIndex(i) != null) {
        if (i < _index || _moment != null) n++;
      }
      // Boost bridges count when we have left that boost into a moment.
      if (OnboardingBoosts.afterQuestion(id) != null &&
          _moment != null &&
          i == _momentFromIndex) {
        n++;
      }
    }
    return n.clamp(1, _totalSteps);
  }

  double get _progress => _stepNumber / _totalSteps;

  OnboardingQuestion get _q => OnboardingQuestionnaire.questions[_index];

  @override
  void dispose() {
    _momentTimer?.cancel();
    super.dispose();
  }

  Future<void> _selectLanguage(String code) async {
    await AppFeedback.selection(context);
    if (!mounted) return;
    await context.read<AppState>().setLanguage(code);
    if (!mounted) return;
    final ads = context.read<AdManager>();
    if (!ads.didShowColdStartAppOpen) {
      await ads.showInterstitialAtNaturalBreak(
        placement: 'onboarding_after_language',
        maxCooldownWait: const Duration(seconds: 3),
        fillWait: const Duration(milliseconds: 1200),
      );
      if (!mounted) return;
    }
    setState(() => _index = 0);
  }

  Future<void> _select(String optionKey) async {
    await AppFeedback.selection(context);
    if (!mounted) return;
    setState(() => _answers[_q.id] = optionKey);
  }

  void _openMoment(OnboardingMoment moment, {required int fromIndex}) {
    _momentTimer?.cancel();
    context.read<AdManager>().loadInterstitial();
    setState(() {
      _moment = moment;
      _boost = null;
      _momentFromIndex = fromIndex;
      _momentReady = false;
    });
    _momentTimer = Timer(moment.minVisible, () {
      if (!mounted || _moment?.id != moment.id) return;
      setState(() => _momentReady = true);
    });
  }

  Future<void> _next() async {
    if (_moment != null) {
      await _leaveMoment();
      return;
    }
    if (_boost != null) {
      await _leaveBoost();
      return;
    }

    if (_index < 0) {
      AppFeedback.snack(context, trRead(context, 'common.selectLanguage'));
      return;
    }

    if (!_answers.containsKey(_q.id)) {
      await AppFeedback.warning(context);
      if (!mounted) return;
      AppFeedback.snack(context, trRead(context, 'common.chooseOption'));
      return;
    }

    final leavingIndex = _index;
    final leavingId = _q.id;
    final boost = OnboardingBoosts.afterQuestion(leavingId);

    if (boost != null) {
      await AppFeedback.success(context);
      if (!mounted) return;
      setState(() => _boost = boost);
      return;
    }

    final moment = OnboardingMoments.afterIndex(leavingIndex);
    if (moment != null) {
      await AppFeedback.success(context);
      if (!mounted) return;
      _openMoment(moment, fromIndex: leavingIndex);
      return;
    }

    await _advanceQuestion(fromIndex: leavingIndex);
  }

  Future<void> _leaveBoost() async {
    final boostId = _boost?.afterQuestionId ?? 'boost';
    final fromIndex = _index;
    final bridge = OnboardingMoments.afterBoost(boostId);
    _openMoment(bridge, fromIndex: fromIndex);
  }

  Future<void> _leaveMoment() async {
    if (!_momentReady || _moment == null) return;
    final moment = _moment!;
    final from = _momentFromIndex ?? _index;
    final placement = moment.interstitialPlacement;

    _momentTimer?.cancel();
    setState(() {
      _moment = null;
      _momentReady = false;
      _momentFromIndex = null;
    });

    // Moment already covered cooldown time — only wait briefly for fill.
    if (placement != null) {
      await context.read<AdManager>().showInterstitialAtNaturalBreak(
        placement: placement,
        maxCooldownWait: const Duration(seconds: 1),
        fillWait: const Duration(milliseconds: 1000),
      );
      if (!mounted) return;
    }

    if (from >= _questionCount - 1) {
      await _finishQuestionnaire(showTransitionAd: false);
      return;
    }

    setState(() => _index = from + 1);
  }

  Future<void> _advanceQuestion({int? fromIndex}) async {
    final current = fromIndex ?? _index;
    if (current >= _questionCount - 1) {
      final moment = OnboardingMoments.afterIndex(current);
      if (moment != null) {
        _openMoment(moment, fromIndex: current);
        return;
      }
      await _finishQuestionnaire(showTransitionAd: true);
      return;
    }
    await AppFeedback.selection(context);
    if (!mounted) return;
    setState(() => _index = current + 1);
  }

  Future<void> _finishQuestionnaire({required bool showTransitionAd}) async {
    await AppFeedback.success(context);
    if (!mounted) return;
    final state = context.read<AppState>();
    await state.saveQuestionnaireAnswers(_answers);
    await state.completeOnboarding();
    if (!mounted) return;

    if (showTransitionAd) {
      await context.read<AdManager>().showInterstitialAtNaturalBreak(
        placement: 'onboarding_to_home',
        maxCooldownWait: const Duration(seconds: 3),
        fillWait: const Duration(milliseconds: 1200),
      );
      if (!mounted) return;
    }

    widget.onFinished();
  }

  void _back() {
    if (_moment != null || _boost != null) return;
    if (_index <= -1) return;
    AppFeedback.selection(context);
    setState(() => _index--);
  }

  bool get _questionHasAnswer =>
      _index >= 0 && _answers.containsKey(_q.id);

  String get _primaryCtaLabel {
    if (_moment != null) {
      return _momentReady
          ? tr(context, 'common.continue')
          : tr(context, 'common.continue');
    }
    if (_boost != null || _index < 0) {
      return tr(context, 'common.continue');
    }
    final isLast = _index == _questionCount - 1 &&
        OnboardingBoosts.afterQuestion(_q.id) == null;
    return isLast ? tr(context, 'common.finish') : tr(context, 'common.next');
  }

  bool get _ctaEnabled {
    final state = context.read<AppState>();
    if (!state.isLoaded) return false;
    if (_moment != null) return _momentReady;
    if (_boost != null || _index < 0) return true;
    return _questionHasAnswer;
  }

  String get _bannerPlacement {
    if (_moment != null) return 'onboarding_moment_${_moment!.id}';
    if (_boost != null) return 'onboarding_boost_${_boost!.afterQuestionId}';
    if (_index < 0) return 'onboarding_language';
    return 'onboarding_q$_index';
  }

  Future<void> _runPrimaryCta() async {
    if (!_ctaEnabled) return;
    if (_moment != null) {
      await _leaveMoment();
    } else if (_boost != null) {
      await _leaveBoost();
    } else if (_index < 0) {
      await _selectLanguage(context.read<AppState>().languageCode);
    } else if (_questionHasAnswer) {
      await _next();
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();
    final pending = !state.isLoaded;
    final ctaOn = !pending && _ctaEnabled;

    return Scaffold(
      backgroundColor: context.rbx.scaffoldBottom,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  if (_index > -1 && _boost == null && _moment == null)
                    IconButton(
                      onPressed: pending ? null : _back,
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        size: 18,
                      ),
                      color: context.rbx.textPrimary,
                    )
                  else
                    const SizedBox(width: 48),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(99),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: _progress),
                        duration: AppMotion.of(
                          context,
                          duration: AppMotion.normal,
                        ),
                        curve: AppMotion.curve(context),
                        builder: (context, value, _) {
                          return LinearProgressIndicator(
                            value: value,
                            minHeight: 6,
                            backgroundColor: context.rbx.accentDim,
                            color: AppColors.accent,
                          );
                        },
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    tr(
                      context,
                      'onboarding.progress',
                      params: {'n': '$_stepNumber', 'total': '$_totalSteps'},
                    ),
                    style: TextStyle(
                      color: context.rbx.textMuted,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              Expanded(
                child: AnimatedSwitcher(
                  duration: AppMotion.of(context, duration: AppMotion.normal),
                  switchInCurve: AppMotion.easeOut,
                  switchOutCurve: Curves.easeIn,
                  transitionBuilder: (child, animation) {
                    return FadeTransition(
                      opacity: animation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.04, 0),
                          end: Offset.zero,
                        ).animate(animation),
                        child: child,
                      ),
                    );
                  },
                  child: KeyedSubtree(
                    key: ValueKey(
                      _moment != null
                          ? 'moment_${_moment!.id}'
                          : _boost != null
                          ? 'boost_${_boost!.afterQuestionId}'
                          : 'step_$_index',
                    ),
                    child: _moment != null
                        ? OnboardingMomentStep(
                            moment: _moment!,
                            canContinue: _momentReady,
                          )
                        : _boost != null
                        ? _BoostStep(boost: _boost!)
                        : _index < 0
                        ? LanguagePicker(
                            selectedCode: state.languageCode,
                            title: tr(context, 'common.chooseLanguage'),
                            subtitle: tr(
                              context,
                              'common.chooseLanguageSub',
                            ),
                            onSelected: _selectLanguage,
                          )
                        : _QuestionStep(
                            question: _q,
                            selected: _answers[_q.id],
                            onSelect: _select,
                          ),
                  ),
                ),
              ),
              // Banner below the primary CTA with ≥16px gaps (AdMob accidental-click).
              NeonButton(
                label: _primaryCtaLabel,
                onPressed: ctaOn ? _runPrimaryCta : null,
                enabled: ctaOn,
              ),
              const SizedBox(height: 16),
              FunnelBannerAd(
                key: ValueKey(_bannerPlacement),
                placement: _bannerPlacement,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BoostStep extends StatelessWidget {
  const _BoostStep({required this.boost});

  final OnboardingBoost boost;

  @override
  Widget build(BuildContext context) {
    final colors = context.rbx;

    return ListView(
      physics: const BouncingScrollPhysics(),
      children: [
        const SizedBox(height: 8),
        Center(
          child: Container(
            width: 88,
            height: 88,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.16),
              shape: BoxShape.circle,
              border: Border.all(color: colors.borderAccent, width: 2),
            ),
            child: Icon(
              boost.heroIcon,
              size: 44,
              color: AppColors.accent,
            ),
          ),
        ),
        const SizedBox(height: 22),
        Text(
          boost.title,
          textAlign: TextAlign.center,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            height: 1.15,
            color: colors.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          boost.subtitle,
          textAlign: TextAlign.center,
          style: TextStyle(
            color: colors.textSecondary,
            fontSize: 15,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 28),
        ...boost.perks.map((perk) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Container(
              padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
              decoration: BoxDecoration(
                color: colors.cardElevated,
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.border),
              ),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: AppColors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      perk.icon,
                      color: AppColors.accent,
                      size: 22,
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          perk.title,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 15,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          perk.body,
                          style: TextStyle(
                            fontSize: 13,
                            height: 1.3,
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}

class _QuestionStep extends StatelessWidget {
  const _QuestionStep({
    required this.question,
    required this.selected,
    required this.onSelect,
  });

  final OnboardingQuestion question;
  final String? selected;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final q = question;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          q.title,
          style: TextStyle(
            fontSize: 26,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.4,
            height: 1.15,
            color: context.rbx.textPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Text(
          q.subtitle,
          style: TextStyle(
            color: context.rbx.textSecondary,
            fontSize: 15,
            height: 1.4,
          ),
        ),
        const SizedBox(height: 22),
        Expanded(
          child: ListView(
            physics: const BouncingScrollPhysics(),
            children: [
              ...q.options.entries.map((entry) {
                final isSelected = selected == entry.key;
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: SelectableTile(
                    selected: isSelected,
                    onTap: () => onSelect(entry.key),
                    child: Text(
                      entry.value,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 15,
                        color: isSelected
                            ? AppColors.accent
                            : context.rbx.textPrimary,
                      ),
                    ),
                  ),
                );
              }),
            ],
          ),
        ),
      ],
    );
  }
}

