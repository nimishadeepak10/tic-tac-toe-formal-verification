# Tic-Tac-Toe — Formal Verification with SymbiYosys

## What this project is

This is a formal verification project for a simple two-player tic-tac-toe design.

The RTL (`tic_tac_toe.sv`) was generated with Claude. The verification — everything
else in this repo — is entirely my own work: the checker module (`properties.sv`),
the SymbiYosys setup (`bmc.sby`), the bug report, and the verification plan. I wrote
every assumption, assertion, and cover property myself, debugged every failure
myself, and brought the proof to a clean pass under bounded model checking,
cover, and full k-induction.

## Why formal, not simulation

Simulation can only run a finite number of test cases and can never guarantee a bug
isn't hiding in some case nobody thought to test. Formal verification mathematically
proves a property holds for *every* possible input sequence — not just the ones you
simulated. For a small, well-defined design like this one, that means a real proof
of correctness, not just confidence from testing.

## What's checked

The checker independently re-derives legality, win detection, and move-counting
from the board state — it does not trust the design's own internal logic for any
of these, so a bug in the design can't hide behind a matching bug in the checker.

See `VERIFICATION_PLAN.md` for the full list of assumptions, assertions, and cover
properties in plain English, and `BUG_REPORT.md` for the verification-methodology
bugs found and fixed along the way (property-writing mistakes, not RTL mistakes).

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
