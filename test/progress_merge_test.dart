import 'package:flutter_test/flutter_test.dart';
import 'package:pawdoku/core/utils/progress_merge.dart';
import 'package:pawdoku/data/repositories/progress_repository.dart';

void main() {
  test('mergePlayerProgress unions unlocks and keeps best scores/times', () {
    const a = PlayerProgress(
      highestUnlocked: 5,
      completedLevels: {1, 2},
      bestScores: {1: 100, 2: 200},
      bestTimes: {1: 90, 2: 80},
      totalWins: 2,
      achievementsUnlocked: {'first_win'},
    );
    const b = PlayerProgress(
      highestUnlocked: 8,
      completedLevels: {2, 3},
      bestScores: {2: 250, 3: 300},
      bestTimes: {2: 70, 3: 60},
      totalWins: 4,
      achievementsUnlocked: {'perfect_clear'},
    );

    final m = mergePlayerProgress(a, b);
    expect(m.highestUnlocked, 8);
    expect(m.completedLevels, {1, 2, 3});
    expect(m.bestScores[2], 250);
    expect(m.bestTimes[2], 70);
    expect(m.totalWins, 4);
    expect(m.achievementsUnlocked, {'first_win', 'perfect_clear'});
  });
}
