import 'package:flutter_test/flutter_test.dart';
import 'package:pawdoku/data/levels/level_catalog.dart';
import 'package:pawdoku/domain/engines/puzzle_generator.dart';
import 'package:pawdoku/domain/engines/puzzle_rules.dart';
import 'package:pawdoku/domain/models/game_models.dart';

void main() {
  group('PuzzleRules', () {
    test('detects diagonal touch', () {
      expect(
        PuzzleRules.catsTouch(const CellPos(1, 1), const CellPos(2, 2)),
        isTrue,
      );
      expect(
        PuzzleRules.catsTouch(const CellPos(0, 0), const CellPos(0, 2)),
        isFalse,
      );
    });
  });

  group('LevelCatalog', () {
    final catalog = LevelCatalog();

    test('tutorial levels are valid', () {
      for (final level in [1, 2, 3]) {
        final puzzle = catalog.puzzleFor(level);
        expect(
          PuzzleRules.isValidSolution(puzzle.solution, puzzle.regions),
          isTrue,
          reason: 'Level $level invalid',
        );
      }
    });

    test('generated sample levels are valid', () {
      for (final level in [10, 25, 40, 60, 80, 100]) {
        final puzzle = catalog.puzzleFor(level);
        expect(puzzle.size, catalog.sizeFor(level));
        expect(
          PuzzleRules.isValidSolution(puzzle.solution, puzzle.regions),
          isTrue,
          reason: 'Level $level invalid (size ${puzzle.size})',
        );
      }
    });
  });

  group('PuzzleGenerator', () {
    test('generates multiple sizes', () {
      final gen = PuzzleGenerator();
      for (final size in [5, 6, 7, 8, 9]) {
        final puzzle = gen.generate(
          levelNumber: size * 10,
          size: size,
          difficulty: Difficulty.medium,
          seed: size * 123,
        );
        expect(
          PuzzleRules.isValidSolution(puzzle.solution, puzzle.regions),
          isTrue,
          reason: 'size $size',
        );
      }
    });
  });
}
