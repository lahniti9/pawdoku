import 'dart:math';

import '../models/game_models.dart';
import '../models/puzzle.dart';
import 'puzzle_rules.dart';

/// Generates valid Pawdoku puzzles (1 cat per row/col/region, no touching).
class PuzzleGenerator {
  PuzzleGenerator([Random? random]) : _random = random ?? Random(42);

  final Random _random;

  /// Build a puzzle of [size]x[size] for the given difficulty.
  Puzzle generate({
    required int levelNumber,
    required int size,
    required Difficulty difficulty,
    int? seed,
  }) {
    final rng = seed != null ? Random(seed) : _random;

    for (var attempt = 0; attempt < 80; attempt++) {
      final cats = _placeCats(size, rng);
      if (cats == null) continue;

      final regions = _growRegions(size, cats, rng);
      if (regions == null) continue;

      final solution = List.generate(
        size,
        (r) => List.generate(size, (c) => false),
      );
      for (final cat in cats) {
        solution[cat.row][cat.col] = true;
      }

      if (!PuzzleRules.isValidSolution(solution, regions)) continue;

      return Puzzle(
        id: 'level_$levelNumber',
        size: size,
        regions: regions,
        solution: solution,
        difficulty: difficulty,
      );
    }

    // Extremely unlikely fallback: return a deterministic small valid board.
    return _fallback(levelNumber, size, difficulty);
  }

  /// Place [size] cats: one per row/col, Chebyshev distance > 1.
  List<CellPos>? _placeCats(int size, Random rng) {
    final cols = List<int>.generate(size, (i) => i)..shuffle(rng);
    final placed = <CellPos>[];

    bool tryPlace(int row) {
      if (row == size) return true;
      final order = List<int>.from(cols)..shuffle(rng);
      for (final col in order) {
        if (placed.any((p) => p.col == col)) continue;
        final candidate = CellPos(row, col);
        if (placed.any((p) => PuzzleRules.catsTouch(p, candidate))) continue;
        // Also ensure not same column already handled; diagonal/touch covered.
        placed.add(candidate);
        if (tryPlace(row + 1)) return true;
        placed.removeLast();
      }
      return false;
    }

    // Shuffle row order by permuting after placing in order 0..n-1 is fine;
    // we already shuffle column tries.
    if (!tryPlace(0)) return null;
    return List<CellPos>.from(placed);
  }

  /// Grow contiguous regions from each cat until the board is filled.
  List<List<int>>? _growRegions(int size, List<CellPos> cats, Random rng) {
    final regions = List.generate(size, (_) => List.filled(size, -1));
    final queues = <List<CellPos>>[];

    for (var i = 0; i < cats.length; i++) {
      final cat = cats[i];
      regions[cat.row][cat.col] = i;
      queues.add([cat]);
    }

    var remaining = size * size - size;
    final dirs = [
      const (0, 1),
      const (1, 0),
      const (0, -1),
      const (-1, 0),
    ];

    while (remaining > 0) {
      var progressed = false;
      final order = List<int>.generate(size, (i) => i)..shuffle(rng);

      for (final id in order) {
        if (queues[id].isEmpty) continue;
        // Pick a random frontier cell.
        final frontier = queues[id];
        final idx = rng.nextInt(frontier.length);
        final cell = frontier[idx];

        final neighbors = <CellPos>[];
        for (final d in dirs) {
          final nr = cell.row + d.$1;
          final nc = cell.col + d.$2;
          if (nr < 0 || nc < 0 || nr >= size || nc >= size) continue;
          if (regions[nr][nc] != -1) continue;
          neighbors.add(CellPos(nr, nc));
        }

        if (neighbors.isEmpty) {
          frontier.removeAt(idx);
          continue;
        }

        neighbors.shuffle(rng);
        final pick = neighbors.first;
        regions[pick.row][pick.col] = id;
        frontier.add(pick);
        remaining--;
        progressed = true;
      }

      if (!progressed) {
        // Fill any leftover orphans by attaching to a neighbouring region.
        for (var r = 0; r < size; r++) {
          for (var c = 0; c < size; c++) {
            if (regions[r][c] != -1) continue;
            final adj = <int>[];
            for (final d in dirs) {
              final nr = r + d.$1;
              final nc = c + d.$2;
              if (nr < 0 || nc < 0 || nr >= size || nc >= size) continue;
              final id = regions[nr][nc];
              if (id >= 0) adj.add(id);
            }
            if (adj.isEmpty) return null;
            regions[r][c] = adj[rng.nextInt(adj.length)];
            remaining--;
            progressed = true;
          }
        }
      }
      if (!progressed) return null;
    }

    // Ensure every region id 0..size-1 appears at least once (cats guarantee it).
    return regions;
  }

  Puzzle _fallback(int levelNumber, int size, Difficulty difficulty) {
    final solution = List.generate(
      size,
      (_) => List.generate(size, (_) => false),
    );

    final cats = <CellPos>[];
    if (size.isOdd) {
      // Safe construction: column = (2 * row) mod size.
      for (var r = 0; r < size; r++) {
        final c = (r * 2) % size;
        solution[r][c] = true;
        cats.add(CellPos(r, c));
      }
    } else {
      for (var r = 0; r < size; r++) {
        for (var c = 0; c < size; c++) {
          final candidate = CellPos(r, c);
          if (cats.any((p) => p.col == c)) continue;
          if (cats.any((p) => PuzzleRules.catsTouch(p, candidate))) continue;
          cats.add(candidate);
          solution[r][c] = true;
          break;
        }
      }
    }

    if (cats.length == size) {
      final grown = _growRegions(size, cats, Random(levelNumber));
      if (grown != null && PuzzleRules.isValidSolution(solution, grown)) {
        return Puzzle(
          id: 'level_$levelNumber',
          size: size,
          regions: grown,
          solution: solution,
          difficulty: difficulty,
        );
      }
      // Column regions: one cat per column ⇒ one per region.
      final columnRegions = List.generate(
        size,
        (_) => List.generate(size, (c) => c),
      );
      if (PuzzleRules.isValidSolution(solution, columnRegions)) {
        return Puzzle(
          id: 'level_$levelNumber',
          size: size,
          regions: columnRegions,
          solution: solution,
          difficulty: difficulty,
        );
      }
    }

    return _knownEasy(levelNumber);
  }

  Puzzle _knownEasy(int levelNumber) {
    // Matches tutorial-style 5x5 layout.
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
      id: 'level_$levelNumber',
      size: 5,
      regions: regions.map((r) => List<int>.from(r)).toList(),
      solution: solution.map((r) => List<bool>.from(r)).toList(),
      difficulty: Difficulty.easy,
      prefilled: const [CellPos(0, 1)],
    );
  }
}
