# unlabelled

Not a subsystem: the 15 functions the re-map of 2026-11-01 found in what had been the data blocks `D_A70D` and `D_A781`,
which carry no subsystem label yet. All but `func_AB8E` belong to the display list interrupt chain
(`ARCHITECTURE.md`, "The display list interrupt chain"); none is matched. The next name pass labels them, and this page
then gives way to the label pages.

## Functions

- `func_A70D`, `func_A73C`, `func_A781`, `func_A7A5`, `func_A7D2`: handlers 2 to 6 of the chain. After WSYNC each
  rewrites the playfield colours and the horizontal scroll (HSCROL); `func_A73C`, `func_A7A5` and `func_A7D2` also
  write the positions and colours of players 2 and 3, and `func_A70D` writes COLBK and DMACTL. Each stores the next
  handler's low byte to VDSLST.
- `func_A7D0`: 2 bytes, the `bne` to the shared tail `func_A77C` that ends `func_A7A5` and that `func_A7D2` branches
  to.
- `func_A814`: handler 7, 477 bytes; writes CHBASE, COLBK and COLPF3 and stores both bytes of the next vector itself.
- `func_A9F1`, `func_AA15`, `func_AA3C`, `func_AA60`: handlers 8 to 11; playfield colours and HSCROL, like 2 to 6.
- `func_AA84`: handler 12; writes COLBK and COLPF3.
- `func_AA37`: 5 bytes, the second shared tail (VDSLST+1, restore A, return from the interrupt), reached from
  `func_A9F1`, `func_AA3C`, `func_AA60` and `func_AA84` and fallen into by `func_AA15`.
- `func_AA9D`: the last handler, 241 bytes. It stores no vector; it writes POKEY's channels 1 to 3 (AUDF1, AUDF2,
  AUDC1-AUDC3: every access to those addresses is a store) and calls `func_AB8E`, `func_B61A` and `func_B6DC`.
- `func_AB8E`: 19 bytes, called only from `func_AA9D`; it touches no register.

## Evidence

- Each handler's VDSLST store and the high byte its tail stores: `config/atari5200-ca65/entries.json` (one entry per
  handler, with the addresses of the two stores) and the chain table of `runs/2026-11-01-012-map/map-table.md`.
- The registers, callers and callees: `xrefs_a52.py <fn>` (`reference/xrefs-index.json`). Where a GTIA or POKEY
  address has a read and a write register (HPOSP2 and M2PF, AUDF1 and POT0), the index names both; the opcodes in the
  image show every access these handlers make to them is a store.
- The shared tails: `ledger/families.json` (`func_A77C` and `func_AA37`).
