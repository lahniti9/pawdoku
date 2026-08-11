import 'package:flutter/material.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:provider/provider.dart';

import '../../core/ads/ad_manager.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/link_launcher.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../core/utils/haptics.dart';
import '../../l10n/app_localizations.dart';
import '../providers/game_controller.dart';
import '../widgets/ads/banner_ad_widget.dart';
import '../widgets/circular_icon_button.dart';
import '../widgets/effects/animation_host.dart';
import 'beginner_tutorial_screen.dart';
import 'language_picker_screen.dart';
import 'privacy_policy_screen.dart';
import 'stats_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _versionLabel = '';

  @override
  void initState() {
    super.initState();
    PackageInfo.fromPlatform().then((info) {
      if (!mounted) return;
      setState(() {
        _versionLabel = 'v${info.version}+${info.buildNumber}';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final game = context.watch<GameController>();
    final settings = game.settings;
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: Row(
                children: [
                  CircularIconButton(
                    icon: AdaptiveIcons.back,
                    onPressed: () async {
                      await AdManager.instance.showInterstitialIfAvailable(
                        reason: 'leave_settings',
                      );
                      if (context.mounted) Navigator.pop(context);
                    },
                    tooltip: l10n.back,
                  ),
                  Expanded(
                    child: Text(
                      l10n.settings,
                      textAlign: TextAlign.center,
                      style: AppFonts.style(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                        color: AppColors.textPrimary,
                        letterSpacing: -0.3,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.minTap),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.sectionGap),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                children: [
                  _SettingsCard(
                    children: [
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.muteAll,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n.muteAllSubtitle,
                          style: AppFonts.style(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: settings.muted,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          game.updateSettings(settings.copyWith(muted: v));
                          if (!v) game.audio.button();
                        },
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.musicLabel,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n.musicSubtitle,
                          style: AppFonts.style(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: settings.musicEnabled,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          game.audio.button();
                          game.updateSettings(
                            settings.copyWith(musicEnabled: v),
                          );
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Row(
                          children: [
                            Icon(
                              AdaptiveIcons.volumeDown,
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.8),
                            ),
                            Expanded(
                              child: Slider(
                                value: settings.musicVolume,
                                onChanged: settings.musicEnabled &&
                                        !settings.muted
                                    ? (v) => game.updateSettings(
                                          settings.copyWith(musicVolume: v),
                                        )
                                    : null,
                                activeColor: AppColors.accent,
                              ),
                            ),
                            Icon(
                              AdaptiveIcons.volumeUp,
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.8),
                            ),
                          ],
                        ),
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.soundEffects,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n.sfxSubtitle,
                          style: AppFonts.style(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: settings.sfxEnabled,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          final next = settings.copyWith(sfxEnabled: v);
                          game.updateSettings(next);
                          if (v) game.audio.button();
                        },
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
                        child: Row(
                          children: [
                            Icon(
                              AdaptiveIcons.volumeDown,
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.8),
                            ),
                            Expanded(
                              child: Slider(
                                value: settings.sfxVolume,
                                onChanged: settings.sfxEnabled && !settings.muted
                                    ? (v) {
                                        game.updateSettings(
                                          settings.copyWith(sfxVolume: v),
                                        );
                                      }
                                    : null,
                                activeColor: AppColors.accent,
                                onChangeEnd: (_) => game.audio.button(),
                              ),
                            ),
                            Icon(
                              AdaptiveIcons.volumeUp,
                              color: AppColors.textSecondary
                                  .withValues(alpha: 0.8),
                            ),
                          ],
                        ),
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.hapticsLabel,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n.hapticsSubtitle,
                          style: AppFonts.style(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: settings.hapticsEnabled,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          game.audio.button();
                          game.updateSettings(
                            settings.copyWith(hapticsEnabled: v),
                          );
                        },
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.highlightRules,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n.highlightRulesSubtitle,
                          style: AppFonts.style(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: settings.highlightRules,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          game.audio.button();
                          game.updateSettings(
                            settings.copyWith(highlightRules: v),
                          );
                        },
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.confirmLeave,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        value: settings.confirmExit,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          game.audio.button();
                          game.updateSettings(
                            settings.copyWith(confirmExit: v),
                          );
                        },
                      ),
                      SwitchListTile.adaptive(
                        title: Text(
                          l10n.streakReminders,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        subtitle: Text(
                          l10n.streakRemindersSubtitle,
                          style: AppFonts.style(
                            fontSize: 13,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        value: settings.streakRemindersEnabled,
                        activeThumbColor: AppColors.accent,
                        onChanged: (v) {
                          AppHaptics.selection();
                          game.audio.button();
                          game.setStreakReminders(
                            v,
                            title: l10n.streakNotifTitle,
                            body: l10n.streakNotifBody,
                            channelName: l10n.streakNotifChannel,
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _SettingsCard(
                    children: [
                      if (game.gameCenterAvailable) ...[
                        ListTile(
                          leading: Icon(
                            AdaptiveIcons.leaderboard,
                            color: AppColors.textSecondary,
                          ),
                          title: Text(
                            l10n.gameCenterLeaderboards,
                            style: AppFonts.style(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          subtitle: Text(
                            l10n.gameCenterSubtitle,
                            style: AppFonts.style(
                              fontSize: 13,
                              color: AppColors.textSecondary,
                            ),
                          ),
                          trailing: Icon(
                            AdaptiveIcons.chevronForward,
                            color: AppColors.textSecondary,
                          ),
                          onTap: () {
                            AppHaptics.selection();
                            game.audio.button();
                            game.showGameCenterLeaderboards();
                          },
                        ),
                        ListTile(
                          leading: Icon(
                            AdaptiveIcons.trophy,
                            color: AppColors.textSecondary,
                          ),
                          title: Text(
                            l10n.gameCenterAchievements,
                            style: AppFonts.style(
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          trailing: Icon(
                            AdaptiveIcons.chevronForward,
                            color: AppColors.textSecondary,
                          ),
                          onTap: () {
                            AppHaptics.selection();
                            game.audio.button();
                            game.showGameCenterAchievements();
                          },
                        ),
                      ],
                      ListTile(
                        title: Text(
                          l10n.statistics,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        trailing: Icon(
                          AdaptiveIcons.chevronForward,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          AppHaptics.selection();
                          game.audio.button();
                          Navigator.of(context).push(
                            FadeSlidePageRoute(page: const StatsScreen()),
                          );
                        },
                      ),
                      ListTile(
                        title: Text(
                          l10n.language,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        trailing: Icon(
                          AdaptiveIcons.chevronForward,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          AppHaptics.selection();
                          game.audio.button();
                          Navigator.of(context).push(
                            FadeSlidePageRoute(
                              page: const LanguagePickerScreen(
                                isOnboarding: false,
                              ),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        title: Text(
                          l10n.howToPlay,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        trailing: Icon(
                          AdaptiveIcons.chevronForward,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          AppHaptics.selection();
                          _showHowToPlay(context);
                        },
                      ),
                      ListTile(
                        title: Text(
                          l10n.privacyPolicy,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        trailing: Icon(
                          AdaptiveIcons.chevronForward,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          AppHaptics.selection();
                          game.audio.button();
                          Navigator.of(context).push(
                            FadeSlidePageRoute(
                              page: const PrivacyPolicyScreen(),
                            ),
                          );
                        },
                      ),
                      ListTile(
                        title: Text(
                          l10n.contactSupport,
                          style: AppFonts.style(
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimary,
                          ),
                        ),
                        trailing: Icon(
                          AdaptiveIcons.mail,
                          color: AppColors.textSecondary,
                        ),
                        onTap: () {
                          AppHaptics.selection();
                          game.audio.button();
                          LinkLauncher.emailSupport(
                            AppConstants.supportEmail,
                            subject: '${l10n.appName} ${l10n.support}',
                          );
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.xxl),
                  Text(
                    '${l10n.appName} · ${l10n.appTagline}',
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _versionLabel.isEmpty
                        ? l10n.offlinePack
                        : '$_versionLabel · ${l10n.offlinePack}',
                    textAlign: TextAlign.center,
                    style: AppFonts.style(
                      fontSize: 12,
                      color: AppColors.textSecondary.withValues(alpha: 0.8),
                    ),
                  ),
                ],
              ),
            ),
            const BannerAdWidget(),
          ],
        ),
      ),
    );
  }

  void _showHowToPlay(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final rules = [l10n.ruleColor, l10n.ruleRowCol, l10n.ruleTouch];
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.surface,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: AppColors.borderSoft,
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  l10n.howToPlay,
                  style: AppFonts.style(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                ...rules.map(
                  (r) => Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          AdaptiveIcons.paw,
                          size: 18,
                          color: AppColors.accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            r,
                            style: AppFonts.style(
                              fontSize: 15,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textPrimary,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  l10n.howToPlayBody,
                  style: AppFonts.style(
                    fontSize: 14,
                    height: 1.4,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton(
                    onPressed: () {
                      Navigator.pop(ctx);
                      Navigator.of(context).push(
                        FadeSlidePageRoute(
                          page: const BeginnerTutorialScreen(),
                        ),
                      );
                    },
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.accent,
                      side: const BorderSide(color: AppColors.borderSoft),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(28),
                      ),
                      textStyle: AppFonts.style(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    child: Text(l10n.replayTutorial),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _SettingsCard extends StatelessWidget {
  const _SettingsCard({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceMuted,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(children: children),
    );
  }
}
