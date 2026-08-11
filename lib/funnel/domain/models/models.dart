enum ConversionKind {
  usdToRbx,
  rbxToUsd,
  rbxToDevEx,
  eurToRbx,
  gbpToRbx,
}

class ConversionRecord {
  const ConversionRecord({
    required this.id,
    required this.kind,
    required this.input,
    required this.output,
    required this.createdAt,
    this.label,
  });

  final String id;
  final ConversionKind kind;
  final double input;
  final double output;
  final DateTime createdAt;
  final String? label;

  Map<String, dynamic> toJson() => {
        'id': id,
        'kind': kind.name,
        'input': input,
        'output': output,
        'createdAt': createdAt.toIso8601String(),
        'label': label,
      };

  factory ConversionRecord.fromJson(Map<String, dynamic> json) {
    return ConversionRecord(
      id: json['id'] as String,
      kind: ConversionKind.values.firstWhere(
        (e) => e.name == json['kind'],
        orElse: () => ConversionKind.usdToRbx,
      ),
      input: (json['input'] as num).toDouble(),
      output: (json['output'] as num).toDouble(),
      createdAt: DateTime.parse(json['createdAt'] as String),
      label: json['label'] as String?,
    );
  }

  String get kindLabel => switch (kind) {
        ConversionKind.usdToRbx => 'USD → RBX',
        ConversionKind.rbxToUsd => 'RBX → USD',
        ConversionKind.rbxToDevEx => 'RBX → DevEx \$',
        ConversionKind.eurToRbx => 'EUR → RBX',
        ConversionKind.gbpToRbx => 'GBP → RBX',
      };
}

class AchievementDef {
  const AchievementDef({
    required this.id,
    required this.title,
    required this.requirement,
  });

  final String id;
  final String title;
  final String requirement;
}

abstract final class AchievementCatalog {
  static const List<AchievementDef> all = [
    AchievementDef(id: 'points_master', title: 'Points Master', requirement: '5,000 RBX'),
    AchievementDef(id: 'trivia_ninja', title: 'Trivia Ninja', requirement: '30 correct'),
    AchievementDef(id: 'wheel_veteran', title: 'Wheel Veteran', requirement: '5 spins'),
    AchievementDef(id: 'streak_7', title: '7-Day Streak', requirement: '7-Day Streak'),
    AchievementDef(id: 'history_buff', title: 'History Buff', requirement: '10 saves'),
    AchievementDef(id: 'daily_champion', title: 'Daily Champion', requirement: 'all challenges'),
    AchievementDef(id: 'synced_device', title: 'Synced Device', requirement: 'Synced Device'),
  ];
}

class FavoriteShortcut {
  const FavoriteShortcut({
    required this.id,
    required this.label,
    required this.icon,
    required this.route,
  });

  final String id;
  final String label;
  final String icon;
  final String route;
}

abstract final class DefaultFavorites {
  static const List<FavoriteShortcut> all = [
    FavoriteShortcut(id: 'usd_rbx', label: 'USD to RBX', icon: 'money', route: '/calc/usd-to-rbx'),
    FavoriteShortcut(id: 'rbx_usd', label: 'RBX to USD', icon: 'sync', route: '/calc/rbx-to-usd'),
    FavoriteShortcut(id: 'rbx_devex', label: 'RBX to DevEx \$', icon: 'wallet', route: '/calc/rbx-to-devex'),
    FavoriteShortcut(id: 'eur_rbx', label: 'EUR to RBX', icon: 'euro', route: '/calc/eur-to-rbx'),
    FavoriteShortcut(id: 'gbp_rbx', label: 'GBP to RBX', icon: 'pound', route: '/calc/gbp-to-rbx'),
    FavoriteShortcut(id: 'budget', label: 'Budget Planner', icon: 'piggy', route: '/plan/budget'),
    FavoriteShortcut(id: 'bundles', label: 'Bundle Compare', icon: 'bolt', route: '/plan/bundle-compare'),
    FavoriteShortcut(id: 'compare', label: 'Quick Compare', icon: 'compare', route: '/plan/quick-compare'),
    FavoriteShortcut(id: 'insights', label: 'Rate Insights', icon: 'insights', route: '/plan/rate-insights'),
  ];

  static const List<String> defaultIds = [
    'usd_rbx',
    'rbx_usd',
    'budget',
    'bundles',
    'compare',
  ];

  static FavoriteShortcut? byId(String id) {
    for (final f in all) {
      if (f.id == id) return f;
    }
    return null;
  }

  static String? idForKind(ConversionKind kind) => switch (kind) {
        ConversionKind.usdToRbx => 'usd_rbx',
        ConversionKind.rbxToUsd => 'rbx_usd',
        ConversionKind.rbxToDevEx => 'rbx_devex',
        ConversionKind.eurToRbx => 'eur_rbx',
        ConversionKind.gbpToRbx => 'gbp_rbx',
      };
}
