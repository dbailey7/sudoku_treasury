import 'dart:math';
import '../models/puzzle.dart';
import '../models/sudoku_game.dart';

enum GeneratorDifficulty { gentle, moderate, diabolical }

class PuzzleGenerator {
  // ── box membership (mirrors SudokuGame.gCellHash) ────────────────────────
  static const Map<int, List<int>> _box = SudokuGame.gCellHash;

  // ── candidate digits for a cell in a scratch grid ────────────────────────
  static List<int> _cands(List<int?> g, int cell) {
    final r = cell ~/ 9, c = cell % 9;
    final b = (r ~/ 3) * 3 + (c ~/ 3) + 1;
    final used = <int>{};
    for (int j = 0; j < 9; j++) {
      final v1 = g[r * 9 + j]; if (v1 != null) used.add(v1);
      final v2 = g[c + j * 9]; if (v2 != null) used.add(v2);
      final v3 = g[_box[b]![j]]; if (v3 != null) used.add(v3);
    }
    return [for (int d = 1; d <= 9; d++) if (!used.contains(d)) d];
  }

  // ── pick empty cell with fewest candidates (MRV heuristic) ───────────────
  static int _mrv(List<int?> g) {
    int best = -1, bestN = 10;
    for (int i = 0; i < 81; i++) {
      if (g[i] != null) continue;
      final n = _cands(g, i).length;
      if (n == 0) return -2; // dead end
      if (n < bestN) { bestN = n; best = i; if (bestN == 1) break; }
    }
    return best; // -1 = fully filled
  }

  // ── random backtracking solver — produces one random complete grid ────────
  static List<int?>? _randomSolve(List<int?> g, Random rng) {
    final cell = _mrv(g);
    if (cell == -2) return null;
    if (cell == -1) return List<int?>.from(g);
    final cands = _cands(g, cell)..shuffle(rng);
    for (final d in cands) {
      g[cell] = d;
      final result = _randomSolve(g, rng);
      if (result != null) return result;
      g[cell] = null;
    }
    return null;
  }

  // ── count solutions up to maxCount (uniqueness check) ────────────────────
  static int _countSolutions(List<int?> g, int maxCount) {
    final cell = _mrv(g);
    if (cell == -2) return 0;
    if (cell == -1) return 1;
    int count = 0;
    for (final d in _cands(g, cell)) {
      g[cell] = d;
      count += _countSolutions(g, maxCount);
      g[cell] = null;
      if (count >= maxCount) return count;
    }
    return count;
  }

  // ── public entry point ────────────────────────────────────────────────────
  static Puzzle generate(GeneratorDifficulty difficulty) {
    final rng = Random();

    // Step 1 — random complete grid
    final complete = _randomSolve(List.filled(81, null), rng)!;

    // Step 2 — target givens range
    int targetGivens;
    switch (difficulty) {
      case GeneratorDifficulty.gentle:
        targetGivens = 36 + rng.nextInt(5);  // 36–40
      case GeneratorDifficulty.moderate:
        targetGivens = 30 + rng.nextInt(6);  // 30–35
      case GeneratorDifficulty.diabolical:
        targetGivens = 23 + rng.nextInt(5);  // 23–27
    }

    // Step 3 — dig holes while maintaining unique solution
    final puzzle = List<int?>.from(complete);
    final cells = List.generate(81, (i) => i)..shuffle(rng);
    int givens = 81;

    for (final cell in cells) {
      if (givens <= targetGivens) break;
      final saved = puzzle[cell];
      puzzle[cell] = null;
      if (_countSolutions(List<int?>.from(puzzle), 2) == 1) {
        givens--;
      } else {
        puzzle[cell] = saved;
      }
    }

    // Step 4 — serialize to .sdo format
    final lines = <String>[];
    for (int i = 0; i < 81; i++) {
      if (puzzle[i] != null) lines.add('$i,${puzzle[i]}');
    }

    // Step 5 — build Puzzle object with inline content
    final String diffLabel;
    final PuzzleDifficulty diff;
    switch (difficulty) {
      case GeneratorDifficulty.gentle:
        diffLabel = 'Gentle'; diff = PuzzleDifficulty.easy;
      case GeneratorDifficulty.moderate:
        diffLabel = 'Moderate'; diff = PuzzleDifficulty.medium;
      case GeneratorDifficulty.diabolical:
        diffLabel = 'Diabolical'; diff = PuzzleDifficulty.hard;
    }

    final ts = DateTime.now().millisecondsSinceEpoch;
    return Puzzle(
      name: 'generated_${diffLabel.toLowerCase()}_$ts',
      displayName: 'Generated $diffLabel ($givens givens)',
      difficulty: diff,
      category: PuzzleCategory.more,
      content: lines.join('\n'),
    );
  }
}
