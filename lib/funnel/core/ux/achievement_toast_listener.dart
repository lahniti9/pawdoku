import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../storage/app_state.dart';
import 'app_feedback.dart';

/// Listens for newly unlocked achievements and shows a snackbar toast.
class AchievementToastListener extends StatefulWidget {
  const AchievementToastListener({super.key, required this.child});

  final Widget child;

  @override
  State<AchievementToastListener> createState() =>
      _AchievementToastListenerState();
}

class _AchievementToastListenerState extends State<AchievementToastListener> {
  AppState? _state;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final state = context.read<AppState>();
    if (!identical(_state, state)) {
      _state?.removeListener(_onState);
      _state = state;
      _state!.addListener(_onState);
    }
  }

  void _onState() {
    final state = _state;
    if (state == null || state.recentlyUnlockedTitles.isEmpty) return;
    final titles = state.consumeRecentAchievements();
    if (titles.isEmpty) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      AppFeedback.success(context);
      AppFeedback.snack(
        context,
        titles.length == 1
            ? 'Achievement unlocked: ${titles.first}'
            : 'Unlocked ${titles.length} achievements!',
        duration: const Duration(seconds: 3),
      );
    });
  }

  @override
  void dispose() {
    _state?.removeListener(_onState);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
