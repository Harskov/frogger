# audio

POKEY's sound channels. One function is labelled audio; the deferred vertical blank `func_ABA1` also writes channel 4
(AUDF4, AUDC4) but carries the platform label as an interrupt handler.

## Functions

- `func_A3CF`: called from `func_A22D`, the keypad handler `func_A640` and the vertical blank `func_ABA1`; writes
  POKEY's channels 1 to 3 (AUDF1-AUDF3, AUDC1, AUDC2) and reads `D_B6ED`. Matched: it takes two pointers from
  `D_B6ED` by the index in X into $00E0 and $00E2, sets channels 1 and 2 to pure tone at volumes 5 and 3 and zeroes
  the frequencies of channels 1 to 3. The pointers are presumably the sound's data, read elsewhere (probably by the
  vertical blank, unverified); which sound each index is is not known. `func_A22D` passes X = 2 and the keypad handler `func_A640` X = 0.

The last display list interrupt handler `func_AA9D` (not labelled yet, `unlabelled.md`) also writes channels 1 to 3.

## Evidence

- The label: `func_A3CF` stores to POKEY's AUDC1 at $A3F0 (`a52.py names labels`, `docs/functions.tsv`).
- The registers and callers: `xrefs_a52.py func_A3CF`.
