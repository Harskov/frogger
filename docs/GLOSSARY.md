# Glossary

| Term | Meaning | Evidence |
|---|---|---|
| copy table | `D_A066`: the list of source, destination and length words `func_A000` copies into RAM at power-on | `src/code_A000.s` |
| display list interrupt (DLI) | an interrupt ANTIC raises at a marked line of the display list; the BIOS jumps through VDSLST ($0206) | `func_A6DD`, `config/atari5200-ca65/entries.json` |
| DLI chain | the 13 handlers that run in turn down the screen, each setting VDSLST to the next | `ARCHITECTURE.md`, `docs/unlabelled.md` |
| shared tail | the 5-byte end of a DLI handler that stores VDSLST's high byte and returns from the interrupt (`func_A77C`, `func_AA37`) | `ledger/families.json` |
| deferred vertical blank | the game's per-frame interrupt handler, entered through VVBLKD ($0204): `func_ABA1` | `func_A000`'s copy table entry 6 |
| player-missile graphics | the GTIA's four 8-pixel players and four missiles, drawn from the pages at PMBASE | `func_A0A6` (PMBASE $24, GRACTL) |
| systematic name | a name with no evidence: `func_<addr>`, `D_<addr>` for data and RAM | `include/ram.inc`, K1 §4 |
