# Glossary

| Term | Meaning | Evidence |
|---|---|---|
| copy table | `D_A066`: the list of source, destination and length words `CartridgeStart` copies into RAM at power-on | `src/code_A000.s` |
| display list interrupt (DLI) | an interrupt ANTIC raises at a marked line of the display list; the BIOS jumps through VDSLST ($0206) | `DisplayListInterruptHandler1`, `config/atari5200-ca65/entries.json` |
| DLI chain | the 13 handlers that run in turn down the screen, each setting VDSLST to the next | `ARCHITECTURE.md`, `docs/platform.md` |
| shared tail | the 5-byte end of a DLI handler that stores VDSLST's high byte and returns from the interrupt (`func_A77C`, `func_AA37`) | `src/code_A0A6.s` |
| deferred vertical blank | the game's per-frame interrupt handler, entered through VVBLKD ($0204): `VerticalBlankDeferredHandler` | `CartridgeStart`'s copy table entry 6 |
| player-missile graphics | the GTIA's four 8-pixel players and four missiles, drawn from the pages at PMBASE | `func_A0A6` (PMBASE $24, GRACTL) |
| band | a stretch of 16 steps of the figure's vertical position that the per-frame handler tests the figure in, `D_3BBF` = (`D_0681` - $1B) / 16: 0 the slots, 1 to 5, 6, 7 to 10 | `VerticalBlankDeferredHandler` at $AFFE |
| row | one of the nine scrolled pairs of screen lines, 0 to 8 from the top (scroll bytes `D_0080`-`D_0088`): bands 1 to 5 and 7 to 10 | `func_A41A`, `VerticalBlankDeferredHandler` at $AC72, `docs/core.md` |
| run | a stretch of character codes `func_A41A` copies into a row between gaps of $00 | `func_A41A` |
| hop | the figure's move in four steps, 16 lines or 12 positions, while `D_0686` is set | `VerticalBlankDeferredHandler` at $ADB0-$AEF5 |
| slot object | the four codes from $6E or $72 shown in an empty slot for one 240-frame step | `VerticalBlankDeferredHandler` at $AF10 |
| round | `D_0693`, one more each time all five slots are filled, 0 to 4; it picks the playfield `func_A41A` draws | `VerticalBlankDeferredHandler` at $B0CA, `func_A0A6`'s loop |
| try | one of `D_069B`, 5 at a game's start; `D_0689` set means one is lost | `KeyboardImmediateHandler`, `func_A22D` |
| clock | `D_0691`, 120 units at the start of a try, one fewer every 16 frames; drawn as the bar after TIME, one pixel a unit | `VerticalBlankDeferredHandler` at $B180-$B209 |
| strip | the two unscrolled mode 6 lines between rows 4 and 5 (band 6), filled with the glyphs $03 and $04 | `func_A0A6`, the display list at $0700 |
| status lines | the two mode 6 lines at the bottom: TIME and the clock's bar, then 1UP, 2UP and the two scores | the display list at $0700, `func_B659` |
| state block | the bytes from $0600 or from $0620 that hold one player's tries, round, slots and score; `gPointer_70` points at the current one | `func_A170`, `func_A22D` |
| systematic name | a name with no evidence: `func_<addr>`, `D_<addr>` for data and RAM | `include/ram.inc` |
