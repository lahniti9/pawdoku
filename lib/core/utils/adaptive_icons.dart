import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// SF Symbol–aligned Cupertino icons on Apple platforms; Material elsewhere.
abstract final class AdaptiveIcons {
  static bool get _apple =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.iOS ||
          defaultTargetPlatform == TargetPlatform.macOS);

  static IconData get back =>
      _apple ? CupertinoIcons.back : Icons.arrow_back_ios_new_rounded;

  static IconData get settings =>
      _apple ? CupertinoIcons.settings : Icons.settings_rounded;

  static IconData get chart =>
      _apple ? CupertinoIcons.chart_bar : Icons.bar_chart_rounded;

  static IconData get pause =>
      _apple ? CupertinoIcons.pause_fill : Icons.pause_rounded;

  static IconData get lock =>
      _apple ? CupertinoIcons.lock_fill : Icons.lock_rounded;

  static IconData get checkCircle =>
      _apple ? CupertinoIcons.check_mark_circled_solid : Icons.check_circle_rounded;

  static IconData get share =>
      _apple ? CupertinoIcons.share : Icons.ios_share_rounded;

  static IconData get mail =>
      _apple ? CupertinoIcons.mail : Icons.mail_outline_rounded;

  static IconData get chevronForward =>
      _apple ? CupertinoIcons.chevron_forward : Icons.chevron_right_rounded;

  static IconData get trophy =>
      _apple ? CupertinoIcons.rosette : Icons.emoji_events_rounded;

  static IconData get leaderboard =>
      _apple ? CupertinoIcons.list_number : Icons.leaderboard_rounded;

  static IconData get volumeDown =>
      _apple ? CupertinoIcons.volume_down : Icons.volume_down_rounded;

  static IconData get volumeUp =>
      _apple ? CupertinoIcons.volume_up : Icons.volume_up_rounded;

  static IconData get check =>
      _apple ? CupertinoIcons.check_mark : Icons.check_rounded;

  static IconData get lockOutline =>
      _apple ? CupertinoIcons.lock : Icons.lock_outline_rounded;

  static IconData get paw => _apple ? CupertinoIcons.paw : Icons.pets_rounded;

  static IconData get play =>
      _apple ? CupertinoIcons.play_fill : Icons.play_arrow_rounded;

  static IconData get star =>
      _apple ? CupertinoIcons.star_fill : Icons.star_rounded;

  static IconData get heart =>
      _apple ? CupertinoIcons.heart_fill : Icons.favorite_rounded;

  static IconData get timer =>
      _apple ? CupertinoIcons.timer : Icons.timer_outlined;

  static IconData get flame =>
      _apple ? CupertinoIcons.flame_fill : Icons.local_fire_department_rounded;

  static IconData get sparkles =>
      _apple ? CupertinoIcons.sparkles : Icons.auto_awesome_rounded;
}
