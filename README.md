# Tic-Tac-Toe — Formal Verification with SymbiYosys

## Overview

This is a formal verification project for a simple two-player tic-tac-toe design.
The verification — every assumption, assertion, and cover property in
`properties.sv`, the SymbiYosys setup (`bmc.sby`), and the verification plan —
is independent work, debugged through to a clean pass under bounded model
checking, cover, and full k-induction. `BUG_REPORT.md` documents each
verification-methodology bug found along the way, written directly from the
SymbiYosys log output and VCD trace files produced by the failing runs.

Formal verification was used instead of simulation because it mathematically
proves a property holds for every possible input sequence, not just a finite
set of test cases. For a small, well-defined design like this one, that gives
a real proof of correctness rather than confidence from testing.

## What's checked

The checker independently re-derives legality, win detection, and move-counting
from the board state — it does not trust the design's own internal logic for any
of these, so a bug in the design can't hide behind a matching bug in the checker.

See `VERIFICATION_PLAN.md` for the full list of assumptions, assertions, and cover
properties in plain English.

## Tools

- SystemVerilog (RTL + formal properties)
- SymbiYosys (SBY) with the `smtbmc` engine
- Three proof modes: `bmc` (bounded model checking), `cover` (reachability), and
  `prove` (k-induction — an unbounded proof)

## Running it

```
sby -f bmc.sby bmc
sby -f bmc.sby cover
sby -f bmc.sby prove
```

All three pass clean.


## Generated with Claude

- `tic_tac_toe.sv` — the RTL design
- The initial boilerplate for `properties.sv` (checker module skeleton)
