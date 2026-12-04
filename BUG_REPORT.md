# Tic-Tac-Toe Formal Verification — Bug Report

Project: `properties.sv` checker bound into `tic_tac_toe.sv`, run via SymbiYosys (`bmc.sby`).

Summary: every issue below was found and fixed in the **verification environment** (`properties.sv`), not in the RTL (`tic_tac_toe.sv`). No RTL changes are required or recommended as a result of this verification effort. Pure typos (misspelled signal names, stray characters) are not listed individually below — only issues that reflect a real gap in the checker's logic or methodology.

---

## Bug 1 — Port direction conflict on `p0_ready`, `p1_ready`, `win`, `tie`

**Symptom:**
```
Warning: multiple conflicting drivers for tic_tac_toe.p0_ready:
  port p0_ready[0] of cell formal_properties_inst (properties)
  port Y[0] of cell $logic_and$tic_tac_toe.sv:35 ($logic_and)
...
ERROR: Found multiple drivers for \p0_ready.
```

**Cause:** In `properties.sv`, `p0_ready`, `p1_ready`, `win`, and `tie` were declared as `output` ports. Once `properties` was instantiated directly inside `tic_tac_toe` (connecting by name), both the DUT's own combinational logic (`assign p0_ready = ...`) and the checker's output port were trying to drive the same wire — two drivers on one net, which is illegal.

**Fix:** Changed these four ports on `properties` from `output` to `input`, since the checker only *observes* these DUT outputs, it doesn't produce them.

---

## Bug 2 — Undriven `p0_fire` / `p1_fire` inside the checker

**Symptom:**
```
Warning: Wire properties.p0_fire is used but has no driver.
Warning: Wire properties.p1_fire is used but has no driver.
...
BMC failed!
Assert failed in tic_tac_toe.formal_properties_inst: ap_no_double_fire
```

**Cause:** `p0_fire` and `p1_fire` were declared as local `logic` signals inside `properties.sv` but never given an `assign`. An undriven wire isn't fixed at 0 — the solver treats it as a free variable it can set to anything. So it was free to pick `p0_fire = 1` and `p1_fire = 1` simultaneously, breaking `ap_no_double_fire` for a reason that had nothing to do with a real design bug — the checker itself was incomplete.

**Fix:** Added the missing local definitions:
```systemverilog
assign p0_fire = p0_valid && p0_ready;
assign p1_fire = p1_valid && p1_ready;
```

---

## Bug 3 — Turn-switch assertion failed on a game-ending move

**Symptom:**
```
Assert failed in tic_tac_toe.formal_properties_inst: ap_p1_turn
Assert failed in tic_tac_toe.formal_properties_inst: ap_not_p0_turn
```

**Cause:** Two separate problems stacked on top of each other, found by pulling the raw `trace.vcd` from the `bmc_bmc` run directory and reading the signal values directly (not just the GTKWave view):

1. **Missing `!game_over` guard.** `ap_p1_turn` / `ap_not_p0_turn` asserted that a legal P0 move must always be followed by `p1_ready` going high and `p0_ready` going low. But in the failing trace, P0's move completed a row (cells 3, 4, 5) and won the game. When the game ends, the design correctly pulls *both* `p0_ready` and `p1_ready` low — nobody's turn comes next. The property didn't account for that case, so it failed on correct DUT behavior.
2. **No forced reset at step 0.** `properties.sv` never constrained the very first cycle, so BMC was free to start the proof from a completely unconstrained board — non-zero `p0_mask`/`p1_mask`, inconsistent `game_over`/`win` — instead of a real post-reset state. This widened the counterexample space to states the design can never actually reach.

**Fix:** Added a `!game_over` guard to both turn-switch checks, and forced reset to be active on cycle 0:
```systemverilog
// force a clean reset at the very first cycle
always @(*) if (!f_past_valid) assume(!rst_n);

// only check the turn switch while the game is still in progress
if ($past(p0_fire) && $past(legal) && !game_over) begin
    ap_p1_turn:     assert(p1_ready);
    ap_not_p0_turn: assert(!p0_ready);
end
if ($past(p1_fire) && $past(legal) && !game_over) begin
    ap_p0_turn:     assert(p0_ready);
    ap_not_p1_turn: assert(!p1_ready);
end
```

**Disposition:** Verification-environment gap, not an RTL bug — the DUT's behavior (dropping both `ready` signals when the game ends) is correct per spec; the property was incomplete.

---

## Bug 4 — Several properties didn't actually test what they claimed to (weak/incorrect properties)

Caught during review, not by a failing run — each of these either passed vacuously (true for a trivial reason unrelated to the design) or used the wrong logical operator, which would have let a real bug slip through undetected.

**4a. Tautological assertion on `turn`.**
Written as `turn_range: assert (turn <= 4'd8);`. `turn` is a single bit, so it can only ever be 0 or 1 — this passed regardless of whether the design was correct, since it's impossible for it to fail. Removed; it tested nothing.

**4b. Wrong operator for the "no cell owned by both players" check.**
First written as `assert (&(p0_mask ^ p1_mask));` — a reduction-AND of the XOR of the two masks. This demands that *every* bit differ between the masks, i.e. every cell already belongs to exactly one player — which is false on an empty board and fails immediately at reset, for a reason that has nothing to do with the actual invariant (no double ownership). Corrected to:
```systemverilog
ap_no_shared_cell: assert ((p0_mask & p1_mask) == 9'b0);
```
This only fires when a cell is actually claimed by both players, which is the real bug class being checked for.

**4c. Covers that didn't reference the condition they were supposed to prove reachable.**
- `cp_win_at_five_moves` was first written as just `cover((count >= 5))` with no reference to `win` at all — satisfied by any trace that runs past move 5, winner or not. Corrected to `cover((win != 2'b00) && (count == 5))`, which actually proves a win is reachable at the earliest possible move.
- `cp_tie_reached` was first written as `cover(count == 9)` with no reference to `tie` — satisfiable by a win landing on the 9th move instead of a real tie. Corrected to `cover(tie)` directly.
- `cp_no_shared_cell` was written as `cover((p0_mask & p1_mask) == 9'b0)` — true on an empty board at step 0, so it proved nothing beyond what the Bug 4b assert already guarantees. Removed.
- Two covers (`cp_two_occurances_of_p0`/`cp_two_occurances_of_p1`), meant to probe a player moving twice in a row, were checked and found to be permanently unreachable by construction — the turn-alternation assertions (see turn-switch properties) already guarantee this can never happen, so no cover could ever reach it. Removed as redundant rather than treated as a bug, since the "failure" here was expected and correctly explained by an existing proof, not a gap.

**Disposition:** All verification-environment issues. None of these reflect an RTL defect — they reflect checker logic that needed correcting so that passing results would mean something.

---

## Bug 5 — k-induction failure on `ap_move_count_balance` (unreachable starting state)

**Symptom:**
```
sby -f bmc.sby prove
...
engine_0 (smtbmc) returned pass for basecase
engine_0 (smtbmc) returned FAIL for induction
failed assertion tic_tac_toe.formal_properties_inst.ap_move_count_balance
```

**Cause:** By the time all BMC/cover properties were passing, the full property set was also run under k-induction (`prove` mode) to confirm it holds for a game of *any* length, not just within the bounded depth BMC checks. The base case passed (no bug reachable from reset within the checked depth), but the induction step failed.

This is a different kind of failure from a BMC counterexample: k-induction doesn't start from reset. It assumes the properties held for some unconstrained prior state and tries to prove they still hold one step later. Nothing in the checker tied the move-count difference (`$countones(p0_mask) - $countones(p1_mask)`) to the `turn` bit, so the induction step was free to invent an "unreachable" starting board — e.g. `turn == 0` (implying equal move counts) but `p0_mask` holding one more square than `p1_mask` anyway. Stepping forward one legal move from that invented state breaks `ap_move_count_balance`, even though no real game could ever reach that board.

**Fix:** Added a helper invariant explicitly tying `turn` to the move-count relationship, closing the gap the induction step was exploiting:
```systemverilog
if (turn == 1'd0) begin
    ap_turn_matches_counts_p0: assert ($countones(p0_mask) == $countones(p1_mask));
end
if (turn == 1'd1) begin
    ap_turn_matches_counts_p1: assert ($countones(p0_mask) == ($countones(p1_mask) + 1));
end
```

**Verification of fix:**
```
sby -f bmc.sby prove
...
engine_0 (smtbmc) returned pass for basecase
engine_0 (smtbmc) returned pass for induction
successful proof by k-induction.
DONE (PASS, rc=0)
```

**Disposition:** Verification-environment gap, not an RTL bug — the design always maintains this relationship by construction (turn only flips after a legal move updates exactly one mask); the checker just hadn't stated it as an explicit invariant, which k-induction requires to "remember" across an arbitrary prior state the way BMC doesn't need to.

---

## Final status — all three modes

The full property set (reset, handshake, turn alternation, out-of-range handling, no-shared-cell, win/tie consistency, move-count balance, win-only-with-real-line) passes under all three SymbiYosys modes:

```
sby -f bmc.sby bmc    -> DONE (PASS, rc=0)   — depth 10, no assertion failures
sby -f bmc.sby cover  -> DONE (PASS, rc=0)   — depth 20, every cover statement reached by name
sby -f bmc.sby prove  -> DONE (PASS, rc=0)   — depth 10, successful proof by k-induction
```

The k-induction pass (after the Bug 5 fix) means these properties are proven to hold for a tic-tac-toe game of *any* length, not merely within the depth BMC was bounded to.
