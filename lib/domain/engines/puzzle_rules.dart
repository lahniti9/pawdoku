import '../models/game_models.dart';
import '../models/puzzle.dart';

/// Pure logic helpers for Pawdoku rules.
abstract final class PuzzleRules {
  /// Chebyshev neighbours (8-directional), including diagonals.
  static bool catsTouch(CellPos a, CellPos b) {
    final dr = (a.row - b.row).abs();
    final dc = (a.col - b.col).abs();
    return dr <= 1 && dc <= 1 && !(dr == 0 && dc == 0);
  }

  /// Returns true if placing a cat at [pos] would violate live board rules
  /// against already placed cats (not solution checking).
  static String? liveConflict(BoardState board, CellPos pos) {
    final size = board.puzzle.size;
    final region = board.puzzle.regions[pos.row][pos.col];

    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (board.marks[r][c] != CellMark.cat) continue;
        final other = CellPos(r, c);
        if (other == pos) continue;

        if (r == pos.row || c == pos.col) {
          return '1 Cat per column & row';
        }
        if (board.puzzle.regions[r][c] == region) {
          return '1 Cat per color';
        }
        if (catsTouch(pos, other)) {
          return 'Cats cannot touch';
        }
      }
    }
    return null;
  }

  static int ruleIndexForMessage(String? message) {
    if (message == null) return 0;
    if (message.contains('color')) return 0;
    if (message.contains('column')) return 1;
    if (message.contains('touch')) return 2;
    return 0;
  }

  /// Validates that [solution] obeys all Pawdoku constraints.
  static bool isValidSolution(List<List<bool>> solution, List<List<int>> regions) {
    final size = solution.length;
    final cats = <CellPos>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (solution[r][c]) cats.add(CellPos(r, c));
      }
    }
    if (cats.length != size) return false;

    final rows = <int>{};
    final cols = <int>{};
    final regs = <int>{};
    for (final cat in cats) {
      if (!rows.add(cat.row)) return false;
      if (!cols.add(cat.col)) return false;
      if (!regs.add(regions[cat.row][cat.col])) return false;
    }
    if (rows.length != size || cols.length != size || regs.length != size) {
      return false;
    }

    for (var i = 0; i < cats.length; i++) {
      for (var j = i + 1; j < cats.length; j++) {
        if (catsTouch(cats[i], cats[j])) return false;
      }
    }
    return true;
  }
}
