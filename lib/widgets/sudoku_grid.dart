import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../models/sudoku_game.dart';
import '../screens/game_screen.dart';

class SudokuGrid extends StatelessWidget {
  final SudokuGame game;
  final int? selectedCell;
  final int? selectedNumber;       // for Highlight Same
  final bool highlightSameOn;      // Highlight Same toggle
  final bool checkOn;              // Check On toggle
  final bool pencilMarksOn;        // Pencil Marks toggle
  final List<Color>? flashColors;
  final void Function(int cell) onCellTapped;
  final void Function(int cell) onCellSecondaryTapped; // right-click / long-press

  const SudokuGrid({
    super.key,
    required this.game,
    required this.selectedCell,
    required this.selectedNumber,
    required this.highlightSameOn,
    required this.checkOn,
    required this.pencilMarksOn,
    required this.onCellTapped,
    required this.onCellSecondaryTapped,
    this.flashColors,
  });

  Set<int> _highlightedCells(int cell) {
    Set<int> cells = {};
    int row = cell ~/ 9;
    int col = cell % 9;
    int gridNum = (row ~/ 3) * 3 + (col ~/ 3) + 1;
    for (int c = 0; c < 9; c++) { cells.add(row * 9 + c); }
    for (int r = 0; r < 9; r++) { cells.add(r * 9 + col); }
    for (int idx in SudokuGame.gCellHash[gridNum]!) { cells.add(idx); }
    return cells;
  }

  @override
  Widget build(BuildContext context) {
    final highlighted =
        selectedCell != null ? _highlightedCells(selectedCell!) : <int>{};

    return LayoutBuilder(
      builder: (context, constraints) {
        final size = math.min(constraints.maxWidth, constraints.maxHeight);
        return Center(
          child: SizedBox(
            width: size,
            height: size,
            child: GridView.builder(
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 9,
              ),
              itemCount: 81,
              itemBuilder: (_, index) => _buildCell(index, highlighted),
            ),
          ),
        );
      },
    );
  }

  Widget _buildCell(int index, Set<int> highlighted) {
    int row = index ~/ 9;
    int col = index % 9;

    // Determine background color
    Color bgColor;
    if (flashColors != null) {
      bgColor = flashColors![index];
    } else if (index == selectedCell) {
      bgColor = kHighlightColor.withAlpha(200);
    } else if (highlightSameOn &&
        selectedNumber != null &&
        game.cellValues[index] == selectedNumber) {
      // Highlight Same: amber/gold tint for matching digits
      bgColor = kHighlightSameColor;
    } else if (highlighted.contains(index)) {
      bgColor = kHighlightColor;
    } else {
      bgColor = kCellColor;
    }

    // Check On: flag wrong non-given entries
    final bool isWrong = checkOn &&
        !game.givenCells[index] &&
        game.cellValues[index] != null &&
        game.solution != null &&
        game.cellValues[index] != game.solution![index];

    if (isWrong && flashColors == null) bgColor = const Color(0xFFFFCDD2);

    Color textColor = isWrong
        ? Colors.red
        : (game.givenCells[index] ? kGivenColor : kEnteredColor);
    FontWeight fontWeight =
        game.givenCells[index] ? FontWeight.bold : FontWeight.normal;

    const double thick = 2.5;
    const double thin = 0.5;

    // Selected cell overrides with red outline
    if (index == selectedCell) {
      return GestureDetector(
        onTap: () => onCellTapped(index),
        onLongPress: () => onCellSecondaryTapped(index),
        onSecondaryTap: () => onCellSecondaryTapped(index),
        child: Container(
          decoration: BoxDecoration(
            color: bgColor,
            border: Border.all(color: kSelectedBorderColor, width: 2.0),
          ),
          child: _cellText(index, textColor, fontWeight),
        ),
      );
    }

    final border = Border(
      top:    BorderSide(color: Colors.black, width: (row % 3 == 0) ? thick : thin),
      left:   BorderSide(color: Colors.black, width: (col % 3 == 0) ? thick : thin),
      bottom: BorderSide(color: Colors.black, width: (row == 8)     ? thick : thin),
      right:  BorderSide(color: Colors.black, width: (col == 8)     ? thick : thin),
    );

    return GestureDetector(
      onTap: () => onCellTapped(index),
      onLongPress: () => onCellSecondaryTapped(index),
      onSecondaryTap: () => onCellSecondaryTapped(index),
      child: Container(
        decoration: BoxDecoration(color: bgColor, border: border),
        child: _cellText(index, textColor, fontWeight),
      ),
    );
  }

  Widget? _cellText(int index, Color textColor, FontWeight fontWeight) {
    if (game.cellValues[index] == null) {
      if (!pencilMarksOn || flashColors != null) return null;
      return _pencilMarks(index);
    }
    return Center(
      child: Text(
        '${game.cellValues[index]}',
        style: TextStyle(
          fontSize: 18,
          fontWeight: fontWeight,
          color: textColor,
        ),
      ),
    );
  }

  Widget _pencilMarks(int index) {
    final cands = Set<int>.from(game.possibleMovesForCell(index));
    return LayoutBuilder(
      builder: (context, constraints) {
        final markSize = constraints.maxWidth / 3;
        final fontSize = (markSize * 0.5).clamp(5.0, 9.0);
        return Wrap(
          children: List.generate(9, (i) {
            final d = i + 1;
            return SizedBox(
              width: markSize,
              height: markSize,
              child: Center(
                child: Text(
                  cands.contains(d) ? '$d' : '',
                  style: TextStyle(
                    fontSize: fontSize,
                    fontWeight: FontWeight.w600,
                    color: const Color(0xFF1A3A6A),
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }
}
