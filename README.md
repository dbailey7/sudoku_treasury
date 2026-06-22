# David's Sudoku Treasury

A Flutter cross-platform Sudoku app, converted from David's original Ruby/Tk program (~2006).

---

## How to Play

### The Goal
Fill every cell in the 9×9 grid so that each **row**, each **column**, and each **3×3 box** contains the digits 1–9 exactly once.

### Selecting a Cell
Tap any cell to select it. It gets a **red outline**, and its row, column, and 3×3 box are highlighted in light blue. These highlights show you which cells "see" the selected cell — i.e., cells that share a row, column, or box with it and therefore cannot contain the same number.

### Entering a Number
There are two ways:
1. Tap a **number button** (1–9) on the left, then tap a cell.
2. Tap a **cell** first, then tap a number button.

The number is entered only if it doesn't conflict with any cell in the same row, column, or box. If it does conflict, a message in the header tells you which unit (row, column, or grid) already has that number.

### Showing Possibilities for a Cell
You can ask the app to show which numbers are still valid for any empty cell:

- **On Windows/desktop:** **Right-click** the cell.
- **On Android/iOS/mobile:** **Long-press** the cell.

The possibilities are displayed in the info line at the top. This is the gateway to all Game Assist features — the assists refine what is shown when you invoke this action.

### The Buttons

| Button | What it does |
|---|---|
| **Mute / Sound** | Toggles the victory sound effect on and off. |
| **Clear Bttn / Keep Bttn** | Normally the selected number button clears after each entry. Toggle to "Keep Bttn" to keep the same number selected — handy for filling multiple cells with the same digit in a row. |
| **Erase** | Removes the number from the selected cell. Pre-filled ("given") cells cannot be erased. |
| **Backup** | Undoes your last move, one step at a time. Cannot go back past the original puzzle load. |
| **Save** | Saves your in-progress game under a name you choose. |
| **Load** | Reloads a previously saved game by name. |
| **Reset** | Clears all your entered numbers and restarts the puzzle from scratch (asks for confirmation). |
| **Quit** | Returns to the Puzzle Library (asks for confirmation). |

---

## Game Assist Buttons

The **Game Assist** buttons are optional helpers that narrow down your choices when you're stuck. They can be toggled on and off independently, and can be combined for even more powerful guidance.

### Forced On / Forced Off

**What it does:**
When **Forced On**, long-pressing an empty cell checks whether — taking into account the numbers already placed in the cell's row, column, and box — only **one specific digit** can possibly go there. If so, the possibilities display shows just that one digit instead of the full list.

**State: Off**
The possibilities display shows all digits not yet used in the cell's row, column, or box. No additional logic is applied. This is the "raw" possibility list.

**State: On**
Before showing the possibilities, the app applies a deeper elimination test. It checks the two *sibling* rows (the other two rows in the same box band) and the two *sibling* columns (the other two columns in the same box stack). If every one of those sibling units already contains the candidate digit — or the only cells where it could go are already occupied — then that candidate is **forced**: it's the only move that works for this cell. The display shows just that one digit.

**When to use it:** When you're stuck on a cell and want the app to tell you whether there's a logically certain answer waiting to be found.

---

### Pairs On / Pairs Off

**What it does:**
When **Pairs On**, long-pressing a cell applies the **Naked Pairs** technique before showing possibilities.

**Background — what is a Naked Pair?**
A Naked Pair is when exactly two empty cells in the same row, column, or box both have *exactly* the same two candidates (e.g., both can only be 3 or 7). Even though you don't know which cell gets the 3 and which gets the 7, you know for certain that 3 and 7 are "used up" by those two cells. Therefore, 3 and 7 can be eliminated as candidates from every *other* empty cell in that same unit.

**State: Off**
Possibilities are shown without Naked Pairs elimination applied.

**State: On**
When you long-press a cell, the app scans the cell's row, column, and box for Naked Pairs. If a Naked Pair is found that affects this cell's candidates, those paired digits are removed from the displayed possibilities — leaving you with a shorter, more accurate list.

**When to use it:** When you've applied basic elimination but a cell still shows multiple possibilities, and you suspect Naked Pairs logic might narrow it down further.

---

### Highlight Same On / Highlight Same Off

**What it does:**
When **H.Same On** is active, tapping any number button (1–9) causes every cell on the board already containing that digit to turn **amber/gold**. The highlight updates instantly as you switch between number buttons.

**State: Off**
Number buttons behave normally — selecting a number just readies it for entry. No extra highlighting occurs.

**State: On**
As soon as you tap a number button, the board immediately highlights all existing occurrences of that digit in amber/gold. This lets you instantly see:
- Which rows already have that digit (and therefore don't need it).
- Which rows are still missing it (and therefore must contain it somewhere).
- Which 3×3 boxes are already satisfied vs. still open for that digit.

Deselecting the number button (tap it again) removes the amber highlighting.

**When to use it:** Any time you want to scan the board for where a specific digit can still go. Particularly useful early in a puzzle when many cells are empty and you want to narrow down a digit's possible locations before committing to a cell.

---

### Using Game Assist Buttons in Combination

The Forced and Pairs assists can be toggled on together. When both are active:
1. **Naked Pairs** elimination is applied first, pruning the candidate list.
2. **Forced Move** logic is then applied to the pruned list.

The result can reveal forced moves that would not be visible from basic elimination alone — because the Naked Pairs step first removes "phantom" candidates that were masking the forced move.

---

## Planned Game Assist Features (Future)

The following additional Game Assist buttons are under consideration for future versions:

- **Check On** — flag any incorrectly entered number in real time (compares your entries against the puzzle's known solution).
- **Singles On** — automatically fills in any cell that has only one possible digit (a "naked single"), so you can focus your attention on the harder cells.
- **Hidden Singles** — identifies cells where a particular digit can only go in one place within a row, column, or box, even if the cell itself appears to have multiple candidates.
- **Pencil Marks** — displays small candidate digits inside each empty cell, like pencil marks on paper, so you can see all possibilities at a glance without long-pressing each cell individually.

---

## File Format: .sdo

Puzzle files use the `.sdo` format — a simple CSV where each line is:

```
cell_index,value
```

- `cell_index` is 0–80, counting left-to-right, top-to-bottom (row-major order).
- `value` is the digit 1–9.

Example (first three lines of a puzzle):
```
12,1
6,1
40,1
```

You can import your own `.sdo` files using the **Import** button in the Puzzle Library.

---

## Project Info

- **Language:** Dart
- **Framework:** Flutter 3.x
- **Original program:** Ruby/Tk, written by David Bailey (~2006)
- **Platforms:** Windows, Android (iOS pending)
- **Source:** `D:\dev\sudoku_treasury\`

---

## Developer Notes

This section is for development and testing purposes — not part of the end-user experience.

### Building and Running (Windows)

**Prerequisites:** Flutter SDK installed and on PATH; Visual Studio Build Tools with the C++ desktop workload.

**Standard build + launch workflow:**

```powershell
cd D:\dev\sudoku_treasury

# Always clean first to avoid MSBuild DLL lock errors
flutter clean && flutter build windows --debug

# Launch the compiled executable directly
Start-Process "build\windows\x64\runner\Debug\sudoku_treasury.exe"
```

> **Note:** Use the compiled `.exe` directly rather than `flutter run -d windows`.
> Hot-reload via `flutter run` has proven unreliable when launched as a background process from the terminal.

**To close the app before rebuilding** (if it's already running):

```powershell
Stop-Process -Name "sudoku_treasury" -ErrorAction SilentlyContinue
```

---

### Test Puzzles (Tests Tab in the Puzzle Library)

All test puzzles live in `assets/puzzles/` and are registered in `lib/models/puzzle.dart` with `category: PuzzleCategory.test`. They appear in the **Tests** tab of the Puzzle Library and are not visible to end users as a separate category.

#### Test: Success Sound (`test_success.sdo`)

**Purpose:** Verify that the victory sequence fires correctly — rainbow flash, random success sound, and the congratulations message.

**Setup:** 80 of 81 cells are pre-filled with a valid solution. One cell is left empty: **bottom-right corner (row 9, col 9)**. The answer is **9**.

**How to run:**
1. Open the **Tests** tab in the Puzzle Library.
2. Tap **Test: Success Sound**.
3. Tap the **9** button, then tap the empty cell in the bottom-right corner (or tap the cell first, then tap **9**).
4. The victory sequence should trigger immediately.

**Testing all six sounds:** Because the success sound is chosen randomly from `success1.wav`–`success6.wav`, run this scenario several times (use **Quit → Reset** or re-open the puzzle from the library each time) until you hear all six. Over six or so runs you will statistically hear each sound at least once.

---

#### Test: Forced Move (`test_forced_move.sdo`)

21 pre-filled cells. Target: dead-center cell (row 5, col 5). Raw candidates are {5, 9}; with **Forced On**, only {5} is shown. Right-click/long-press to verify.

#### Test: Naked Pairs (`test_naked_pairs.sdo`)

8 pre-filled cells. Cells at (r5,c5) and (r6,c5) form a {3,7} naked pair. Target cell (r6,c6) has raw candidates {3,5,7}; with **Pairs On**, only {5} is shown.

#### Test: Highlight Same (`test_highlight_same.sdo`)

27 pre-filled cells — exactly 3 of each digit 1–9. With **H.Same On**, tapping any number button should highlight exactly 3 cells in amber/gold.
