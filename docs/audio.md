# audio

POKEY's sound channels. One function is labelled audio; the deferred vertical blank `func_ABA1` also writes channel 4
(AUDF4, AUDC4) but carries the platform label as an interrupt handler.

## Functions

- `func_A3CF`: called from `func_A22D`, the keypad handler `func_A640` and the vertical blank `func_ABA1`; writes
  POKEY's channels 1 to 3 (AUDF1-AUDF3, AUDC1, AUDC2) and reads `D_B6ED`. Matched: it takes two pointers from
  `D_B6ED` by the index in X into $00E0 and $00E2, sets channels 1 and 2 to pure tone at volumes 5 and 3 and zeroes
  the frequencies of channels 1 to 3. The pointers are the sound's data: two lists of frequency and length pairs,
  which the last display list interrupt handler `func_AA9D` (platform label) steps once a frame (`ARCHITECTURE.md`,
  "Sound"). Which sound each index is is not known. `func_A22D` passes X = 2 (no tries left), the keypad handler
  `func_A640` X = 0 (a game starts) and `func_ABA1` X = 4 (all five slots filled).

Channel 4 is the per-frame handler's own. `func_ABA1` plays six effects on it, each started by a flag it clears:
`D_06F0` (a hop starts), `D_06F1` (the try's clock reaches 20), `D_06F2` (a slot is filled), `D_06F3` (the row-3
shape is taken) and `D_06F4` or `D_06F5`, which `func_A22D` sets for the lost try's two sequences.

## Evidence

- The label: `func_A3CF` stores to POKEY's AUDC1 at $A3F0 (`docs/functions.tsv`).
- The registers, callers and the lists' reader: `func_A3CF` and `func_AA9D` in `src/code_A0A6.s` (the `(D_00E0),y` and
  `(D_00E2),y` loads).
- Channel 4: the six blocks of `func_ABA1` from $B2BE to $B51B, each opening with a load of its flag and ending in
  stores to AUDF4 and AUDC4.
