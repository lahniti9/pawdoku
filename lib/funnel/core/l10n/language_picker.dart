import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/rbx_colors.dart';
import '../ux/app_feedback.dart';
import '../widgets/fade_slide_in.dart';
import '../widgets/selectable_tile.dart';
import 'app_languages.dart';

/// Full-screen / embedded language list used in onboarding and settings.
class LanguagePicker extends StatelessWidget {
  const LanguagePicker({
    super.key,
    required this.selectedCode,
    required this.onSelected,
    this.title,
    this.subtitle,
    this.compact = false,
  });

  final String selectedCode;
  final ValueChanged<String> onSelected;
  final String? title;
  final String? subtitle;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (title != null) ...[
          Text(
            title!,
            style: TextStyle(
              fontSize: compact ? 22 : 28,
              fontWeight: FontWeight.w800,
              letterSpacing: -0.4,
              height: 1.15,
              color: context.rbx.textPrimary,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 10),
            Text(
              subtitle!,
              style: TextStyle(
                color: context.rbx.textSecondary,
                fontSize: 15,
                height: 1.4,
              ),
            ),
          ],
          SizedBox(height: compact ? 16 : 24),
        ],
        Expanded(
          child: ListView.separated(
            physics: const BouncingScrollPhysics(),
            itemCount: AppLanguages.all.length,
            separatorBuilder: (_, _) => const SizedBox(height: 8),
            itemBuilder: (context, i) {
              final lang = AppLanguages.all[i];
              final selected = selectedCode == lang.code ||
                  (selectedCode.startsWith('pt') && lang.code == 'pt');
              final flag = lang.flag.isEmpty ? '🌐' : lang.flag;
              return StaggeredItem(
                index: i,
                stepMs: 30,
                child: SelectableTile(
                  selected: selected,
                  onTap: () => onSelected(lang.code),
                  child: Row(
                    children: [
                      Text(flag, style: const TextStyle(fontSize: 26)),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              lang.nativeName,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: selected
                                    ? AppColors.accent
                                    : context.rbx.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              lang.englishName,
                              style: TextStyle(
                                color: context.rbx.textMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

Future<void> showLanguagePickerSheet(
  BuildContext context, {
  required String selectedCode,
  required ValueChanged<String> onSelected,
  required String title,
  required String subtitle,
}) {
  AppFeedback.selection(context);
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    backgroundColor: context.rbx.cardSolid,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
    ),
    builder: (ctx) {
      return SafeArea(
        child: SizedBox(
          height: MediaQuery.sizeOf(ctx).height * 0.72,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: LanguagePicker(
              selectedCode: selectedCode,
              title: title,
              subtitle: subtitle,
              compact: true,
              onSelected: (code) {
                AppFeedback.selection(ctx);
                onSelected(code);
                Navigator.pop(ctx);
              },
            ),
          ),
        ),
      );
    },
  );
}
