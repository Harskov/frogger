# core

The functions that touch no audio or display register: called from the main loop, the vertical blank and the keypad
handler, and the short pieces of the display list interrupt chain. What each does is its purpose line in
`docs/functions.tsv`. Their game meaning is mostly not known yet: this page records how they connect (the cross
references) and what the matched code shows; `func_A371`, which positions players 0 and 1, is on the platform page.

The groups the code shows:

- Drawing the playfield: `func_A41A` with its helpers `func_A5DD`, `func_A62A` and `func_A62D` fills nine rows of
  screen memory for the value in $0693 and repeats each line's first 48 bytes after it. `func_B5CC` and `func_B5F3`
  write two-row shapes of character codes ($67-$6D, $60-$65) 40 bytes apart; `func_B61A` draws `func_B5F3`'s shape
  five times along a row, and `func_A22D` picks one of the two shapes per slot by whether the slot holds $67.
- The players' images: `func_A371` clears players 0 and 1 and places them at row $CD; `func_B6AF` copies the same
  22-byte image (`D_B6ED`+$18A and $3072) into players 2 and 3; `func_A22D` draws five frames into players 0 and 1.
- Reading the screen: `func_B5A7` and `func_B629` take a row's line address from page $07, where `func_A0A6` puts the
  display list, and read the byte at (position - offset - the row's fine scroll) / 4 in it (the offset $19, or
  `D_3BC2` for `func_B629`). `func_B629` returns with Z set when the byte is $00 or $0D; the per-frame handler uses it
  for the slot test (offset $31, comparing with $60) and for the lost-try test of bands 1 to 5 (offset $19), both in
  `ARCHITECTURE.md`.
- The score and the resets: `func_B659` writes a player's score, the three decimal bytes at +$0C to +$0E of a state
  block, as six digits. `func_B69C` ends a game: it clears the tries `D_069B`, each block's saved tries (`D_0600`,
  `D_0620`) and `D_0078`, sets `D_0070` back to the first block and calls `func_A371`. `func_B6DC` clears the keypad's move `D_054F` and three
  other bytes.

## Functions

- `func_A22D`: called each pass of the main loop (`func_A0A6`); calls `func_A371`, `func_A3C5`, `func_A3CF`,
  `func_B5CC`, `func_B5F3`, `func_B69C`; reads `D_B6ED`.
- `func_A3C5`: called from `func_A22D`; 10 bytes.
- `func_A41A`: called from `func_A0A6` (when $0693 changes) and `func_A170`; calls `func_A5DD`, `func_A62A`; writes
  RAM from $3313 upward, where the copy table's entry 12 puts 507 bytes.
- `func_A5DD`, `func_A62D`, `func_A62A`: the chain `func_A41A` → `func_A5DD` → `func_A62D`, and `func_A62A`
  (3 bytes) from `func_A41A`; they share $0FF9 and $0FFA.
- `func_A77C`: 5 bytes, the shared tail of the first six display list interrupt handlers (`func_A6DD` to
  `func_A7D2`); writes $0207, the high byte of VDSLST, and returns from the interrupt. Its label's evidence ("it
  touches no audio or display register") is in `docs/functions.tsv`.
- `func_A7D0`: 2 bytes, a branch to `func_A77C`: `func_A7A5` falls into it, and `func_A7D2` branches to it because
  `func_A77C` is 152 bytes behind its own branch, past a branch's reach.
- `func_AA37`: 5 bytes, the same tail for handlers 8 to 12 (`func_A9F1` to `func_AA84`), out of `func_A77C`'s range.
- `func_AB8E`: 19 bytes, called only from `func_AA9D`; returns A plus A/2 times $2873, probably a sound's note length
  scaled for that sound (unverified).
- `func_B5A7`, `func_B629`, `func_B659`: called only from the vertical blank `func_ABA1`.
- `func_B5CC`, `func_B5F3`: called from `func_A22D` and `func_ABA1` (`func_B5F3` also from `func_B61A`).
- `func_B61A`: called from `func_A0A6`, `func_A640` and `func_AA9D`; calls `func_B5F3`.
- `func_B69C`: called from `func_A22D` and `func_A640`; calls `func_A371`.
- `func_B6AF`: called from `func_A170`; reads `D_B6ED`.
- `func_B6DC`: called from `func_A170`, `func_A371`, `func_AA9D`, `func_ABA1`.

## Evidence

- The callers and callees: the `jsr`, `jmp` and branch operands in `src/code_A0A6.s`, `src/code_B6DC.s` and
  `src/code_A000.s`.
- The label: no audio or display register in the function's own code (`a52.py names labels`, `docs/functions.tsv`).
