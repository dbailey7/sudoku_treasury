import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../models/sudoku_game.dart';
import '../models/puzzle.dart';
import '../services/sound_service.dart';
import '../services/puzzle_service.dart';
import '../widgets/sudoku_grid.dart';

// Steel-blue palette matching the original Ruby/Tk app
const Color kBgColor = Color(0xFF7A96B8);
const Color kCellColor = Color(0xFF8AAAD0);
const Color kHighlightColor = Color(0xFFAAC4E0);
const Color kSelectedBorderColor = Colors.red;
const Color kGivenColor = Color(0xFF1A2A4A);
const Color kEnteredColor = Color(0xFF0A0A0A);
const Color kStatusColor = Colors.red;
const Color kHeaderColor = Color(0xFF1A2A4A);
const Color kButtonColor = Color(0xFF6A88AA);
const Color kButtonTextColor = Colors.white;
const Color kActiveNumBtnColor = Color(0xFF00CCCC);
const Color kHighlightSameColor = Color(0xFFE8C84A); // amber/gold for Highlight Same

class GameScreen extends StatefulWidget {
  final Puzzle puzzle;
  final SoundService soundService;
  final PuzzleService puzzleService;

  const GameScreen({
    super.key,
    required this.puzzle,
    required this.soundService,
    required this.puzzleService,
  });

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen>
    with SingleTickerProviderStateMixin {
  final SudokuGame _game = SudokuGame();
  int? _selectedCell;
  int? _selectedNumber;
  bool _numBtnToggleOn = false; // "Clear Btn" mode
  bool _checkOn = false;
  bool _singlesOn = false;
  bool _hiddenSinglesOn = false;
  bool _pencilMarksOn = false;
  bool _forcedMovesOn = false;
  bool _nakedPairsOn = false;
  bool _highlightSameOn = false;
  String _statusMessage = '';
  bool _statusIsError = false;

  // Timer
  late DateTime _startTime;
  late Timer _clockTimer;
  String _elapsedDisplay = '00:00:00';
  String _currentTimeDisplay = '';

  // Rainbow flash
  bool _flashActive = false;
  Timer? _flashTimer;
  final List<Color> _cellFlashColors = List.filled(81, kCellColor);
  late AnimationController _flashController;

  @override
  void initState() {
    super.initState();
    _flashController = AnimationController(vsync: this);
    _startTime = DateTime.now();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _updateTime());
    });
    _loadPuzzle();
  }

  void _updateTime() {
    final now = DateTime.now();
    final elapsed = now.difference(_startTime);
    final h = elapsed.inHours.toString().padLeft(2, '0');
    final m = (elapsed.inMinutes % 60).toString().padLeft(2, '0');
    final s = (elapsed.inSeconds % 60).toString().padLeft(2, '0');
    _elapsedDisplay = '$h:$m:$s';
    final hour = now.hour % 12 == 0 ? 12 : now.hour % 12;
    final ampm = now.hour < 12 ? 'AM' : 'PM';
    _currentTimeDisplay =
        '$hour:${now.minute.toString().padLeft(2, '0')} $ampm';
  }

  Future<void> _loadPuzzle() async {
    try {
      String content =
          await widget.puzzleService.loadPuzzleContent(widget.puzzle);
      setState(() {
        _game.loadFromSdo(content);
        _statusMessage = '';
        _statusIsError = false;
        _selectedCell = null;
        _selectedNumber = null;
      });
    } catch (e) {
      setState(() {
        _statusMessage = 'Error loading puzzle: $e';
        _statusIsError = true;
      });
    }
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    _flashTimer?.cancel();
    _flashController.dispose();
    super.dispose();
  }

  void _onCellTapped(int cell) {
    setState(() {
      _statusMessage = '';
      if (_selectedCell == cell && _selectedNumber != null) {
        _tryEnterNumber(cell, _selectedNumber!);
        return;
      }
      _selectedCell = cell;
      if (_numBtnToggleOn && _selectedNumber != null) {
        _tryEnterNumber(cell, _selectedNumber!);
      }
    });
  }

  void _onCellLongPressed(int cell) {
    setState(() {
      _selectedCell = cell;
      _showPossibilities(cell);
    });
  }

  void _showPossibilities(int cell) {
    if (_game.cellValues[cell] != null) {
      _statusMessage = '';
      _statusIsError = false;
      return;
    }
    List<int> poss = _computePossibilitiesForDisplay(cell);
    String possStr = poss.isEmpty ? 'none' : poss.join(' ');
    int filled = _game.filledCount;
    int remaining = _game.remainingCount;
    _statusMessage =
        'Cells filled: $filled; Remaining: $remaining; Possibilities: $possStr';
    _statusIsError = false;
  }

  List<int> _computePossibilitiesForDisplay(int cell) {
    if (_forcedMovesOn) {
      int? forced = _game.forcedMoveForCell(cell);
      if (forced != null) return [forced];
    }
    if (_nakedPairsOn) {
      List<int>? np = _game.nakedPairsForCell(cell);
      if (np != null) return np;
    }
    return _game.possibleMovesForCell(cell);
  }

  void _onNumberPressed(int n) {
    setState(() {
      if (_selectedNumber == n) {
        // Toggle off
        _selectedNumber = null;
        if (_numBtnToggleOn) return;
      } else {
        _selectedNumber = n;
      }
      if (_selectedCell != null) {
        _tryEnterNumber(_selectedCell!, n);
      }
    });
  }

  void _tryEnterNumber(int cell, int num) {
    if (_game.givenCells[cell]) {
      _setStatus("That's a given cell — can't change it!", true);
      return;
    }
    String? conflict = _game.enterNumber(cell, num);
    if (conflict == null) {
      if (!_numBtnToggleOn) _selectedNumber = null;
      _statusMessage = '';
      _statusIsError = false;
      if (_singlesOn || _hiddenSinglesOn) _autoFillAssists();
      _checkVictory();
    } else if (conflict == 'given') {
      _setStatus("That's a given cell — can't change it!", true);
    } else {
      final article = (num == 8) ? 'an' : 'a';
      _setStatus('Sorry, $conflict already has $article "$num"!', true);
    }
  }

  void _setStatus(String msg, bool isError) {
    _statusMessage = msg;
    _statusIsError = isError;
  }

  // Runs naked singles, hidden singles, or both until no more are found.
  // Combined so that chains crossing both techniques resolve in one pass.
  void _autoFillAssists() {
    bool anyFilled = true;
    int nakedFilled = 0;
    int hiddenFilled = 0;
    while (anyFilled) {
      anyFilled = false;
      if (_singlesOn) {
        for (int cell = 0; cell < 81; cell++) {
          if (_game.cellValues[cell] != null) continue;
          final cands = _game.possibleMovesForCell(cell);
          if (cands.length == 1) {
            _game.enterNumber(cell, cands[0]);
            nakedFilled++;
            anyFilled = true;
          }
        }
      }
      if (_hiddenSinglesOn) {
        for (final entry in _game.findHiddenSingles()) {
          _game.enterNumber(entry.key, entry.value);
          hiddenFilled++;
          anyFilled = true;
        }
      }
    }
    final List<String> parts = [];
    if (nakedFilled > 0) parts.add('$nakedFilled naked single${nakedFilled == 1 ? "" : "s"}');
    if (hiddenFilled > 0) parts.add('$hiddenFilled hidden single${hiddenFilled == 1 ? "" : "s"}');
    if (parts.isNotEmpty) {
      _setStatus('Auto-filled: ${parts.join(", ")}.', false);
      _checkVictory();
    }
  }

  void _checkVictory() {
    if (_game.isSolved) {
      widget.soundService.playSuccess();
      _startRainbowFlash();
    }
  }

  void _startRainbowFlash() {
    _flashActive = true;
    _flashTimer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!mounted) return;
      setState(() {
        final rng = Random();
        int c = rng.nextInt(81);
        _cellFlashColors[c] =
            Color(0xFF000000 | SudokuGame().randomRainbowColor());
      });
    });
  }

  void _stopFlash() {
    _flashTimer?.cancel();
    _flashTimer = null;
    setState(() {
      _flashActive = false;
      _cellFlashColors.fillRange(0, 81, kCellColor);
    });
  }

  void _eraseCell() {
    if (_selectedCell == null) return;
    setState(() {
      bool erased = _game.eraseCell(_selectedCell!);
      if (!erased) _setStatus('Nothing to erase in that cell.', false);
    });
  }

  void _backup() {
    setState(() {
      bool ok = _game.backup();
      if (!ok) {
        _setStatus(
            _game.sudokuLoaded && _game.history.length <= _game.historyLoadStart
                ? "Uh, you're at the loading point now!"
                : "Um, you're at the very beginning now!",
            false);
      }
    });
  }

  void _confirmQuit() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Are you sure?'),
        content: const Text('Are you sure you want to quit?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('No, thank you.'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.pop(context); // back to puzzle library
            },
            child: const Text('Yes, please.'),
          ),
        ],
      ),
    );
  }

  void _resetBoard() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Really reset?'),
        content: const Text('Are you sure you want to reset?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("No, don't reset."),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              setState(() {
                _stopFlash();
                _loadPuzzle();
                _selectedCell = null;
                _selectedNumber = null;
              });
            },
            child: const Text('Yes, reset.'),
          ),
        ],
      ),
    );
  }

  void _saveGame() {
    showDialog(
      context: context,
      builder: (_) {
        final ctrl = TextEditingController(text: widget.puzzle.name);
        return AlertDialog(
          title: const Text('Save Sudoku ...'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter a name for saved game:'),
              const SizedBox(height: 8),
              TextField(controller: ctrl),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel save.'),
            ),
            TextButton(
              onPressed: () async {
                final name = ctrl.text.trim();
                if (name.isNotEmpty) {
                  await widget.puzzleService
                      .saveGameProgress(name, _game.toSdo());
                  if (mounted) {
                    Navigator.pop(context);
                    setState(
                        () => _setStatus('Game saved as "$name".', false));
                  }
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _loadGame() {
    showDialog(
      context: context,
      builder: (_) {
        final ctrl = TextEditingController(text: widget.puzzle.name);
        return AlertDialog(
          title: const Text('Load Sudoku ...'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('Enter name of game to load:'),
              const SizedBox(height: 8),
              TextField(controller: ctrl),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel load.'),
            ),
            TextButton(
              onPressed: () async {
                final name = ctrl.text.trim();
                if (name.isNotEmpty) {
                  final content = await widget.puzzleService
                      .loadGameProgress(name);
                  if (mounted) {
                    Navigator.pop(context);
                    if (content != null) {
                      setState(() {
                        _game.loadFromSdo(content);
                        _stopFlash();
                        _selectedCell = null;
                        _selectedNumber = null;
                        _setStatus('Game "$name" loaded.', false);
                      });
                    } else {
                      setState(
                          () => _setStatus('No saved game named "$name".', true));
                    }
                  }
                }
              },
              child: const Text('Load'),
            ),
          ],
        );
      },
    );
  }

  String get _infoText {
    int filled = _game.filledCount;
    int remaining = _game.remainingCount;
    return 'Cells filled: $filled;  Remaining: $remaining';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: Row(
                children: [
                  _buildLeftNumberButtons(),
                  Expanded(child: _buildCenterBoard()),
                  const SizedBox(width: 4),
                ],
              ),
            ),
            _buildBottomBar(),
          ],
        ),
      ),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: [
            const Icon(Icons.help, color: Colors.red, size: 24),
            const SizedBox(width: 8),
            const Text('How to Play',
                style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HelpSection('The Goal', 'Fill every cell in the 9×9 grid so that each row, each column, and each 3×3 box contains the digits 1–9 exactly once.'),
              _HelpSection('Selecting a Cell', 'Tap any cell to select it (it gets a red outline). Its row, column, and box are highlighted in light blue.'),
              _HelpSection('Entering a Number', 'First tap a number button (1–9) on the left, then tap a cell — or tap a cell first, then a number. The number is entered only if it doesn\'t conflict with the row, column, or box.'),
              _HelpSection('Long-Press for Possibilities', 'Long-press any empty cell to see which numbers are still possible for that cell, shown in the info line at the top.'),
              _HelpSection('Check On', 'When "Check On" is active, any digit you enter that is wrong for the solution is immediately shown in red with a pink cell background. Correct entries remain in the normal color. Use this to catch mistakes as you go without waiting until the end.'),
              _HelpSection('Singles On', 'When "Singles On" is active, any empty cell that has only one possible digit (a "naked single") is filled in automatically — both immediately when you turn it on and after each move you make. Chain reactions are handled too: if filling one single creates another, that one is filled as well, and so on until no more singles remain.'),
              _HelpSection('Hidden On', 'When "Hidden On" is active, the app scans every row, column, and box for digits that can only go in one cell within that unit — even if that cell appears to have several candidates. These "hidden singles" are filled in automatically. Can be used together with "Singles On" for even more powerful auto-solving; chain reactions between the two techniques are handled automatically.'),
              _HelpSection('Pencil On', 'When "Pencil On" is active, every empty cell displays its current candidates as small pencil-mark digits in a 3×3 layout (1–3 across the top, 4–6 in the middle, 7–9 across the bottom). The marks update instantly as you fill in cells. Use them to scan the board for patterns without having to long-press each cell individually.'),
              _HelpSection('Forced On / Pairs On', '"Forced On" narrows possibilities using row/column elimination — if only one number can go in a cell, it shows just that number.\n\n"Pairs On" uses the Naked Pairs technique — if two cells in a unit share the same two candidates, those digits are eliminated from other cells.'),
              _HelpSection('Highlight On', 'When "Highlight On" is active, tapping any number button (1–9) immediately turns all cells already containing that digit amber/gold. This lets you instantly see which rows, columns, and boxes already have that digit — and which still need it. Tap the number button again to remove the highlight.'),
              _HelpSection('Clear Bttn', 'Normally the number button deselects after use. Toggle "Clear Bttn" to "Keep Bttn" to keep the same number selected — useful for filling in many cells with the same digit.'),
              _HelpSection('Erase', 'Select a cell and press Erase to remove the number you entered. Given (pre-filled) cells cannot be erased.'),
              _HelpSection('Backup', 'Undoes your last move, one step at a time. Cannot undo past the original puzzle load point.'),
              _HelpSection('Save / Load', 'Save your in-progress game by name, and reload it later. The puzzle library also tracks your progress automatically.'),
              _HelpSection('Mute', 'Toggles the victory sound effect on and off.'),
              _HelpSection('Reset', 'Clears all your entered numbers and restarts the puzzle from scratch.'),
              _HelpSection('Victory!', 'When you fill in the last cell correctly, a rainbow color flash and a victory sound celebrate your win!'),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it!'),
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      color: kBgColor,
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Align with the grid by matching the number-button column width
          const SizedBox(width: 52),
          Expanded(
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Wanna play Sudoku?',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: kHeaderColor,
                      ),
                    ),
                    const SizedBox(width: 8),
                    GestureDetector(
                      onTap: _showHelp,
                      child: Container(
                        width: 26,
                        height: 26,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: const Text(
                          '?',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 1),
                Text(
                  widget.puzzle.displayName,
                  style: const TextStyle(
                    fontSize: 12,
                    fontStyle: FontStyle.italic,
                    color: kHeaderColor,
                  ),
                ),
                const SizedBox(height: 1),
                Text(
                  _infoText,
                  style: const TextStyle(fontSize: 12, color: kHeaderColor),
                ),
                if (_statusMessage.isNotEmpty)
                  Text(
                    _statusMessage,
                    style: TextStyle(
                      fontSize: 12,
                      color: _statusIsError ? kStatusColor : kHeaderColor,
                      fontStyle: FontStyle.italic,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Current: $_currentTimeDisplay',
                      style: const TextStyle(
                          fontSize: 10, color: Colors.black54),
                    ),
                    Text(
                      'Elapsed: $_elapsedDisplay',
                      style: const TextStyle(
                          fontSize: 10, color: Colors.black54),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 4), // match the right-side SizedBox in the board row
        ],
      ),
    );
  }

  Widget _buildLeftNumberButtons() {
    return Container(
      width: 52,
      padding: const EdgeInsets.symmetric(vertical: 4, horizontal: 4),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: List.generate(9, (i) {
          final n = i + 1;
          final isActive = _selectedNumber == n;
          return Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 2),
              child: SizedBox(
                width: 44,
                child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: isActive ? kActiveNumBtnColor : kButtonColor,
                foregroundColor: isActive ? Colors.black : kButtonTextColor,
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(4)),
                elevation: 2,
              ),
              onPressed: () => _onNumberPressed(n),
              child: Text(
                '$n',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold),
              ),
            ),
          ),
            ),
          );
        }),
      ),
    );
  }

  Widget _buildCenterBoard() {
    return Padding(
      padding: const EdgeInsets.all(4),
      child: SudokuGrid(
        game: _game,
        selectedCell: _selectedCell,
        selectedNumber: _selectedNumber,
        highlightSameOn: _highlightSameOn,
        checkOn: _checkOn,
        pencilMarksOn: _pencilMarksOn,
        flashColors: _flashActive ? _cellFlashColors : null,
        onCellTapped: _onCellTapped,
        onCellSecondaryTapped: _onCellLongPressed,
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      color: kBgColor,
      padding: const EdgeInsets.fromLTRB(4, 6, 4, 12),
      child: Row(
        children: [
          const SizedBox(width: 52), // align with grid (offset by number button column)
          Expanded(
            child: Column(
              children: [
          // Hint toggles row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _hintToggleBtn(
                label: _checkOn ? 'Check Off' : 'Check On',
                active: _checkOn,
                onPressed: () {
                  if (!_checkOn && _game.solution == null) {
                    setState(() => _setStatus(
                        'No solution available for this puzzle.', true));
                    return;
                  }
                  setState(() => _checkOn = !_checkOn);
                },
              ),
              const SizedBox(width: 8),
              _hintToggleBtn(
                label: _singlesOn ? 'Singles Off' : 'Singles On',
                active: _singlesOn,
                onPressed: () {
                  setState(() {
                    _singlesOn = !_singlesOn;
                    if (_singlesOn || _hiddenSinglesOn) _autoFillAssists();
                  });
                },
              ),
              const SizedBox(width: 8),
              _hintToggleBtn(
                label: _hiddenSinglesOn ? 'Hidden Off' : 'Hidden On',
                active: _hiddenSinglesOn,
                onPressed: () {
                  setState(() {
                    _hiddenSinglesOn = !_hiddenSinglesOn;
                    if (_singlesOn || _hiddenSinglesOn) _autoFillAssists();
                  });
                },
              ),
              const SizedBox(width: 8),
              _hintToggleBtn(
                label: _forcedMovesOn ? 'Forced Off' : 'Forced On',
                active: _forcedMovesOn,
                onPressed: () =>
                    setState(() => _forcedMovesOn = !_forcedMovesOn),
              ),
              const SizedBox(width: 8),
              _hintToggleBtn(
                label: _nakedPairsOn ? 'Pairs Off' : 'Pairs On',
                active: _nakedPairsOn,
                onPressed: () =>
                    setState(() => _nakedPairsOn = !_nakedPairsOn),
              ),
              const SizedBox(width: 8),
              _hintToggleBtn(
                label: _highlightSameOn ? 'Highlight Off' : 'Highlight On',
                active: _highlightSameOn,
                onPressed: () =>
                    setState(() => _highlightSameOn = !_highlightSameOn),
              ),
            ],
            ),
          ),
          const SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              _hintToggleBtn(
                label: _pencilMarksOn ? 'Pencil Off' : 'Pencil On',
                active: _pencilMarksOn,
                onPressed: () =>
                    setState(() => _pencilMarksOn = !_pencilMarksOn),
              ),
            ],
          ),
          const SizedBox(height: 6),
          // Action buttons row
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                _actionBtn(
                  widget.soundService.soundOn ? 'Mute' : 'Sound',
                  () => setState(
                      () => widget.soundService.soundOn = !widget.soundService.soundOn),
                ),
                _actionBtn(
                  _numBtnToggleOn ? 'Keep Bttn' : 'Clear Bttn',
                  () => setState(() => _numBtnToggleOn = !_numBtnToggleOn),
                ),
                _actionBtn('Erase', _eraseCell),
                _actionBtn('Backup', _backup),
                _actionBtn('Save', _saveGame),
                _actionBtn('Load', _loadGame),
                _actionBtn('Reset', _resetBoard),
                if (_flashActive) _actionBtn('Stop Flash', _stopFlash),
                _actionBtn('Quit', _confirmQuit),
              ],
            ),
          ),
        ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionBtn(String label, VoidCallback onPressed) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 3),
      child: ElevatedButton(
        style: ElevatedButton.styleFrom(
          backgroundColor: kButtonColor,
          foregroundColor: kButtonTextColor,
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          elevation: 2,
          minimumSize: const Size(60, 30),
        ),
        onPressed: onPressed,
        child: Text(label, style: const TextStyle(fontSize: 11)),
      ),
    );
  }

  Widget _hintToggleBtn(
      {required String label,
      required bool active,
      required VoidCallback onPressed}) {
    return ElevatedButton(
      style: ElevatedButton.styleFrom(
        backgroundColor: active ? const Color(0xFF2E8B57) : kButtonColor,
        foregroundColor: kButtonTextColor,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
        elevation: 2,
      ),
      onPressed: onPressed,
      child: Text(label, style: const TextStyle(fontSize: 12)),
    );
  }
}

class _HelpSection extends StatelessWidget {
  final String title;
  final String body;
  const _HelpSection(this.title, this.body);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title,
              style: const TextStyle(
                  fontWeight: FontWeight.bold, fontSize: 14)),
          const SizedBox(height: 3),
          Text(body, style: const TextStyle(fontSize: 13)),
        ],
      ),
    );
  }
}
