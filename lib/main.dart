import 'package:flutter/material.dart';
import 'screens/puzzle_library_screen.dart';
import 'services/sound_service.dart';
import 'services/puzzle_service.dart';
import 'screens/game_screen.dart';

void main() {
  runApp(const SudokuTreasuryApp());
}

class SudokuTreasuryApp extends StatelessWidget {
  const SudokuTreasuryApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "David's Sudoku Treasury",
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF6A88AA)),
        useMaterial3: true,
      ),
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final SoundService _soundService = SoundService();
  final PuzzleService _puzzleService = PuzzleService();
  int _tabIndex = 0;

  @override
  void dispose() {
    _soundService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: kBgColor,
      body: IndexedStack(
        index: _tabIndex,
        children: [
          PuzzleLibraryScreen(
            soundService: _soundService,
            puzzleService: _puzzleService,
          ),
          _buildSettingsTab(),
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _tabIndex,
        backgroundColor: kButtonColor,
        selectedItemColor: kActiveNumBtnColor,
        unselectedItemColor: Colors.white70,
        onTap: (i) => setState(() => _tabIndex = i),
        items: const [
          BottomNavigationBarItem(
              icon: Icon(Icons.grid_on), label: 'Puzzles'),
          BottomNavigationBarItem(
              icon: Icon(Icons.settings), label: 'Settings'),
        ],
      ),
    );
  }

  Widget _buildSettingsTab() {
    return Scaffold(
      backgroundColor: kBgColor,
      appBar: AppBar(
        backgroundColor: kButtonColor,
        foregroundColor: Colors.white,
        title: const Text('Settings'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Text("David's Sudoku Treasury",
                style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Colors.white)),
            const SizedBox(height: 8),
            const Text('Version 1.0.0',
                style: TextStyle(color: Colors.white70)),
            const SizedBox(height: 32),
            StatefulBuilder(builder: (ctx, setS) {
              return SwitchListTile(
                title: const Text('Sound effects',
                    style: TextStyle(color: Colors.white)),
                value: _soundService.soundOn,
                onChanged: (v) => setS(() => _soundService.soundOn = v),
                activeThumbColor: kActiveNumBtnColor,
              );
            }),
          ],
        ),
      ),
    );
  }
}
