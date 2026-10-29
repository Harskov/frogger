# audio

POKEY's sound channels. One function is labelled audio; the deferred vertical blank `func_ABA1` also writes channel 4
(AUDF4, AUDC4) but carries the platform label as an interrupt handler.

## Functions

- `func_A3CF`: called from `func_A22D`, the keypad handler `func_A640` and the vertical blank `func_ABA1`; writes
  POKEY's channels 1 to 3 (AUDF1-AUDF3, AUDC1, AUDC2) and reads `D_B6ED`. What it plays is not known yet.

## Evidence

- The label: `func_A3CF` stores to POKEY's AUDC1 at $A3F0 (`a52.py names labels`, `docs/functions.tsv`).
- The registers and callers: `xrefs_a52.py func_A3CF`.
