# Names and their evidence — Frogger

Every name in this repository that is not a placeholder, with the facts it stands on. A name is written only after a script has checked each cited fact against the code and every word of the name against those facts; this page lets anyone check them again. A placeholder (`func_00123456`, `unk_1C`, `D_00123456`) is a thing no checked fact names yet: it is better unnamed than named wrongly. Generated from the ledger at each publication; never edited by hand.

Classes of evidence:

- anchored — a fact in the artifact that carries the name (a string, an SDK prototype, a library symbol)
- propagated — a neighbour's checked name (a caller, a callee, a member assigned from another)
- behavioural — what the matched code demonstrably does (a mask test, a loop bound, a self-pointer); descriptive words only
- original — an identifier the artifact kept

| Named with checked evidence | Count |
|---|---|
| Game functions | 16 of 39 (23 placeholders, 0 awaiting evidence) |
| Functions, library included | 16 of 39 (23 placeholders, 0 awaiting evidence) |
| Types | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Members the matched code reaches | 0 of 0 (0 placeholders, 0 awaiting evidence) |
| Globals the matched code reaches | 0 of 316 (316 placeholders, 0 awaiting evidence) |

## Functions

| Function | Address or script | Class | Evidence |
|---|---|---|---|
| `CartridgeStart` | 0xA000 | anchored | the cartridge's start vector (GOCART) points at it — checked: the cartridge's start vector (GOCART) points at it |
| `KeyboardImmediateHandler` | 0xA640 | anchored | its address is stored to VKYBDI — checked: its address is stored to VKYBDI |
| `DisplayListInterruptHandler1` | 0xA6DD | anchored | its address is stored to VDSLST: routine 1 of the chain installed there — checked: its address is stored to VDSLST, routine 1 of the chain installed there |
| `DisplayListInterruptHandler2` | 0xA70D | anchored | its address is stored to VDSLST: routine 2 of the chain installed there — checked: its address is stored to VDSLST, routine 2 of the chain installed there |
| `DisplayListInterruptHandler3` | 0xA73C | anchored | its address is stored to VDSLST: routine 3 of the chain installed there — checked: its address is stored to VDSLST, routine 3 of the chain installed there |
| `DisplayListInterruptHandler4` | 0xA781 | anchored | its address is stored to VDSLST: routine 4 of the chain installed there — checked: its address is stored to VDSLST, routine 4 of the chain installed there |
| `DisplayListInterruptHandler5` | 0xA7A5 | anchored | its address is stored to VDSLST: routine 5 of the chain installed there — checked: its address is stored to VDSLST, routine 5 of the chain installed there |
| `DisplayListInterruptHandler6` | 0xA7D2 | anchored | its address is stored to VDSLST: routine 6 of the chain installed there — checked: its address is stored to VDSLST, routine 6 of the chain installed there |
| `DisplayListInterruptHandler7` | 0xA814 | anchored | its address is stored to VDSLST: routine 7 of the chain installed there — checked: its address is stored to VDSLST, routine 7 of the chain installed there |
| `DisplayListInterruptHandler8` | 0xA9F1 | anchored | its address is stored to VDSLST: routine 8 of the chain installed there — checked: its address is stored to VDSLST, routine 8 of the chain installed there |
| `DisplayListInterruptHandler9` | 0xAA15 | anchored | its address is stored to VDSLST: routine 9 of the chain installed there — checked: its address is stored to VDSLST, routine 9 of the chain installed there |
| `DisplayListInterruptHandler10` | 0xAA3C | anchored | its address is stored to VDSLST: routine 10 of the chain installed there — checked: its address is stored to VDSLST, routine 10 of the chain installed there |
| `DisplayListInterruptHandler11` | 0xAA60 | anchored | its address is stored to VDSLST: routine 11 of the chain installed there — checked: its address is stored to VDSLST, routine 11 of the chain installed there |
| `DisplayListInterruptHandler12` | 0xAA84 | anchored | its address is stored to VDSLST: routine 12 of the chain installed there — checked: its address is stored to VDSLST, routine 12 of the chain installed there |
| `DisplayListInterruptHandler13` | 0xAA9D | anchored | its address is stored to VDSLST: routine 13 of the chain installed there — checked: its address is stored to VDSLST, routine 13 of the chain installed there |
| `VerticalBlankDeferredHandler` | 0xABA1 | anchored | its address is stored to VVBLKD — checked: its address is stored to VVBLKD |
