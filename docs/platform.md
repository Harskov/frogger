# platform

The functions the BIOS enters (the start vector and the three interrupt handlers the game installs) and those that set
up the display hardware. Each label's evidence is in `docs/functions.tsv`; the registers come from the cross references.

## Functions

- `CartridgeStart`: the start vector (GOCART $BFFE). It clears the hardware registers and zero page and runs the copy table
  `D_A066`, which fills RAM and writes the interrupt vectors at $0200.
- `func_A0A6`: reached from `CartridgeStart`. It writes GRACTL, PMBASE, SKCTL and IRQEN, sets the display-list shadow to
  $0700 and runs the main loop (see `ARCHITECTURE.md`).
- `func_A170`: called from `func_A0A6` and `KeyboardImmediateHandler`; writes NMIEN and PRIOR and reads `D_B6ED`.
- `func_A371`: called from `func_A170`, `func_A22D`, `VerticalBlankDeferredHandler`, `func_B69C`; calls `func_B6DC`; clears players 0
  and 1 and writes their horizontal positions (HPOSP0, HPOSP1).
- `KeyboardImmediateHandler`: the keypad handler (VKYBDI); reads KBCODE only (STIMER shares its address and is never written), and
  takes a key only when two frames have passed since the last keypad interrupt (`D_052F`).
- `DisplayListInterruptHandler1`: the first display list interrupt (VDSLST); waits on WSYNC and writes the playfield colours, CHBASE
  and the positions of players 2 and 3, then points VDSLST at the second handler, `DisplayListInterruptHandler2` (the chain:
  `ARCHITECTURE.md`).
- `DisplayListInterruptHandler2`, `DisplayListInterruptHandler3`, `DisplayListInterruptHandler4`, `DisplayListInterruptHandler5`, `DisplayListInterruptHandler6`, `DisplayListInterruptHandler7`, `DisplayListInterruptHandler8`, `DisplayListInterruptHandler9`, `DisplayListInterruptHandler10`,
  `DisplayListInterruptHandler11`, `DisplayListInterruptHandler12`: handlers 2 to 12 of the chain. After WSYNC each sets its band's colours and, all but
  `DisplayListInterruptHandler7` and `DisplayListInterruptHandler12`, its horizontal scroll (HSCROL); `DisplayListInterruptHandler3`, `DisplayListInterruptHandler5` and `DisplayListInterruptHandler6` also move
  players 2 and 3, `DisplayListInterruptHandler2` writes DMACTL and `DisplayListInterruptHandler7` CHBASE. Each stores the next handler's low byte to
  VDSLST; `DisplayListInterruptHandler7` stores both bytes itself. `DisplayListInterruptHandler7` also runs six countdowns: one steps the slot object's
  timer `D_068C` every 240 frames, the others cycle animation frames into glyphs of both character sets and into the
  two 8-line shapes on players 2 and 3 (`core.md`, "The rows").
- `DisplayListInterruptHandler13`: the last handler, 241 bytes. It stores no vector; after COLPF3 and COLPF2 it plays the sound on POKEY's
  channels 1 and 2 (`ARCHITECTURE.md`, "Sound"), calling `func_AB8E`, and `func_B6DC` and `func_B61A` when a sound
  with index 4 ends.
- `VerticalBlankDeferredHandler`: the deferred vertical blank (VVBLKD), 2,566 bytes: the bulk of the per-frame work (`ARCHITECTURE.md`, "The
  per-frame handler"). It reads TRIG0, CONSOL, RANDOM, the potentiometer shadows and the collision registers, writes the
  player and missile positions and POKEY channel 4, restarts the display list interrupt chain and leaves through the BIOS
  at $FCB2. The scrolling of the rows, the hop, the lost-try tests, the slots, the score and the three shapes on
  players 2 and 3 are all in it.

Each function's purpose line is in `docs/functions.tsv`.

## Evidence

- The start vector $A000: the header's last word, `src/data/D_BFFD.s`.
- The vectors: `CartridgeStart`'s copy table entry 6 copies 10 bytes from $BBE3 to $0200 (VIMIRQ $FC03, VVBLKI $FCB8,
  VVBLKD $ABA1, VDSLST $A6DD, VKYBDI $A640), recorded in `config/atari5200-ca65/entries.json`.
- The hardware registers each function touches: the stores and loads in `src/code_A0A6.s` and `src/code_A000.s`;
  `PLATFORM.md` lists them by register.
