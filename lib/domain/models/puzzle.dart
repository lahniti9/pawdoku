import 'game_models.dart';

/// A fully defined Pawdoku puzzle: region map + unique solution cats.
class Puzzle {
  const Puzzle({
    required this.id,
    required this.size,
    required this.regions,
    required this.solution,
    required this.difficulty,
    this.prefilled = const [],
  });

  final String id;
  final int size;

  /// `regions[row][col]` = region id in `0 .. size-1`.
  final List<List<int>> regions;

  /// True where a cat belongs in the solved puzzle.
  final List<List<bool>> solution;

  final Difficulty difficulty;

  /// Optional starter cats shown at level start (tutorial / easier levels).
  final List<CellPos> prefilled;

  int get catCount => size;

  bool isSolutionCat(int row, int col) => solution[row][col];

  List<CellPos> get solutionPositions {
    final out = <CellPos>[];
    for (var r = 0; r < size; r++) {
      for (var c = 0; c < size; c++) {
        if (solution[r][c]) out.add(CellPos(r, c));
      }
    }
    return out;
  }

  Puzzle copyWith({
    String? id,
    List<CellPos>? prefilled,
  }) {
    return Puzzle(
      id: id ?? this.id,
      size: size,
      regions: regions,
      solution: solution,
      difficulty: difficulty,
      prefilled: prefilled ?? this.prefilled,
    );
  }
}

/// Runtime board state for an active game session.
class BoardState {
  BoardState({
    required this.puzzle,
    required this.marks,
    required this.hearts,
    required this.status,
    this.highlightedRule = 0,
    this.lastMistake,
    this.elapsed = Duration.zero,
  });

  final Puzzle puzzle;
  final List<List<CellMark>> marks;
  final int hearts;
  final GameStatus status;
  final int highlightedRule;
  final CellPos? lastMistake;
  final Duration elapsed;

  int get placedCats {
    var n = 0;
    for (final row in marks) {
      for (final m in row) {
        if (m == CellMark.cat) n++;
      }
    }
    return n;
  }

  CellMark markAt(int r, int c) => marks[r][c];

  BoardState copyWith({
    List<List<CellMark>>? marks,
    int? hearts,
    GameStatus? status,
    int? highlightedRule,
    CellPos? lastMistake,
    bool clearMistake = false,
    Duration? elapsed,
  }) {
    return BoardState(
      puzzle: puzzle,
      marks: marks ?? this.marks,
      hearts: hearts ?? this.hearts,
      status: status ?? this.status,
      highlightedRule: highlightedRule ?? this.highlightedRule,
      lastMistake: clearMistake ? null : (lastMistake ?? this.lastMistake),
      elapsed: elapsed ?? this.elapsed,
    );
  }

  static BoardState initial(Puzzle puzzle, {int hearts = 3}) {
    final marks = List.generate(
      puzzle.size,
      (_) => List.filled(puzzle.size, CellMark.empty),
    );
    for (final p in puzzle.prefilled) {
      marks[p.row][p.col] = CellMark.cat;
    }
    return BoardState(
      puzzle: puzzle,
      marks: marks,
      hearts: hearts,
      status: GameStatus.playing,
    );
  }
}
