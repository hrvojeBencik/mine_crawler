/// Configuration for classic minesweeper mode with fixed-size boards.
enum ClassicSize {
  /// 9x9 board, 10 mines, 1 life
  small,

  /// 16x16 board, 40 mines, 1 life
  medium,

  /// 30x16 board, 99 mines, 1 life
  large,

  /// Infinite board, 3 lives, no boosts
  unlimited,
}

class ClassicConfig {
  final ClassicSize size;
  final int rows;
  final int cols;
  final int mineCount;
  final int lives;

  const ClassicConfig._({
    required this.size,
    required this.rows,
    required this.cols,
    required this.mineCount,
    required this.lives,
  });

  bool get isFinite => size != ClassicSize.unlimited;

  static const small = ClassicConfig._(
    size: ClassicSize.small,
    rows: 9,
    cols: 9,
    mineCount: 15,
    lives: 1,
  );

  static const medium = ClassicConfig._(
    size: ClassicSize.medium,
    rows: 16,
    cols: 16,
    mineCount: 50,
    lives: 1,
  );

  static const large = ClassicConfig._(
    size: ClassicSize.large,
    rows: 16,
    cols: 30,
    mineCount: 110,
    lives: 1,
  );

  static const unlimited = ClassicConfig._(
    size: ClassicSize.unlimited,
    rows: 0,
    cols: 0,
    mineCount: 0,
    lives: 3,
  );

  static ClassicConfig fromSize(ClassicSize size) => switch (size) {
        ClassicSize.small => small,
        ClassicSize.medium => medium,
        ClassicSize.large => large,
        ClassicSize.unlimited => unlimited,
      };

  String get label => switch (size) {
        ClassicSize.small => 'Small',
        ClassicSize.medium => 'Medium',
        ClassicSize.large => 'Large',
        ClassicSize.unlimited => 'Unlimited',
      };

  String get subtitle => switch (size) {
        ClassicSize.small => '9x9 \u00b7 15 mines \u00b7 1 life',
        ClassicSize.medium => '16x16 \u00b7 50 mines \u00b7 1 life',
        ClassicSize.large => '30x16 \u00b7 110 mines \u00b7 1 life',
        ClassicSize.unlimited => 'Infinite \u00b7 3 lives \u00b7 no boosts',
      };

  /// Total safe cells that must be revealed to win (finite boards only).
  int get safeCellCount => isFinite ? (rows * cols - mineCount) : 0;
}
