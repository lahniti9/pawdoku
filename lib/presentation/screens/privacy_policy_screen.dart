import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_fonts.dart';
import '../../core/theme/app_motion.dart';
import '../../core/utils/adaptive_icons.dart';
import '../../l10n/app_localizations.dart';
import '../widgets/circular_icon_button.dart';

/// Offline privacy policy — no external URL required for App Store review.
class PrivacyPolicyScreen extends StatelessWidget {
  const PrivacyPolicyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(
                AppSpacing.lg,
                AppSpacing.sm,
                AppSpacing.lg,
                0,
              ),
              child: Row(
                children: [
                  CircularIconButton(
                    icon: AdaptiveIcons.back,
                    onPressed: () => Navigator.pop(context),
                    tooltip: l10n.back,
                  ),
                  Expanded(
                    child: Text(
                      l10n.privacyPolicy,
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 20, 24, 32),
                child: Text(
                  l10n.privacyPolicyBody,
                  style: AppFonts.style(
                    fontSize: 15,
                    height: 1.45,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
