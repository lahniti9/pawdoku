/// What the player has marked on a cell.
enum CellMark {
  empty,
  blocked, // X mark
  cat,
}

/// Immutable grid coordinate.
class CellPos {
  const CellPos(this.row, this.col);

  final int row;
  final int col;

  @override
  bool operator ==(Object other) =>
      other is CellPos && other.row == row && other.col == col;

  @override
  int get hashCode => Object.hash(row, col);

  @override
  String toString() => '($row,$col)';
}

enum GameStatus {
  idle,
  playing,
  paused,
  won,
  lost,
}

/// Snapshot shown on the win celebration overlay.
class LevelResult {
  const LevelResult({
    required this.level,
    required this.score,
    required this.elapsedSeconds,
    required this.perfect,
    required this.isNewBestScore,
    required this.isNewBestTime,
    this.previousBestScore,
    this.previousBestTime,
  });

  final int level;
  final int score;
  final int elapsedSeconds;
  final bool perfect;
  final bool isNewBestScore;
  final bool isNewBestTime;
  final int? previousBestScore;
  final int? previousBestTime;

  String get formattedTime {
    final m = elapsedSeconds ~/ 60;
    final s = elapsedSeconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}

enum Difficulty {
  easy,
  medium,
  hard,
  expert;

  String get label => switch (this) {
        Difficulty.easy => 'Easy',
        Difficulty.medium => 'Medium',
        Difficulty.hard => 'Hard',
        Difficulty.expert => 'Expert',
      };

  /// Grid size for each difficulty band.
  int get gridSize => switch (this) {
        Difficulty.easy => 5,
        Difficulty.medium => 6,
        Difficulty.hard => 7,
        Difficulty.expert => 8,
      };
}
