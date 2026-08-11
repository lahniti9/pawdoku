import '../../core/constants/app_constants.dart';
import '../../domain/engines/puzzle_generator.dart';
import '../../domain/models/game_models.dart';
import '../../domain/models/puzzle.dart';

/// Catalog of all playable levels (handcrafted tutorials + generated pack).
class LevelCatalog {
  LevelCatalog({PuzzleGenerator? generator})
      : _generator = generator ?? PuzzleGenerator(null);

  final PuzzleGenerator _generator;
  final Map<int, Puzzle> _cache = {};

  int get totalLevels => AppConstants.totalLevels;

  Difficulty difficultyFor(int level) {
    if (level <= 20) return Difficulty.easy;
    if (level <= 45) return Difficulty.medium;
    if (level <= 75) return Difficulty.hard;
    return Difficulty.expert;
  }

  int sizeFor(int level) {
    final d = difficultyFor(level);
    // Mix sizes within bands for variety (matches screenshots: 5,7,9).
    if (level <= 15) return 5;
    if (level <= 30) return 6;
    if (level <= 50) return 7;
    if (level <= 70) return 8;
    if (level <= 90) return 9;
    return d == Difficulty.expert ? 9 : d.gridSize;
  }

  Puzzle puzzleFor(int level) {
    assert(level >= 1 && level <= totalLevels);
    return _cache.putIfAbsent(level, () => _build(level));
  }

  Puzzle _build(int level) {
    if (level == 1) return _tutorialLevel1();
    if (level == 2) return _tutorialLevel2();
    if (level == 3) return _tutorialLevel3();

    final size = sizeFor(level);
    final difficulty = difficultyFor(level);
    // Stable seed per level so boards never change between sessions.
    return _generator.generate(
      levelNumber: level,
      size: size,
      difficulty: difficulty,
      seed: 1000 + level * 97,
    );
  }

  /// Handcrafted Level 1 — gentle intro with one prefilled cat.
  Puzzle _tutorialLevel1() {
    // 5 regions, cats at (0,1), (1,4), (2,2), (3,0), (4,3)
    const regions = [
      [0, 1, 2, 2, 2],
      [0, 1, 2, 3, 3],
      [0, 4, 4, 3, 3],
      [0, 4, 4, 2, 2],
      [0, 4, 2, 2, 3],
    ];
    const solution = [
      [false, true, false, false, false],
      [false, false, false, false, true],
      [false, false, true, false, false],
      [true, false, false, false, false],
      [false, false, false, true, false],
    ];
    return Puzzle(
      id: 'level_1',
      size: 5,
      regions: _copyInt(regions),
      solution: _copyBool(solution),
      difficulty: Difficulty.easy,
      prefilled: const [CellPos(0, 1)],
    );
  }

  Puzzle _tutorialLevel2() {
    // Cats: (0,1), (1,3), (2,0), (3,4), (4,2)
    const regions = [
      [1, 1, 1, 3, 3],
      [0, 1, 3, 3, 3],
      [0, 0, 2, 3, 4],
      [0, 0, 2, 4, 4],
      [0, 2, 2, 2, 4],
    ];
    const solution = [
      [false, true, false, false, false],
      [false, false, false, true, false],
      [true, false, false, false, false],
      [false, false, false, false, true],
      [false, false, true, false, false],
    ];
    return Puzzle(
      id: 'level_2',
      size: 5,
      regions: _copyInt(regions),
      solution: _copyBool(solution),
      difficulty: Difficulty.easy,
      prefilled: const [CellPos(0, 1)],
    );
  }

  Puzzle _tutorialLevel3() {
    // Cats: (0,2), (1,4), (2,1), (3,3), (4,0)
    const regions = [
      [0, 0, 1, 1, 2],
      [0, 3, 1, 2, 2],
      [0, 3, 3, 4, 2],
      [0, 3, 4, 4, 2],
      [0, 4, 4, 4, 2],
    ];
    const solution = [
      [false, false, true, false, false],
      [false, false, false, false, true],
      [false, true, false, false, false],
      [false, false, false, true, false],
      [true, false, false, false, false],
    ];
    return Puzzle(
      id: 'level_3',
      size: 5,
      regions: _copyInt(regions),
      solution: _copyBool(solution),
      difficulty: Difficulty.easy,
    );
  }

  static List<List<int>> _copyInt(List<List<int>> src) =>
      src.map((r) => List<int>.from(r)).toList();

  static List<List<bool>> _copyBool(List<List<bool>> src) =>
      src.map((r) => List<bool>.from(r)).toList();
}
