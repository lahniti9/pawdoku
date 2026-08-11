/// App-wide constants, rates, and feature copy.
abstract final class AppConstants {
  static const String appName = 'Pawdoku';
  static const String appFullName = 'Pawdoku: Cat Logic Puzzle';
  static const String version = '1.0.0';
  static const String supportEmail = 'lhnitismail@gmail.com';

  /// Illustrative consumer web purchase rate (RBX per USD).
  static const double consumerRbxPerUsd = 80.0;

  /// Inverse of consumer rate: USD per 1 RBX.
  static const double consumerUsdPerRbx = 0.0125;

  /// Illustrative DevEx-style payout (USD per RBX).
  static const double devExUsdPerRbx = 0.0035;

  static const int levelStepRbx = 100;
  static const int freeWheelSpinsPerDay = 1;
  static const int premiumFreeWheelSpinsPerDay = 3;
  static const int historyLimitFree = 100;
  static const int historyLimitPremium = 500;
  static const int wheelSpinCostPts = 100;
  static const int scratchExtraCostPts = 50;
  static const int quizRewardCorrect = 15;
  static const int dailyChallengeReward = 30;
  static const int dailyChallengeBonus = 50;

  /// Privacy is also shown in-app; mailto for store contact.
  static const String privacyUrl = 'mailto:lhnitismail@gmail.com';
  static const String termsUrl = 'mailto:lhnitismail@gmail.com';
  static const String supportUrl = 'mailto:lhnitismail@gmail.com';
}

/// Official-style Robux purchase tiers (illustrative).
class BundleTier {
  const BundleTier({
    required this.rbx,
    required this.usd,
    this.badge,
  });

  final int rbx;
  final double usd;
  final String? badge;

  double get rbxPerDollar => rbx / usd;

  int bonusVsFlat(double flatRate) {
    final flat = (usd * flatRate).round();
    return rbx - flat;
  }
}

abstract final class BundleCatalog {
  static const List<BundleTier> tiers = [
    BundleTier(rbx: 400, usd: 4.99),
    BundleTier(rbx: 800, usd: 9.99),
    BundleTier(rbx: 1700, usd: 19.99, badge: 'POPULAR'),
    BundleTier(rbx: 4500, usd: 49.99, badge: 'BEST VALUE'),
    BundleTier(rbx: 10000, usd: 99.99, badge: 'BEST RBX/\$'),
  ];
}
