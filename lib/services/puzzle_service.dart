import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/puzzle.dart';

class PuzzleService {
  static const _importedNamesKey = 'imported_puzzle_names';
  static const _importedPathsKey = 'imported_puzzle_paths';

  Future<String> loadPuzzleContent(Puzzle puzzle) async {
    if (puzzle.content != null) return puzzle.content!;
    if (puzzle.isBuiltIn) return await rootBundle.loadString(puzzle.assetPath);
    return await File(puzzle.filePath!).readAsString();
  }

  Future<List<Puzzle>> loadImportedPuzzles() async {
    final prefs = await SharedPreferences.getInstance();
    final names = prefs.getStringList(_importedNamesKey) ?? [];
    final paths = prefs.getStringList(_importedPathsKey) ?? [];
    List<Puzzle> result = [];
    for (int i = 0; i < names.length && i < paths.length; i++) {
      if (await File(paths[i]).exists()) {
        result.add(Puzzle(
          name: names[i],
          displayName: names[i],
          difficulty: PuzzleDifficulty.unknown,
          filePath: paths[i],
        ));
      }
    }
    return result;
  }

  Future<void> saveImportedPuzzle(String name, String sourcePath) async {
    final dir = await getApplicationDocumentsDirectory();
    final dest = '${dir.path}/imported_$name.sdo';
    await File(sourcePath).copy(dest);

    final prefs = await SharedPreferences.getInstance();
    final names = prefs.getStringList(_importedNamesKey) ?? [];
    final paths = prefs.getStringList(_importedPathsKey) ?? [];
    names.add(name);
    paths.add(dest);
    await prefs.setStringList(_importedNamesKey, names);
    await prefs.setStringList(_importedPathsKey, paths);
  }

  Future<void> deleteImportedPuzzle(String name) async {
    final prefs = await SharedPreferences.getInstance();
    final names = prefs.getStringList(_importedNamesKey) ?? [];
    final paths = prefs.getStringList(_importedPathsKey) ?? [];
    int idx = names.indexOf(name);
    if (idx < 0) return;
    try {
      await File(paths[idx]).delete();
    } catch (_) {}
    names.removeAt(idx);
    paths.removeAt(idx);
    await prefs.setStringList(_importedNamesKey, names);
    await prefs.setStringList(_importedPathsKey, paths);
  }

  Future<void> saveGameProgress(String puzzleName, String sdoContent) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('progress_$puzzleName', sdoContent);
  }

  Future<String?> loadGameProgress(String puzzleName) async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('progress_$puzzleName');
  }

  Future<void> clearGameProgress(String puzzleName) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('progress_$puzzleName');
  }
}
