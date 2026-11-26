# platform

The functions the BIOS enters (the start vector and the three interrupt handlers the game installs) and those that set
up the display hardware. Each label's evidence is in `docs/functions.tsv`; the registers come from the cross references.

## Functions

- `func_A000`: the start vector (GOCART $BFFE). It clears the hardware registers and zero page and runs the copy table
  `D_A066`, which fills RAM and writes the interrupt vectors at $0200.
- `func_A0A6`: reached from `func_A000`. It writes GRACTL, PMBASE, SKCTL and IRQEN, sets the display-list shadow to
  $0700 and runs the main loop (see `ARCHITECTURE.md`).
- `func_A170`: called from `func_A0A6` and `func_A640`; writes NMIEN and PRIOR and reads `D_B6ED`.
- `func_A640`: the keypad handler (VKYBDI); reads KBCODE only (STIMER shares its address and is never written).
- `func_A6DD`: the first display list interrupt (VDSLST); waits on WSYNC and writes the playfield colours, CHBASE
  and the positions of players 2 and 3, then points VDSLST at the second handler, $A70D (the chain: `ARCHITECTURE.md`).
- `func_ABA1`: the deferred vertical blank (VVBLKD), 2,566 bytes: the bulk of the per-frame work. Not matched yet,
  the one platform function left.

Five of the six are matched; each one's purpose line is in `docs/functions.tsv`.

## Evidence

- The start vector $A000: `DOSSIER.md`, `config/target.json`.
- The vectors: `func_A000`'s copy table entry 6 copies 10 bytes from $BBE3 to $0200 (VIMIRQ $FC03, VVBLKI $FCB8,
  VVBLKD $ABA1, VDSLST $A6DD, VKYBDI $A640), recorded in `config/atari5200-ca65/entries.json`.
- The hardware registers each function touches: `xrefs_a52.py <fn>` (`registers`); `PLATFORM.md` lists them by register.
