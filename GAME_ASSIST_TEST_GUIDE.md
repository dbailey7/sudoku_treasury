# Game Assist Test Guide

**David's Sudoku Treasury — Test Marathon Reference**

This guide covers all seven Game Assists. Each section uses its own dedicated
test puzzle, with step-by-step instructions written for a cold start. Use any
section independently, in any order, as a focused test or a future refresher.

---

## How to Open a Test Puzzle

1. Launch David's Sudoku Treasury.
2. Tap the **Puzzles** tab at the bottom.
3. Tap the **Tests** tab at the top of the Puzzle Library.
4. Tap the puzzle named for the test you want to run (purple **Test** badge).

---

## Test 1 — Check On

**Test puzzle:** `Test: Check On`

**What the board looks like:** 76 pre-filled cells (a nearly complete puzzle),
with 5 empty cells scattered across the board. The solver has already computed
the correct answer for every empty cell.

**What you are testing:** When **Check On** is active, any digit you enter that
contradicts the known solution is flagged immediately in red.

### Steps

1. Open **Test: Check On** from the Tests tab.
2. Verify that **Check On** is currently **off** (button is grey).
3. Tap an empty cell and enter any digit you like — right or wrong.
   - **Expected:** The digit appears in the normal color. No feedback yet.
4. Tap **Check On** (button turns green).
   - **Expected:** Any wrong entries you already made turn **red** with a
     **pink cell background**. Correct entries remain in the normal color.
5. Enter a wrong digit in another empty cell while Check On is active.
   - **Expected:** It turns red immediately as soon as it is entered.
6. Erase the wrong digit (select the cell, tap **Erase**).
   - **Expected:** The pink/red clears; the cell is empty again.
7. Enter the correct digit in that cell.
   - **Expected:** It appears in normal color — no red flag.
8. Tap **Check Off**.
   - **Expected:** All cells return to normal color regardless of correctness.

> **The 5 empty cells and their correct answers:**
> - Row 1, col 5 → **7**
> - Row 3, col 3 → **8**
> - Row 5, col 5 → **5**
> - Row 7, col 3 → **1**
> - Row 9, col 5 → **8**

### What this tells you in real play

Turn on Check On at any point in a real puzzle to get instant feedback on
every digit you enter. Wrong entries flag in red so you can erase and correct
them before they cascade into further mistakes.

---

## Test 2 — Singles On

**Test puzzle:** `Test: Singles On`

**What the board looks like:** 72 pre-filled cells — exactly one empty cell
per row (9 empty cells total). Every empty cell is a **naked single**: its
row has 8 of the 9 digits filled, leaving only one possible answer.

**What you are testing:** When **Singles On** is active, naked singles are
auto-filled immediately — and chain reactions (one fill creating another) are
handled automatically.

### Steps

1. Open **Test: Singles On** from the Tests tab.
2. Right-click / long-press any empty cell **without** Singles On active.
   - **Expected:** The info line shows `Possibilities: X` with exactly one
     digit — confirming each empty cell is already a naked single.
3. Tap **Singles On** (button turns green).
   - **Expected:** All 9 empty cells fill instantly. The status line reads
     **"Auto-filled: 9 naked singles."**
   - The puzzle is now complete and the **victory sequence fires**
     (rainbow flash + success sound).

> **Bonus test — chain reaction:**
> Tap **Quit**, re-open the puzzle, and manually enter just one of the 9
> digits yourself. If Singles On is active at the time, the remaining 8 may
> chain-fill automatically depending on which cell you filled first.

### What this tells you in real play

Turn on Singles On any time you want the app to handle the "easy" cells
automatically. It keeps running after every move you make, so newly created
naked singles are filled in without any extra effort.

---

## Test 3 — Hidden On (Hidden Singles)

**Test puzzle:** `Test: Hidden Singles`

**What the board looks like:** 33 pre-filled cells, 48 empty. This puzzle
is carefully constructed so that **zero naked singles exist** at the start —
every empty cell has two or more candidates. However, 7 **hidden singles**
are present: digits that can only go in one cell within a particular row,
column, or box.

**What you are testing:** Hidden On finds and fills digits that Singles On
misses — cases where a cell looks ambiguous but one of its candidates is
the only possible home for that digit in its unit.

### Steps

1. Open **Test: Hidden Singles** from the Tests tab.
2. Tap **Singles On** (button turns green).
   - **Expected:** Nothing fills. Status line stays blank.
   - This confirms there are no naked singles — Singles On has nothing to do.
3. Tap **Singles Off** (turn it back off).
4. Tap **Hidden On** (button turns green).
   - **Expected:** 7 cells auto-fill immediately. The status line reads
     **"Auto-filled: 7 hidden singles."**
5. Right-click / long-press one of the newly filled cells.
   - **Expected:** The info line confirms the digit matches the solution.

> **Bonus — combine both assists:**
> Reset the puzzle (tap **Reset → Yes, reset**). Toggle **both** Singles On
> and Hidden On. Watch the status line — it will report naked singles and
> hidden singles separately as they chain-fill together.

### What this tells you in real play

Hidden On is most useful after Singles On has run out of cells to fill.
Hidden singles often appear mid-puzzle when the board has enough filled
digits to pin a candidate to one location in a unit, even though the cell
itself still appears to have multiple options.

---

## Test 4 — Pencil On (Pencil Marks)

**Test puzzle:** `Test: Pencil Marks`

**What the board looks like:** 63 pre-filled cells, 18 empty — two empty
cells per row, spread across different columns so that each empty cell has
a different set of candidates.

**What you are testing:** When **Pencil On** is active, every empty cell
displays its candidates as small digits in a 3×3 mini-grid inside the cell.
The marks update live as you fill in cells.

### Steps

1. Open **Test: Pencil Marks** from the Tests tab.
2. Observe the board — 18 empty cells, each showing nothing.
3. Tap **Pencil On** (button turns green).
   - **Expected:** Each empty cell immediately shows tiny candidate digits
     arranged in a 3×3 layout:
     ```
     1  2  3
     4  5  6
     7  8  9
     ```
     Only valid candidates appear; the rest of the positions are blank.
4. Tap any number button (e.g., **3**) on the left panel.
   - **Expected:** Pencil marks update in real time — any cells where 3 is
     no longer valid (because you've selected it ready to enter) reflect the
     live board state.
5. Tap an empty cell to enter the digit.
   - **Expected:** That cell fills with the digit and its pencil marks
     disappear. Neighboring empty cells whose candidate lists changed update
     their pencil marks automatically.
6. Tap **Pencil Off**.
   - **Expected:** All pencil marks disappear; empty cells show blank again.

> **Bonus — combine with Highlight On:**
> With both **Pencil On** and **Highlight On** active, tap a number button.
> The matching filled cells turn amber/gold while the pencil marks show you
> exactly which empty cells could still receive that digit.

### What this tells you in real play

Pencil marks give you a full-board candidate overview at a glance — no need
to right-click / long-press each cell individually. Use them when scanning
for patterns (pairs, triples, hidden singles) across multiple cells at once.

---

## Test 5 — Highlight On

**Test puzzle:** `Test: Highlight Same`

**What the board looks like:** 27 pre-filled cells — exactly three of each
digit 1–9, spread evenly across the board. No solving required.

**What you are testing:** When **Highlight On** is active, tapping a number
button causes every cell already containing that digit to glow amber/gold.

### Steps

1. Open **Test: Highlight Same** from the Tests tab.
2. Tap **Highlight On** (button turns green).
3. Tap the **5** button on the left number panel.
   - **Expected:** Exactly 3 cells turn amber/gold (the three 5s). All other
     cells stay normal blue.
4. Tap **5** again to deselect it.
   - **Expected:** Amber disappears; board returns to normal.
5. Tap **9**.
   - **Expected:** The three 9s turn amber/gold.
6. Tap any empty cell.
   - **Expected:** That cell gets a red selection outline; amber highlighting
     for 9 remains (the number button is still selected).
7. Tap **Highlight Off**.
   - **Expected:** All amber disappears immediately.

### What this tells you in real play

Use Highlight On when scanning for where a specific digit can still go.
The amber glow shows which rows, columns, and boxes already have that digit
(satisfied), and which are still open (need it somewhere). Most useful early
in a puzzle when many cells are empty.

---

## Test 6 — Forced On

**Test puzzle:** `Test: Forced Move`

**What the board looks like:** 21 pre-filled cells in a deliberate pattern.
The board is mostly empty — this is intentional. The center cell (row 5,
col 5) has exactly two raw candidates ({5, 9}), and one of them is forced.

**What you are testing:** When **Forced On** is active, right-clicking
(Windows) or long-pressing (mobile) the center cell shows only the forced
digit, not the full raw candidate list.

### Steps

1. Open **Test: Forced Move** from the Tests tab.
2. **Without** Forced On active, right-click / long-press the **center cell**
   (row 5, col 5 — exact middle of the 9×9 grid).
   - **Expected:** `Possibilities: 5 9`
3. Tap **Forced On** (button turns green).
4. Right-click / long-press the **center cell** again.
   - **Expected:** `Possibilities: 5` — the 9 is gone.
5. **Why is 5 forced?** Rows 4 and 6 both contain a 5, blocking 5 from the
   center's sibling rows. Columns 4 and 6 both contain a 5, blocking 5 from
   the center's sibling columns. Therefore the center cell is the **only**
   possible home for 5 in its 3×3 box — making 5 forced.
6. Enter **5** into the center cell.
   - **Expected:** Accepted with no conflict.

### What this tells you in real play

Forced On is most powerful mid-to-late in a puzzle. Systematically right-click
/ long-press empty cells — any that show a single digit have a logically
certain answer you can enter immediately with confidence.

---

## Test 7 — Pairs On (Naked Pairs)

**Test puzzle:** `Test: Naked Pairs`

**What the board looks like:** Only 8 pre-filled cells — very sparse. The
puzzle is designed around a specific Naked Pair in column 5 and box 5.

**Key cells:**
- **Pair cell 1:** row 5, col 5 (center)
- **Pair cell 2:** row 6, col 5 (one row below center)
- **Target cell:** row 6, col 6 (one cell to the right of pair cell 2)

**What you are testing:** When **Pairs On** is active, the Naked Pair in
the shared column/box eliminates its digits from the target cell's candidates.

### Steps

1. Open **Test: Naked Pairs** from the Tests tab.
2. Right-click / long-press **Pair cell 1** (row 5, col 5).
   - **Expected:** `Possibilities: 3 7`
3. Right-click / long-press **Pair cell 2** (row 6, col 5).
   - **Expected:** `Possibilities: 3 7` (identical — this is the naked pair).
4. Right-click / long-press the **Target cell** (row 6, col 6) **without**
   Pairs On.
   - **Expected:** `Possibilities: 3 5 7`
5. Tap **Pairs On** (button turns green).
6. Right-click / long-press the **Target cell** again.
   - **Expected:** `Possibilities: 5` — 3 and 7 removed by the naked pair.
7. Tap **Pairs Off** and right-click the target cell once more.
   - **Expected:** `Possibilities: 3 5 7` — full list returns.

### What this tells you in real play

When two cells in a unit share exactly the same two candidates, those digits
are "locked up" — no other cell in that unit can be either of them. With
Pairs On, those phantom candidates are hidden automatically, leaving you
with a cleaner, more accurate possibility list.

---

## Combined Assists — Bonus Tests

Once comfortable with each assist individually, try them in combination
on a real puzzle.

### Check On + Pencil On
Open **David's Gentle**. Turn on both **Check On** and **Pencil On**.
Enter a few digits — some right, some deliberately wrong. Wrong entries
flag red; pencil marks in neighboring cells update live, narrowing your
options toward the correct solution.

### Singles On + Hidden On
Open **David's Moderate**. Toggle both **Singles On** and **Hidden On**.
As you enter digits, watch the status line — it will report both naked and
hidden singles as they chain-fill. The two techniques reinforce each other:
filling a hidden single can create a naked single, and vice versa.

### Forced On + Pairs On
Open **Extra Sudoku 149**. Play until roughly half the cells are filled.
Toggle both **Forced On** and **Pairs On**. Right-click empty cells
systematically — Naked Pairs pruning runs first, then Forced Move checks
the pruned list. This combination can reveal forced moves that neither
technique finds alone.

### Highlight On + Pencil On
Open any puzzle. Toggle both on. Tap a number button — filled cells with
that digit glow amber while the pencil marks show exactly which empty cells
could still receive it. A powerful visual pairing for digit-scanning.

---

## Quick Reference

| # | Assist | Button label | Test puzzle | Expected result with assist ON |
|---|---|---|---|---|
| 1 | Check On | Check On/Off | Test: Check On | Wrong entries → red text + pink background |
| 2 | Singles On | Singles On/Off | Test: Singles On | 9 naked singles auto-fill → victory |
| 3 | Hidden On | Hidden On/Off | Test: Hidden Singles | 7 hidden singles auto-fill (Singles On finds 0) |
| 4 | Pencil On | Pencil On/Off | Test: Pencil Marks | Tiny candidates shown in each empty cell |
| 5 | Highlight On | Highlight On/Off | Test: Highlight Same | 3 cells glow amber for each selected digit |
| 6 | Forced On | Forced On/Off | Test: Forced Move | Center cell shows `5` instead of `5 9` |
| 7 | Pairs On | Pairs On/Off | Test: Naked Pairs | Target cell shows `5` instead of `3 5 7` |

---

*David's Sudoku Treasury — Game Assist Test Guide — Updated 2026-06-19*
