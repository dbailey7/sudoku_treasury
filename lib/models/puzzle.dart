enum PuzzleDifficulty { easy, medium, hard, test, unknown }

enum PuzzleCategory { featured, more, test }

class Puzzle {
  final String name;
  final String displayName;
  final PuzzleDifficulty difficulty;
  final PuzzleCategory category;
  final String assetPath; // asset path or empty for imported/generated
  final String? filePath; // file system path for imported puzzles
  final String? content;  // inline sdo content for generated puzzles
  bool inProgress;
  bool completed;

  Puzzle({
    required this.name,
    required this.displayName,
    required this.difficulty,
    this.category = PuzzleCategory.more,
    this.assetPath = '',
    this.filePath,
    this.content,
    this.inProgress = false,
    this.completed = false,
  });

  bool get isBuiltIn => assetPath.isNotEmpty;

  String get difficultyLabel {
    switch (difficulty) {
      case PuzzleDifficulty.easy:
        return 'Easy';
      case PuzzleDifficulty.medium:
        return 'Medium';
      case PuzzleDifficulty.hard:
        return 'Hard';
      case PuzzleDifficulty.test:
        return 'Test';
      case PuzzleDifficulty.unknown:
        return '?';
    }
  }

  static List<Puzzle> get builtInPuzzles => [
        // --- David's featured trio ---
        Puzzle(
          name: 'american_gentle',
          displayName: "David's Gentle",
          difficulty: PuzzleDifficulty.easy,
          category: PuzzleCategory.featured,
          assetPath: 'assets/puzzles/american_gentle.sdo',
        ),
        Puzzle(
          name: 'american_moderate',
          displayName: "David's Moderate",
          difficulty: PuzzleDifficulty.medium,
          category: PuzzleCategory.featured,
          assetPath: 'assets/puzzles/american_moderate.sdo',
        ),
        Puzzle(
          name: 'american_diabolical',
          displayName: "David's Diabolical",
          difficulty: PuzzleDifficulty.hard,
          category: PuzzleCategory.featured,
          assetPath: 'assets/puzzles/american_diabolical.sdo',
        ),
        // --- More puzzles ---
        Puzzle(
          name: 'SuperSudokuNo27',
          displayName: 'Super Sudoku No. 27',
          difficulty: PuzzleDifficulty.hard,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/SuperSudokuNo27.sdo',
        ),
        Puzzle(
          name: 'huh',
          displayName: 'Huh?',
          difficulty: PuzzleDifficulty.medium,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/huh.sdo',
        ),
        Puzzle(
          name: 'es01',
          displayName: 'Extra Sudoku 01',
          difficulty: PuzzleDifficulty.medium,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/es01.sdo',
        ),
        Puzzle(
          name: 'es02',
          displayName: 'Extra Sudoku 02',
          difficulty: PuzzleDifficulty.medium,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/es02.sdo',
        ),
        Puzzle(
          name: 'es03',
          displayName: 'Extra Sudoku 03',
          difficulty: PuzzleDifficulty.medium,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/es03.sdo',
        ),
        Puzzle(
          name: 'es149',
          displayName: 'Extra Sudoku 149',
          difficulty: PuzzleDifficulty.hard,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/es149.sdo',
        ),
        Puzzle(
          name: 'usatoday_monday',
          displayName: 'USA Today Monday',
          difficulty: PuzzleDifficulty.easy,
          category: PuzzleCategory.more,
          assetPath: 'assets/puzzles/usatoday_monday.sdo',
        ),
        // --- Test puzzles ---
        Puzzle(
          name: 'test_pencil_marks',
          displayName: 'Test: Pencil Marks',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_pencil_marks.sdo',
        ),
        Puzzle(
          name: 'test_hidden_singles',
          displayName: 'Test: Hidden Singles',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_hidden_singles.sdo',
        ),
        Puzzle(
          name: 'test_singles_on',
          displayName: 'Test: Singles On',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_singles_on.sdo',
        ),
        Puzzle(
          name: 'test_check_on',
          displayName: 'Test: Check On',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_check_on.sdo',
        ),
        Puzzle(
          name: 'test_success',
          displayName: 'Test: Success Sound',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_success.sdo',
        ),
        Puzzle(
          name: 'test_highlight_same',
          displayName: 'Test: Highlight Same',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_highlight_same.sdo',
        ),
        Puzzle(
          name: 'test_forced_move',
          displayName: 'Test: Forced Move',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_forced_move.sdo',
        ),
        Puzzle(
          name: 'test_naked_pairs',
          displayName: 'Test: Naked Pairs',
          difficulty: PuzzleDifficulty.test,
          category: PuzzleCategory.test,
          assetPath: 'assets/puzzles/test_naked_pairs.sdo',
        ),
      ];
}
