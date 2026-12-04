# Verification Plan — Tic-Tac-Toe Formal Checker

This document describes, in plain English, what the formal checker (`properties.sv`)
assumes about the environment, what it proves about the design, and what it proves
is actually reachable. It does not repeat the SystemVerilog — see `properties.sv`
for the exact implementation of each item below.

## 1. Assumptions
Constraints placed on the environment (player inputs), not on the design itself.

1. After reset, the first real cycle must start clean: empty board, player 0's turn,
   no win, no tie, game not over.
2. If player 0 raised a valid move but wasn't given ready yet, their valid signal,
   row, and column must stay unchanged until the move is accepted.
3. Same as above, for player 1.

## 2. Assertions
Properties the design must satisfy on every cycle.

1. **One move at a time** — player 0 and player 1 can never both fire a move in the
   same cycle.
2. **No shared cell** — a cell marked as player 0's can never also be marked as
   player 1's, and vice versa.
3. **Win is never the invalid code** — win must never show both players winning at
   once; only "no winner," "player 0 won," or "player 1 won" are legal values.
4. **Move count can never exceed nine** — total moves made by both players together
   can never go above nine.
5. **Turns stay balanced** — the difference between player 0's move count and
   player 1's move count can only ever be zero or one; neither player can get two
   moves ahead.
6. **Turn always matches move counts (helper assertion)** — if it's player 0's turn,
   both players must have made the same number of moves; if it's player 1's turn,
   player 0 must have exactly one more move than player 1.
   *Why this exists:* this is a helper property, added specifically to support
   k-induction proof. Bounded checking alone always starts from a real reset, so it
   never needs this link spelled out. Induction, however, must also hold starting
   from an arbitrary assumed state, so without this helper the prover could imagine
   an impossible state (e.g., player 0's turn but unequal move counts) and falsely
   report a failure.
7. **A win needs at least five moves** — the earliest a win can be flagged is after
   five total moves.
8. **A tie needs exactly nine moves** — a tie can only be true once the board is
   completely full.
9. **A claimed win must have a real three-in-a-row** — if the win signal says
   player 0 (or player 1) won, that player's own line must actually exist on the
   board. This is checked independently, using a win-line check written fresh from
   the board layout, rather than trusting the design's own win-detection logic.
10. **Once the game is over, nothing changes again** — game-over, both players'
    boards, the win signal, and the tie signal must all stay frozen from that point
    on.
11. **Turns alternate correctly** — after player 0 makes a legal move and the game
    isn't over, it must become player 1's turn (not still player 0's); the same
    holds in the other direction.
12. **Illegal moves change nothing** — if a move was out of range, both players'
    boards and the turn must stay exactly as they were.
13. **Game-over must mean something** — whenever the game is over, either player 0
    won, player 1 won, or it's a tie; it can never be game-over with none of those
    true.

## 3. Cover Properties
Properties proving that key situations are actually reachable, not just that
nothing goes wrong if they happen.

1. A single move can occur without a double-fire.
2. The turn can pass from player 0 to player 1.
3. The turn can pass from player 1 to player 0.
4. An out-of-range move attempt can actually occur.
5. Player 1 can win.
6. Player 0 can win.
7. A win can happen at exactly five moves.
8. The game can reach game-over.
9. The game can stay in game-over for more than one cycle.
10. The board can fill up completely (nine moves).
11. A tie can actually be reached.
12. A real three-in-a-row can be reached for player 0's win.
13. A real three-in-a-row can be reached for player 1's win.
