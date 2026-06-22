import 'dart:math';

class HistoryEntry {
  final int cell;
  final int value;
  const HistoryEntry(this.cell, this.value);
}

class SudokuGame {
  // 81 cells in row-major order. null = empty.
  final List<int?> cellValues = List.filled(81, null);

  // Which cells are "given" (loaded from puzzle — not erasable).
  final List<bool> givenCells = List.filled(81, false);

  // Move history (for undo/backup).
  final List<HistoryEntry> history = [];

  // How many entries were in the file when loaded (can't undo past this).
  int historyLoadStart = 0;

  bool sudokuLoaded = false;

  // Grid hash: grid number (1-9) -> list of 9 cell indexes
  static const Map<int, List<int>> gCellHash = {
    1: [0, 1, 2, 9, 10, 11, 18, 19, 20],
    2: [3, 4, 5, 12, 13, 14, 21, 22, 23],
    3: [6, 7, 8, 15, 16, 17, 24, 25, 26],
    4: [27, 28, 29, 36, 37, 38, 45, 46, 47],
    5: [30, 31, 32, 39, 40, 41, 48, 49, 50],
    6: [33, 34, 35, 42, 43, 44, 51, 52, 53],
    7: [54, 55, 56, 63, 64, 65, 72, 73, 74],
    8: [57, 58, 59, 66, 67, 68, 75, 76, 77],
    9: [60, 61, 62, 69, 70, 71, 78, 79, 80],
  };

  int get filledCount => history.length;
  int get remainingCount => 81 - filledCount;
  bool get isSolved => remainingCount == 0;

  void reset() {
    cellValues.fillRange(0, 81, null);
    givenCells.fillRange(0, 81, false);
    history.clear();
    historyLoadStart = 0;
    sudokuLoaded = false;
  }

  int rowFromCell(int cell) => cell ~/ 9;
  int colFromCell(int cell) => cell % 9;

  int gridFromCell(int cell) {
    int r = rowFromCell(cell);
    int c = colFromCell(cell);
    return (r ~/ 3) * 3 + (c ~/ 3) + 1;
  }

  // Returns the 27 unit values for a cell (row[9] + col[9] + grid[9]).
  List<int?> unitValuesForCell(int cell) {
    List<int?> unit = List.filled(27, null);
    int row = rowFromCell(cell);
    int col = colFromCell(cell);
    int grid = gridFromCell(cell);
    for (int j = 0; j < 9; j++) {
      unit[j] = cellValues[row * 9 + j];
      unit[9 + j] = cellValues[col + j * 9];
      unit[18 + j] = cellValues[gCellHash[grid]![j]];
    }
    return unit;
  }

  List<int> possibleMovesForCell(int cell) {
    if (cellValues[cell] != null) return [];
    List<int?> unit = unitValuesForCell(cell);
    List<bool> used = List.filled(9, false);
    for (int? v in unit) {
      if (v != null) used[v - 1] = true;
    }
    return [for (int i = 0; i < 9; i++) if (!used[i]) i + 1];
  }

  // Returns "row", "column", or "grid" if the entry number conflicts, else null.
  String? checkConflict(int cell, int num) {
    List<int?> unit = unitValuesForCell(cell);
    for (int i = 0; i < 9; i++) {
      if (unit[i] == num) return 'row';
    }
    for (int i = 9; i < 18; i++) {
      if (unit[i] == num) return 'column';
    }
    for (int i = 18; i < 27; i++) {
      if (unit[i] == num) return 'grid';
    }
    return null;
  }

  // Enter a number into a cell. Returns conflict string or null on success.
  String? enterNumber(int cell, int num) {
    if (givenCells[cell]) return 'given';
    String? conflict = checkConflict(cell, num);
    if (conflict != null) return conflict;
    // Remove any existing entry for this cell from history first.
    if (cellValues[cell] != null) _removeFromHistory(cell);
    cellValues[cell] = num;
    history.add(HistoryEntry(cell, num));
    return null;
  }

  void _removeFromHistory(int cell) {
    int idx = history.indexWhere((e) => e.cell == cell);
    if (idx >= 0) history.removeAt(idx);
  }

  // Erase a cell (if not given).
  bool eraseCell(int cell) {
    if (givenCells[cell] || cellValues[cell] == null) return false;
    _removeFromHistory(cell);
    cellValues[cell] = null;
    return true;
  }

  // Undo last move. Returns false if at beginning.
  bool backup() {
    if (history.isEmpty) return false;
    if (sudokuLoaded && history.length <= historyLoadStart) return false;
    HistoryEntry last = history.removeLast();
    cellValues[last.cell] = null;
    return true;
  }

  // The solved grid, populated at load time. null if puzzle has no solution.
  List<int?>? solution;

  // Load puzzle from .sdo content string. All entries become given cells.
  void loadFromSdo(String content) {
    reset();
    for (String line in content.trim().split('\n')) {
      line = line.trim();
      if (line.isEmpty) continue;
      List<String> parts = line.split(',');
      if (parts.length < 2) continue;
      int cell = int.tryParse(parts[0].trim()) ?? -1;
      int val = int.tryParse(parts[1].trim()) ?? -1;
      if (cell < 0 || cell > 80 || val < 1 || val > 9) continue;
      cellValues[cell] = val;
      givenCells[cell] = true;
      history.add(HistoryEntry(cell, val));
    }
    historyLoadStart = history.length;
    sudokuLoaded = true;
    solution = _solve(List<int?>.from(cellValues));
  }

  // --- Backtracking solver ---
  // Uses MRV (minimum remaining values) heuristic: always picks the empty
  // cell with the fewest candidates first, which dramatically reduces the
  // search space for typical sudoku puzzles.
  List<int?>? _solve(List<int?> grid) {
    // Find the empty cell with the fewest candidates.
    int bestCell = -1;
    int bestCount = 10;
    for (int i = 0; i < 81; i++) {
      if (grid[i] != null) continue;
      List<int> cands = _candidatesForGrid(grid, i);
      if (cands.isEmpty) return null; // dead end
      if (cands.length < bestCount) {
        bestCount = cands.length;
        bestCell = i;
        if (bestCount == 1) break; // can't do better
      }
    }
    if (bestCell == -1) return List<int?>.from(grid); // all filled — solved!

    for (int candidate in _candidatesForGrid(grid, bestCell)) {
      grid[bestCell] = candidate;
      List<int?>? result = _solve(grid);
      if (result != null) return result;
      grid[bestCell] = null; // backtrack
    }
    return null;
  }

  List<int> _candidatesForGrid(List<int?> grid, int cell) {
    int row = rowFromCell(cell);
    int col = colFromCell(cell);
    int gridNum = gridFromCell(cell);
    Set<int> used = {};
    for (int j = 0; j < 9; j++) {
      final rv = grid[row * 9 + j]; if (rv != null) used.add(rv);
      final cv = grid[col + j * 9]; if (cv != null) used.add(cv);
      final gv = grid[gCellHash[gridNum]![j]]; if (gv != null) used.add(gv);
    }
    return [for (int d = 1; d <= 9; d++) if (!used.contains(d)) d];
  }

  // Save current state as .sdo content string.
  String toSdo() {
    return history.map((e) => '${e.cell},${e.value}').join('\n');
  }

  // --- Forced moves logic (ported from Ruby) ---
  int? forcedMoveForCell(int cell) {
    List<int> possibilities = possibleMovesForCell(cell);
    if (possibilities.isEmpty) return null;
    int row = rowFromCell(cell);
    int col = colFromCell(cell);

    for (int tgtNum in possibilities) {
      // The two "sibling" rows within the same box band
      List<int> sibRows = _siblingRows(row);
      List<int> sibCols = _siblingCols(col);
      List<int?> rRow1 = _rowValues(sibRows[0]);
      List<int?> rRow2 = _rowValues(sibRows[1]);
      List<int?> rCol1 = _colValues(sibCols[0]);
      List<int?> rCol2 = _colValues(sibCols[1]);
      bool rr1 = rRow1.contains(tgtNum);
      bool rr2 = rRow2.contains(tgtNum);
      bool rc1 = rCol1.contains(tgtNum);
      bool rc2 = rCol2.contains(tgtNum);

      int arc1 = _availableRowCell(cell, 0);
      int arc2 = _availableRowCell(cell, 1);
      int acc1 = _availableColCell(cell, 0);
      int acc2 = _availableColCell(cell, 1);
      bool arc1o = cellValues[arc1] != null;
      bool arc2o = cellValues[arc2] != null;
      bool acc1o = cellValues[acc1] != null;
      bool acc2o = cellValues[acc2] != null;

      if ((rr1 && rr2 && rc1 && rc2) ||
          (!rr1 && arc1o && rr2 && rc1 && rc2) ||
          (rr1 && !rr2 && arc2o && rc1 && rc2) ||
          (rr1 && rr2 && !rc1 && acc1o && rc2) ||
          (rr1 && rr2 && rc1 && !rc2 && acc2o) ||
          (arc1o && rr2 && rc1 && rc2) ||
          (rr1 && arc2o && rc1 && rc2) ||
          (rr1 && rr2 && acc1o && rc2) ||
          (rr1 && rr2 && rc1 && acc2o)) {
        return tgtNum;
      }
    }
    return null;
  }

  List<int> _siblingRows(int row) {
    int band = row ~/ 3;
    List<int> all = [band * 3, band * 3 + 1, band * 3 + 2];
    all.remove(row);
    return all;
  }

  List<int> _siblingCols(int col) {
    int stack = col ~/ 3;
    List<int> all = [stack * 3, stack * 3 + 1, stack * 3 + 2];
    all.remove(col);
    return all;
  }

  List<int?> _rowValues(int row) =>
      [for (int c = 0; c < 9; c++) cellValues[row * 9 + c]];

  List<int?> _colValues(int col) =>
      [for (int r = 0; r < 9; r++) cellValues[r * 9 + col]];

  int _availableRowCell(int cell, int which) {
    int row = rowFromCell(cell);
    int band = row ~/ 3;
    List<int> rows = [band * 3, band * 3 + 1, band * 3 + 2];
    rows.remove(row);
    int sibRow = rows[which];
    int col = colFromCell(cell);
    return sibRow * 9 + col;
  }

  int _availableColCell(int cell, int which) {
    int col = colFromCell(cell);
    int stack = col ~/ 3;
    List<int> cols = [stack * 3, stack * 3 + 1, stack * 3 + 2];
    cols.remove(col);
    int sibCol = cols[which];
    int row = rowFromCell(cell);
    return row * 9 + sibCol;
  }

  // --- Hidden singles logic ---
  // Scans all 27 units (9 rows + 9 cols + 9 boxes). For each digit, if only
  // one empty cell in the unit can hold that digit, it's a hidden single.
  // Returns a list of (cell → digit) entries (each cell appears at most once).
  List<MapEntry<int, int>> findHiddenSingles() {
    final List<List<int>> units = [
      for (int r = 0; r < 9; r++) [for (int c = 0; c < 9; c++) r * 9 + c],
      for (int c = 0; c < 9; c++) [for (int r = 0; r < 9; r++) r * 9 + c],
      for (int b = 1; b <= 9; b++) gCellHash[b]!,
    ];

    final Set<int> alreadyFound = {};
    final List<MapEntry<int, int>> result = [];

    for (final unit in units) {
      for (int digit = 1; digit <= 9; digit++) {
        final homes = unit
            .where((cell) =>
                cellValues[cell] == null &&
                possibleMovesForCell(cell).contains(digit))
            .toList();
        if (homes.length == 1 && !alreadyFound.contains(homes[0])) {
          result.add(MapEntry(homes[0], digit));
          alreadyFound.add(homes[0]);
        }
      }
    }
    return result;
  }

  // --- Naked pairs logic ---
  // Scans the target cell's row, col, and box for naked pairs found in OTHER
  // cells, then removes those paired digits from the target cell's candidates.
  // Returns the reduced list if anything was removed, null otherwise.
  List<int>? nakedPairsForCell(int cell) {
    List<int> myCandidates = possibleMovesForCell(cell);
    if (myCandidates.isEmpty) return null;

    int row = rowFromCell(cell);
    int col = colFromCell(cell);
    int grid = gridFromCell(cell);

    List<int> rowCells = [for (int c = 0; c < 9; c++) row * 9 + c];
    List<int> colCells = [for (int r = 0; r < 9; r++) r * 9 + col];
    List<int> gridCells = gCellHash[grid]!;

    Set<int> pairsToRemove = {};
    for (List<int> unit in [rowCells, colCells, gridCells]) {
      _collectNakedPairDigits(cell, unit, pairsToRemove);
    }

    if (pairsToRemove.isEmpty) return null;
    List<int> result =
        myCandidates.where((d) => !pairsToRemove.contains(d)).toList();
    // Return null if nothing was removed (cell is itself a pair member)
    if (result.length == myCandidates.length) return null;
    return result;
  }

  void _collectNakedPairDigits(
      int cell, List<int> unitCells, Set<int> pairsToRemove) {
    for (int i = 0; i < unitCells.length; i++) {
      if (unitCells[i] == cell) continue;
      if (cellValues[unitCells[i]] != null) continue;
      List<int> candA = possibleMovesForCell(unitCells[i]);
      if (candA.length != 2) continue;
      for (int j = i + 1; j < unitCells.length; j++) {
        if (unitCells[j] == cell) continue;
        if (cellValues[unitCells[j]] != null) continue;
        List<int> candB = possibleMovesForCell(unitCells[j]);
        if (candB.length == 2 &&
            candB[0] == candA[0] &&
            candB[1] == candA[1]) {
          pairsToRemove.addAll(candA);
        }
      }
    }
  }

  // Rainbow colors list (ported from Ruby)
  static final List<int> rainbowColors = _buildRainbowColors();

  static List<int> _buildRainbowColors() {
    return [
      0xFFF5EE, 0xEEE5DE, 0xCDC5BF, 0x8B8682, // seashell
      0xFFEFDB, 0xEEDFCC, 0xCDC0B0, 0x8B8378, // AntiqueWhite
      0xFFE4C4, 0xEED5B7, 0xCDB79E, 0x8B7D6B, // bisque
      0xFFDEAD, 0xEECFA1, 0xCDB38B, 0x8B795E, // NavajoWhite
      0xFFFACD, 0xFFF8DC, 0xFFFFF0, 0xEEEEE0, // LemonChiffon,cornsilk,ivory
      0xF0FFF0, 0xE0EEE0, 0xC1CDC1, // honeydew
      0xFFF0F5, 0xEEE0E5, 0xCDC1C5, // LavenderBlush
      0xFFE4E1, 0xEED5D2, 0xCDB7B5, 0x8B7D7B, // MistyRose
      0x836FFF, 0x7A67EE, 0x6959CD, 0x473C8B, // SlateBlue
      0x4169E1, 0x3A5FCD, 0x3256B4, 0x22478B, // RoyalBlue
      0x0000FF, 0x0000EE, 0x0000CD, 0x00008B, // blue
      0x1E90FF, 0x1C86EE, 0x1874CD, 0x104E8B, // DodgerBlue
      0x4682B4, 0x4472AA, 0x3D6B9C, 0x2E5070, // SteelBlue
      0x00BFFF, 0x00B2EE, 0x009ACD, 0x00688B, // DeepSkyBlue
      0x87CEEB, 0x87CEFA, 0x6CA6CD, 0x4A708B, // SkyBlue
      0x87CEFA, 0x7EC0EE, 0x6CA6CD, 0x4A708B, // LightSkyBlue
      0xCAE1FF, 0xBCD2EE, 0xA2B5CD, 0x6E7B8B, // LightSteelBlue
      0xBFEFFF, 0xB2DFEE, 0x9AC0CD, 0x68838B, // LightBlue
      0xE0FFFF, 0xD1EEEE, 0xB4CDCD, 0x7A8B8B, // LightCyan
      0xAFEEEE, 0xA0EEE0, 0x96CDCD, 0x668B8B, // PaleTurquoise
      0x98F5FF, 0x8EE5EE, 0x7AC5CD, 0x53868B, // CadetBlue
      0x00F5FF, 0x00E5EE, 0x00C5CD, 0x00868B, // turquoise
      0x00FFFF, 0x00EEEE, 0x00CDCD, 0x008B8B, // cyan
      0x7FFFD4, 0x76EEC6, 0x66CDAA, 0x458B74, // aquamarine
      0x54FF9F, 0x4EEE94, 0x43CD80, 0x2E8B57, // SeaGreen
      0x9AFF9A, 0x90EE90, 0x7CCD7C, 0x548B54, // PaleGreen
      0x00FF7F, 0x00EE76, 0x00CD66, 0x008B45, // SpringGreen
      0x00FF00, 0x00EE00, 0x00CD00, 0x008B00, // green
      0x7FFF00, 0x76EE00, 0x66CD00, 0x458B00, // chartreuse
      0xFFFF00, 0xEEEE00, 0xCDCD00, 0x8B8B00, // yellow
      0xFFD700, 0xEEB422, 0xCD9B1D, 0x8B6914, // gold,goldenrod
      0xFF6347, 0xEE5C42, 0xCD4F39, 0x8B3626, // tomato
      0xFF4500, 0xEE4000, 0xCD3700, 0x8B2500, // OrangeRed
      0xFF0000, 0xEE0000, 0xCD0000, 0x8B0000, // red
      0xFF1493, 0xEE1289, 0xCD1076, 0x8B0A50, // DeepPink
      0xFF69B4, 0xEE6AA7, 0xCD6090, 0x8B3A62, // HotPink
      0xFF00FF, 0xEE00EE, 0xCD00CD, 0x8B008B, // magenta
      0xDA70D6, 0xC966C8, 0xAD5BAD, 0x763D76, // orchid
      0xFF83FA, 0xEE7AE9, 0xCD69C9, 0x8B4789, // plum
    ];
  }

  int randomRainbowColor() {
    return rainbowColors[Random().nextInt(rainbowColors.length)];
  }
}
