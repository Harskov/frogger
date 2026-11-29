# platform

The functions the BIOS enters (the start vector and the three interrupt handlers the game installs) and those that set
up the display hardware. Each label's evidence is in `docs/functions.tsv`; the registers come from the cross references.

## Functions

- `func_A000`: the start vector (GOCART $BFFE). It clears the hardware registers and zero page and runs the copy table
  `D_A066`, which fills RAM and writes the interrupt vectors at $0200.
- `func_A0A6`: reached from `func_A000`. It writes GRACTL, PMBASE, SKCTL and IRQEN, sets the display-list shadow to
  $0700 and runs the main loop (see `ARCHITECTURE.md`).
- `func_A170`: called from `func_A0A6` and `func_A640`; writes NMIEN and PRIOR and reads `D_B6ED`.
- `func_A371`: called from `func_A170`, `func_A22D`, `func_ABA1`, `func_B69C`; calls `func_B6DC`; clears players 0
  and 1 and writes their horizontal positions (HPOSP0, HPOSP1).
- `func_A640`: the keypad handler (VKYBDI); reads KBCODE only (STIMER shares its address and is never written), and
  takes a key only when two frames have passed since the last keypad interrupt (`D_052F`).
- `func_A6DD`: the first display list interrupt (VDSLST); waits on WSYNC and writes the playfield colours, CHBASE
  and the positions of players 2 and 3, then points VDSLST at the second handler, `func_A70D` (the chain:
  `ARCHITECTURE.md`).
- `func_A70D`, `func_A73C`, `func_A781`, `func_A7A5`, `func_A7D2`, `func_A814`, `func_A9F1`, `func_AA15`, `func_AA3C`,
  `func_AA60`, `func_AA84`: handlers 2 to 12 of the chain. After WSYNC each sets its band's colours and, all but
  `func_A814` and `func_AA84`, its horizontal scroll (HSCROL); `func_A73C`, `func_A7A5` and `func_A7D2` also move
  players 2 and 3, `func_A70D` writes DMACTL and `func_A814` CHBASE. Each stores the next handler's low byte to
  VDSLST; `func_A814` stores both bytes itself. `func_A814` also runs six countdowns: one steps the slot object's
  timer `D_068C` every 240 frames, the others cycle animation frames into glyphs of both character sets and into the
  two 8-line shapes on players 2 and 3 (`core.md`, "The rows").
- `func_AA9D`: the last handler, 241 bytes. It stores no vector; after COLPF3 and COLPF2 it plays the sound on POKEY's
  channels 1 and 2 (`ARCHITECTURE.md`, "Sound"), calling `func_AB8E`, and `func_B6DC` and `func_B61A` when a sound
  with index 4 ends.
- `func_ABA1`: the deferred vertical blank (VVBLKD), 2,566 bytes: the bulk of the per-frame work (`ARCHITECTURE.md`, "The
  per-frame handler"). It reads TRIG0, CONSOL, RANDOM, the potentiometer shadows and the collision registers, writes the
  player and missile positions and POKEY channel 4, restarts the display list interrupt chain and leaves through the BIOS
  at $FCB2. The scrolling of the rows, the hop, the lost-try tests, the slots, the score and the three shapes on
  players 2 and 3 are all in it.

Each function's purpose line is in `docs/functions.tsv`.

## Evidence

- The start vector $A000: the header's last word, `src/data/D_BFFD.s`.
- The vectors: `func_A000`'s copy table entry 6 copies 10 bytes from $BBE3 to $0200 (VIMIRQ $FC03, VVBLKI $FCB8,
  VVBLKD $ABA1, VDSLST $A6DD, VKYBDI $A640), recorded in `config/atari5200-ca65/entries.json`.
- The hardware registers each function touches: the stores and loads in `src/code_A0A6.s` and `src/code_A000.s`;
  `PLATFORM.md` lists them by register.
