# core

The functions that touch no audio or display register: called from the main loop, the vertical blank and the keypad
handler. Their game meaning is not known yet; this page records how they connect (the cross references).

## Functions

- `func_A22D`: called each pass of the main loop (`func_A0A6`); calls `func_A371`, `func_A3C5`, `func_A3CF`,
  `func_B5CC`, `func_B5F3`, `func_B69C`; reads `D_B6ED`.
- `func_A371`: called from `func_A170`, `func_A22D`, `func_ABA1`, `func_B69C`; calls `func_B6DC`; writes the
  horizontal positions of players 0 and 1 (HPOSP0, HPOSP1).
- `func_A3C5`: called from `func_A22D`; 10 bytes.
- `func_A41A`: called from `func_A0A6` (when $0693 changes) and `func_A170`; calls `func_A5DD`, `func_A62A`; writes
  RAM from $3313 upward, where the copy table's entry 12 puts 507 bytes.
- `func_A5DD`, `func_A62D`, `func_A62A`: the chain `func_A41A` → `func_A5DD` → `func_A62D`, and `func_A62A`
  (3 bytes) from `func_A41A`; they share $0FF9 and $0FFA.
- `func_A77C`: 5 bytes, reached from `func_A6DD`; writes $0207, the high byte of VDSLST.
- `func_B5A7`, `func_B629`, `func_B659`: called only from the vertical blank `func_ABA1`.
- `func_B5CC`, `func_B5F3`: called from `func_A22D` and `func_ABA1` (`func_B5F3` also from `func_B61A`).
- `func_B61A`: called from `func_A0A6` and `func_A640`; calls `func_B5F3`.
- `func_B69C`: called from `func_A22D` and `func_A640`; calls `func_A371`.
- `func_B6AF`: called from `func_A170`; reads `D_B6ED`.
- `func_B6DC`: called from `func_A170`, `func_A371`, `func_ABA1`.

## Evidence

- The callers and callees: `reference/xrefs-index.json` (`xrefs_a52.py <fn>`).
- The label: no audio or display register in the function's own code (`a52.py names labels`, `docs/functions.tsv`).
