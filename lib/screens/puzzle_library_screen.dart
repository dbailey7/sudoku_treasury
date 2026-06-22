import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import '../models/puzzle.dart';
import '../services/puzzle_service.dart';
import '../services/sound_service.dart';
import '../services/puzzle_generator.dart';
import '../screens/game_screen.dart';

class PuzzleLibraryScreen extends StatefulWidget {
  final SoundService soundService;
  final PuzzleService puzzleService;

  const PuzzleLibraryScreen({
    super.key,
    required this.soundService,
    required this.puzzleService,
  });

  @override
  State<PuzzleLibraryScreen> createState() => _PuzzleLibraryScreenState();
}

class _PuzzleLibraryScreenState extends State<PuzzleLibraryScreen>
    with SingleTickerProviderStateMixin {
  List<Puzzle> _imported = [];
  late final TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadImported();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  Future<void> _loadImported() async {
    final list = await widget.puzzleService.loadImportedPuzzles();
    if (mounted) setState(() => _imported = list);
  }

  Future<void> _importSdo() async {
    FilePickerResult? result = await FilePicker.platform.pickFiles(
      type: FileType.any,
      allowMultiple: false,
    );
    if (result == null || result.files.single.path == null) return;
    final path = result.files.single.path!;
    final name = result.files.single.name;
    await widget.puzzleService.saveImportedPuzzle(name, path);
    await _loadImported();
    if (mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Imported $name')));
    }
  }

  Future<void> _deleteImported(Puzzle puzzle) async {
    await widget.puzzleService.deleteImportedPuzzle(puzzle.name);
    await _loadImported();
  }

  Future<void> _generatePuzzle() async {
    final difficulty = await showDialog<GeneratorDifficulty>(
      context: context,
      builder: (_) => SimpleDialog(
        title: const Text('Generate a Puzzle',
            style: TextStyle(fontWeight: FontWeight.bold)),
        children: [
          _diffChoice('Gentle', 'Easier — more given digits',
              GeneratorDifficulty.gentle, const Color(0xFF2E8B57)),
          _diffChoice('Moderate', 'Balanced challenge',
              GeneratorDifficulty.moderate, const Color(0xFF1565C0)),
          _diffChoice('Diabolical', 'Tough — fewer given digits',
              GeneratorDifficulty.diabolical, const Color(0xFFA32D2D)),
          SimpleDialogOption(
            onPressed: () => Navigator.pop(context),
            child: const Center(
                child: Text('Cancel', style: TextStyle(color: Colors.grey))),
          ),
        ],
      ),
    );
    if (difficulty == null || !mounted) return;

    // Show generating indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => const AlertDialog(
        content: Row(children: [
          CircularProgressIndicator(),
          SizedBox(width: 20),
          Text('Generating puzzle…'),
        ]),
      ),
    );

    // Generate off the event loop so the indicator renders
    final puzzle =
        await Future.microtask(() => PuzzleGenerator.generate(difficulty));

    if (!mounted) return;
    Navigator.pop(context); // dismiss indicator

    _openPuzzle(puzzle);
  }

  Widget _diffChoice(String label, String subtitle,
      GeneratorDifficulty diff, Color color) {
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, diff),
      child: Row(children: [
        Container(
          width: 12, height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label,
              style: TextStyle(fontWeight: FontWeight.bold, color: color)),
          Text(subtitle,
              style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      ]),
    );
  }

  void _showHelp() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Row(
          children: const [
            Icon(Icons.help, color: Colors.red, size: 24),
            SizedBox(width: 8),
            Text('How to Play', style: TextStyle(fontWeight: FontWeight.bold)),
          ],
        ),
        content: const SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _HelpSection('The Goal', 'Fill every cell in the 9×9 grid so that each row, each column, and each 3×3 box contains the digits 1–9 exactly once.'),
              _HelpSection('Selecting a Cell', 'Tap any cell to select it (it gets a red outline). Its row, column, and box are highlighted in light blue.'),
              _HelpSection('Entering a Number', 'Tap a number button (1–9) on the left, then tap a cell — or tap a cell first, then a number. The number is entered only if it doesn\'t conflict with the row, column, or box.'),
              _HelpSection('Long-Press for Possibilities', 'Long-press any empty cell to see which numbers are still possible for that cell, shown in the info line at the top.'),
              _HelpSection('Check On', 'When "Check On" is active, any digit you enter that is wrong for the solution is immediately shown in red with a pink cell background. Correct entries remain in the normal color. Use this to catch mistakes as you go without waiting until the end.'),
              _HelpSection('Singles On', 'When "Singles On" is active, any empty cell that has only one possible digit (a "naked single") is filled in automatically — both immediately when you turn it on and after each move you make. Chain reactions are handled too: if filling one single creates another, that one is filled as well, and so on until no more singles remain.'),
              _HelpSection('Hidden On', 'When "Hidden On" is active, the app scans every row, column, and box for digits that can only go in one cell within that unit — even if that cell appears to have several candidates. These "hidden singles" are filled in automatically. Can be used together with "Singles On" for even more powerful auto-solving; chain reactions between the two techniques are handled automatically.'),
              _HelpSection('Pencil On', 'When "Pencil On" is active, every empty cell displays its current candidates as small pencil-mark digits in a 3×3 layout (1–3 across the top, 4–6 in the middle, 7–9 across the bottom). The marks update instantly as you fill in cells. Use them to scan the board for patterns without having to long-press each cell individually.'),
              _HelpSection('Forced On / Pairs On', '"Forced On" narrows possibilities using row/column elimination — if only one number can go in a cell, it shows just that number.\n\n"Pairs On" uses the Naked Pairs technique — if two cells in a unit share the same two candidates, those digits are eliminated from other cells.'),
              _HelpSection('Highlight On', 'When "Highlight On" is active, tapping any number button (1–9) immediately turns all cells already containing that digit amber/gold. This lets you instantly see which rows, columns, and boxes already have that digit — and which still need it. Tap the number button again to remove the highlight.'),
              _HelpSection('Clear Bttn', 'Normally the number button deselects after use. Toggle to "Keep Bttn" to keep the same number selected — useful for filling many cells with the same digit.'),
              _HelpSection('Erase', 'Select a cell and press Erase to remove the number you entered. Given (pre-filled) cells cannot be erased.'),
              _HelpSection('Backup', 'Undoes your last move, one step at a time. Cannot undo past the original puzzle load point.'),
              _HelpSection('Save / Load', 'Save your in-progress game by name, and reload it later.'),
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

  void _openPuzzle(Puzzle puzzle) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => GameScreen(
          puzzle: puzzle,
          soundService: widget.soundService,
          puzzleService: widget.puzzleService,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final featured = Puzzle.builtInPuzzles
        .where((p) => p.category == PuzzleCategory.featured)
        .toList();
    final more = Puzzle.builtInPuzzles
        .where((p) => p.category == PuzzleCategory.more)
        .toList();
    final tests = Puzzle.builtInPuzzles
        .where((p) => p.category == PuzzleCategory.test)
        .toList();

    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kButtonColor,
        foregroundColor: Colors.white,
        title: const Text("David's Sudoku Treasury",
            style: TextStyle(fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
            icon: const Icon(Icons.casino_outlined),
            tooltip: 'Generate puzzle',
            onPressed: _generatePuzzle,
          ),
          IconButton(
            icon: const Icon(Icons.help_outline),
            tooltip: 'How to Play',
            onPressed: _showHelp,
          ),
          IconButton(
            icon: const Icon(Icons.upload_file),
            tooltip: 'Import .sdo file',
            onPressed: _importSdo,
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: Colors.white,
          labelColor: Colors.white,
          unselectedLabelColor: Colors.white60,
          tabs: const [
            Tab(text: "David's"),
            Tab(text: 'More'),
            Tab(text: 'Tests'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildFeaturedTab(featured),
          _buildMoreTab(more),
          _buildTestsTab(tests),
        ],
      ),
    );
  }

  Widget _buildFeaturedTab(List<Puzzle> puzzles) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _welcomeCard(),
        const SizedBox(height: 16),
        ...puzzles.map((p) => _featuredTile(p)),
      ],
    );
  }

  Widget _welcomeCard() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
      decoration: BoxDecoration(
        color: const Color(0xFF4A6FA5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white24, width: 1),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: const [
          Text(
            'Welcome to David\'s Sudoku Treasury!',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Three hand-picked puzzles — one for every mood. '
            'Start gently, work your way up, or dive straight '
            'into the Diabolical if you dare!',
            style: TextStyle(
              fontSize: 13,
              color: Colors.white70,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _featuredTile(Puzzle puzzle) {
    final diffColor = _difficultyColor(puzzle.difficulty);
    return Card(
      color: const Color(0xFF7A9CC8),
      margin: const EdgeInsets.only(bottom: 10),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ListTile(
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        title: Text(
          puzzle.displayName,
          style: const TextStyle(
              fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
        ),
        trailing: _diffBadge(puzzle.difficultyLabel, diffColor),
        onTap: () => _openPuzzle(puzzle),
      ),
    );
  }

  Widget _buildMoreTab(List<Puzzle> more) {
    final allMore = [...more, ..._imported];
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        if (allMore.isEmpty)
          const Padding(
            padding: EdgeInsets.all(24),
            child: Text('No puzzles here yet.\nUse the import button above.',
                style: TextStyle(color: Colors.white70),
                textAlign: TextAlign.center),
          )
        else ...[
          if (more.isNotEmpty) ...[
            _sectionHeader('Built-in'),
            ...more.map((p) => _puzzleTile(p, false)),
          ],
          if (_imported.isNotEmpty) ...[
            const SizedBox(height: 12),
            _sectionHeader('Imported'),
            ..._imported.map((p) => _puzzleTile(p, true)),
          ],
        ],
      ],
    );
  }

  Widget _buildTestsTab(List<Puzzle> tests) {
    return ListView(
      padding: const EdgeInsets.all(12),
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: Text(
            'Developer test puzzles — designed to verify each Game Assist feature.',
            style: const TextStyle(fontSize: 12, color: Colors.white60),
          ),
        ),
        ...tests.map((p) => _puzzleTile(p, false)),
      ],
    );
  }

  Widget _sectionHeader(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        title,
        style: const TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.bold,
            color: Colors.white70),
      ),
    );
  }

  Widget _puzzleTile(Puzzle puzzle, bool canDelete) {
    final diffColor = _difficultyColor(puzzle.difficulty);
    return Card(
      color: const Color(0xFF8AAAD0),
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
        title: Text(puzzle.displayName,
            style: const TextStyle(
                fontWeight: FontWeight.bold, color: Colors.white)),
        subtitle: Text(puzzle.name,
            style: const TextStyle(fontSize: 12, color: Colors.white70)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _diffBadge(puzzle.difficultyLabel, diffColor),
            if (canDelete) ...[
              const SizedBox(width: 8),
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    color: Colors.white70, size: 20),
                onPressed: () => _deleteImported(puzzle),
              ),
            ],
          ],
        ),
        onTap: () => _openPuzzle(puzzle),
      ),
    );
  }

  Widget _diffBadge(String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(label,
          style: const TextStyle(color: Colors.white, fontSize: 11)),
    );
  }

  Color _difficultyColor(PuzzleDifficulty d) {
    switch (d) {
      case PuzzleDifficulty.easy:
        return const Color(0xFF2E8B57);
      case PuzzleDifficulty.medium:
        return const Color(0xFF1565C0);
      case PuzzleDifficulty.hard:
        return const Color(0xFFA32D2D);
      case PuzzleDifficulty.test:
        return const Color(0xFF7B4EA0);
      case PuzzleDifficulty.unknown:
        return const Color(0xFF555555);
    }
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
