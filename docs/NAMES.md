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
| Globals the matched code reaches | 82 of 316 (234 placeholders, 0 awaiting evidence) |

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

## Globals

| Global | Address | Class | Evidence |
|---|---|---|---|
| `gBackgroundColour` | 0x0504 | anchored | DisplayListInterruptHandler2: its value stored to COLBK — checked: DisplayListInterruptHandler2 at $A71B: D_0504's value stored to COLBK |
| `gChannel1AudioControl` | 0x296F | anchored | DisplayListInterruptHandler13: its value stored to AUDC1 — checked: DisplayListInterruptHandler13 at $AB20: D_296F's value stored to AUDC1 |
| `gPlayer2HorizontalPosition_0682` | 0x0682 | anchored | DisplayListInterruptHandler3: its value stored to HPOSP2 — checked: DisplayListInterruptHandler3 at $A765: D_0682's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_0684` | 0x0684 | anchored | DisplayListInterruptHandler6: its value stored to HPOSP2 — checked: DisplayListInterruptHandler6 at $A7FB: D_0684's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_0692` | 0x0692 | anchored | DisplayListInterruptHandler1: its value stored to HPOSP2 — checked: DisplayListInterruptHandler1 at $A6FD: D_0692's value stored to HPOSP2 |
| `gPlayer2HorizontalPosition_0696` | 0x0696 | anchored | DisplayListInterruptHandler5: its value stored to HPOSP2 — checked: DisplayListInterruptHandler5 at $A7B3: D_0696's value stored to HPOSP2 |
| `gPlayerMissile2Colour_0520` | 0x0520 | anchored | DisplayListInterruptHandler3: its value stored to COLPM2 — checked: DisplayListInterruptHandler3 at $A771: D_0520's value stored to COLPM2 |
| `gPlayerMissile2Colour_0521` | 0x0521 | anchored | DisplayListInterruptHandler6: its value stored to COLPM2 — checked: DisplayListInterruptHandler6 at $A807: D_0521's value stored to COLPM2 |
| `gPlayerMissile2Colour_0522` | 0x0522 | anchored | DisplayListInterruptHandler5: its value stored to COLPM2 — checked: DisplayListInterruptHandler5 at $A7BF: D_0522's value stored to COLPM2 |
| `gPlayfield0Colour_0502` | 0x0502 | anchored | DisplayListInterruptHandler1: its value stored to COLPF0 — checked: DisplayListInterruptHandler1 at $A6F1: D_0502's value stored to COLPF0 |
| `gPlayfield0Colour_0508` | 0x0508 | anchored | DisplayListInterruptHandler2: its value stored to COLPF0 — checked: DisplayListInterruptHandler2 at $A732: D_0508's value stored to COLPF0 |
| `gPlayfield0Colour_050A` | 0x050A | anchored | DisplayListInterruptHandler4: its value stored to COLPF0 — checked: DisplayListInterruptHandler4 at $A795: D_050A's value stored to COLPF0 |
| `gPlayfield0Colour_0512` | 0x0512 | anchored | DisplayListInterruptHandler8: its value stored to COLPF0 — checked: DisplayListInterruptHandler8 at $A9FF: D_0512's value stored to COLPF0 |
| `gPlayfield0Colour_0515` | 0x0515 | anchored | DisplayListInterruptHandler9: its value stored to COLPF0 — checked: DisplayListInterruptHandler9 at $AA23: D_0515's value stored to COLPF0 |
| `gPlayfield0Colour_0518` | 0x0518 | anchored | DisplayListInterruptHandler10: its value stored to COLPF0 — checked: DisplayListInterruptHandler10 at $AA50: D_0518's value stored to COLPF0 |
| `gPlayfield0Colour_051B` | 0x051B | anchored | DisplayListInterruptHandler11: its value stored to COLPF0 — checked: DisplayListInterruptHandler11 at $AA6E: D_051B's value stored to COLPF0 |
| `gPlayfield1Colour_0506` | 0x0506 | anchored | DisplayListInterruptHandler2: its value stored to COLPF1 — checked: DisplayListInterruptHandler2 at $A726: D_0506's value stored to COLPF1 |
| `gPlayfield1Colour_0509` | 0x0509 | anchored | DisplayListInterruptHandler3: its value stored to COLPF1 — checked: DisplayListInterruptHandler3 at $A74A: D_0509's value stored to COLPF1 |
| `gPlayfield1Colour_050C` | 0x050C | anchored | DisplayListInterruptHandler4: its value stored to COLPF1 — checked: DisplayListInterruptHandler4 at $A79B: D_050C's value stored to COLPF1 |
| `gPlayfield1Colour_050D` | 0x050D | anchored | DisplayListInterruptHandler5: its value stored to COLPF1 — checked: DisplayListInterruptHandler5 at $A7C8: D_050D's value stored to COLPF1 |
| `gPlayfield1Colour_050E` | 0x050E | anchored | DisplayListInterruptHandler6: its value stored to COLPF1 — checked: DisplayListInterruptHandler6 at $A7E0: D_050E's value stored to COLPF1 |
| `gPlayfield1Colour_0513` | 0x0513 | anchored | DisplayListInterruptHandler8: its value stored to COLPF1 — checked: DisplayListInterruptHandler8 at $AA05: D_0513's value stored to COLPF1 |
| `gPlayfield1Colour_0516` | 0x0516 | anchored | DisplayListInterruptHandler9: its value stored to COLPF1 — checked: DisplayListInterruptHandler9 at $AA29: D_0516's value stored to COLPF1 |
| `gPlayfield1Colour_0519` | 0x0519 | anchored | DisplayListInterruptHandler10: its value stored to COLPF1 — checked: DisplayListInterruptHandler10 at $AA56: D_0519's value stored to COLPF1 |
| `gPlayfield1Colour_051C` | 0x051C | anchored | DisplayListInterruptHandler11: its value stored to COLPF1 — checked: DisplayListInterruptHandler11 at $AA74: D_051C's value stored to COLPF1 |
| `gPlayfield2Colour_0503` | 0x0503 | anchored | DisplayListInterruptHandler1: its value stored to COLPF2 — checked: DisplayListInterruptHandler1 at $A6F7: D_0503's value stored to COLPF2 |
| `gPlayfield2Colour_0507` | 0x0507 | anchored | DisplayListInterruptHandler2: its value stored to COLPF2 — checked: DisplayListInterruptHandler2 at $A72C: D_0507's value stored to COLPF2 |
| `gPlayfield2Colour_050B` | 0x050B | anchored | DisplayListInterruptHandler4: its value stored to COLPF2 — checked: DisplayListInterruptHandler4 at $A78F: D_050B's value stored to COLPF2 |
| `gPlayfield2Colour_0514` | 0x0514 | anchored | DisplayListInterruptHandler8: its value stored to COLPF2 — checked: DisplayListInterruptHandler8 at $AA0B: D_0514's value stored to COLPF2 |
| `gPlayfield2Colour_0517` | 0x0517 | anchored | DisplayListInterruptHandler9: its value stored to COLPF2 — checked: DisplayListInterruptHandler9 at $AA2F: D_0517's value stored to COLPF2 |
| `gPlayfield2Colour_051A` | 0x051A | anchored | DisplayListInterruptHandler10: its value stored to COLPF2 — checked: DisplayListInterruptHandler10 at $AA4A: D_051A's value stored to COLPF2 |
| `gPlayfield2Colour_051D` | 0x051D | anchored | DisplayListInterruptHandler11: its value stored to COLPF2 — checked: DisplayListInterruptHandler11 at $AA7A: D_051D's value stored to COLPF2 |
| `gPlayfield2Colour_0524` | 0x0524 | anchored | DisplayListInterruptHandler13: its value stored to COLPF2 — checked: DisplayListInterruptHandler13 at $AAA7: D_0524's value stored to COLPF2 |
| `gPlayfield3Colour_04FB` | 0x04FB | anchored | DisplayListInterruptHandler7: its value stored to COLPF3 — checked: DisplayListInterruptHandler7 at $A829: D_04FB's value stored to COLPF3 |
| `gPlayfield3Colour_0525` | 0x0525 | anchored | DisplayListInterruptHandler12: its value stored to COLPF3 — checked: DisplayListInterruptHandler12 at $AA8E: D_0525's value stored to COLPF3 |
| `gPointerHi_71` | 0x0071 | behavioural | func_A22D: pointer — checked: func_A22D at $A2D2 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_73` | 0x0073 | behavioural | func_A22D: pointer — checked: func_A22D at $A2B9 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_77` | 0x0077 | behavioural | func_B659: pointer — checked: func_B659 at $B65B reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_7B` | 0x007B | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $AC12 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_9B` | 0x009B | behavioural | func_B5A7: pointer — checked: func_B5A7 at $B5C9 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_9D` | 0x009D | behavioural | func_B5A7: pointer — checked: func_B5A7 at $B5B2 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_9F` | 0x009F | behavioural | func_A41A: pointer — checked: func_A41A at $A467 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_B9` | 0x00B9 | behavioural | func_A41A: pointer — checked: func_A41A at $A4BE reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_BB` | 0x00BB | behavioural | func_A41A: pointer — checked: func_A41A at $A4C8 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_BD` | 0x00BD | behavioural | func_A41A: pointer — checked: func_A41A at $A4B9 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_BF` | 0x00BF | behavioural | func_A41A: pointer — checked: func_A41A at $A4C3 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_C1` | 0x00C1 | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $AD1B reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_C3` | 0x00C3 | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $AD7F reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D1` | 0x00D1 | behavioural | func_A0A6: pointer — checked: func_A0A6 at $A0EB reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D3` | 0x00D3 | behavioural | func_A0A6: pointer — checked: func_A0A6 at $A0F1 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D5` | 0x00D5 | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $B01D reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D7` | 0x00D7 | behavioural | func_B629: pointer — checked: func_B629 at $B638 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_D9` | 0x00D9 | behavioural | func_A22D: pointer — checked: func_A22D at $A288 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_DB` | 0x00DB | behavioural | func_A22D: pointer — checked: func_A22D at $A28D reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_E1` | 0x00E1 | behavioural | DisplayListInterruptHandler13: pointer — checked: DisplayListInterruptHandler13 at $AAD8 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_E3` | 0x00E3 | behavioural | DisplayListInterruptHandler13: pointer — checked: DisplayListInterruptHandler13 at $AB33 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_E7` | 0x00E7 | behavioural | DisplayListInterruptHandler7: pointer — checked: DisplayListInterruptHandler7 at $A9C8 reads through it (hi byte of a zero-page pointer) |
| `gPointerHi_E9` | 0x00E9 | behavioural | DisplayListInterruptHandler7: pointer — checked: DisplayListInterruptHandler7 at $A9CD reads through it (hi byte of a zero-page pointer) |
| `gPointer_70` | 0x0070 | behavioural | func_A22D: pointer — checked: func_A22D at $A2D2 reads through it (lo byte of a zero-page pointer) |
| `gPointer_72` | 0x0072 | behavioural | func_A22D: pointer — checked: func_A22D at $A2B9 reads through it (lo byte of a zero-page pointer) |
| `gPointer_76` | 0x0076 | behavioural | func_B659: pointer — checked: func_B659 at $B65B reads through it (lo byte of a zero-page pointer) |
| `gPointer_7A` | 0x007A | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $AC12 reads through it (lo byte of a zero-page pointer) |
| `gPointer_9A` | 0x009A | behavioural | func_B5A7: pointer — checked: func_B5A7 at $B5C9 reads through it (lo byte of a zero-page pointer) |
| `gPointer_9C` | 0x009C | behavioural | func_B5A7: pointer — checked: func_B5A7 at $B5B2 reads through it (lo byte of a zero-page pointer) |
| `gPointer_9E` | 0x009E | behavioural | func_A41A: pointer — checked: func_A41A at $A467 reads through it (lo byte of a zero-page pointer) |
| `gPointer_B8` | 0x00B8 | behavioural | func_A41A: pointer — checked: func_A41A at $A4BE reads through it (lo byte of a zero-page pointer) |
| `gPointer_BA` | 0x00BA | behavioural | func_A41A: pointer — checked: func_A41A at $A4C8 reads through it (lo byte of a zero-page pointer) |
| `gPointer_BC` | 0x00BC | behavioural | func_A41A: pointer — checked: func_A41A at $A4B9 reads through it (lo byte of a zero-page pointer) |
| `gPointer_BE` | 0x00BE | behavioural | func_A41A: pointer — checked: func_A41A at $A4C3 reads through it (lo byte of a zero-page pointer) |
| `gPointer_C0` | 0x00C0 | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $AD1B reads through it (lo byte of a zero-page pointer) |
| `gPointer_C2` | 0x00C2 | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $AD7F reads through it (lo byte of a zero-page pointer) |
| `gPointer_D0` | 0x00D0 | behavioural | func_A0A6: pointer — checked: func_A0A6 at $A0EB reads through it (lo byte of a zero-page pointer) |
| `gPointer_D2` | 0x00D2 | behavioural | func_A0A6: pointer — checked: func_A0A6 at $A0F1 reads through it (lo byte of a zero-page pointer) |
| `gPointer_D4` | 0x00D4 | behavioural | VerticalBlankDeferredHandler: pointer — checked: VerticalBlankDeferredHandler at $B01D reads through it (lo byte of a zero-page pointer) |
| `gPointer_D6` | 0x00D6 | behavioural | func_B629: pointer — checked: func_B629 at $B638 reads through it (lo byte of a zero-page pointer) |
| `gPointer_D8` | 0x00D8 | behavioural | func_A22D: pointer — checked: func_A22D at $A288 reads through it (lo byte of a zero-page pointer) |
| `gPointer_DA` | 0x00DA | behavioural | func_A22D: pointer — checked: func_A22D at $A28D reads through it (lo byte of a zero-page pointer) |
| `gPointer_E0` | 0x00E0 | behavioural | DisplayListInterruptHandler13: pointer — checked: DisplayListInterruptHandler13 at $AAD8 reads through it (lo byte of a zero-page pointer) |
| `gPointer_E2` | 0x00E2 | behavioural | DisplayListInterruptHandler13: pointer — checked: DisplayListInterruptHandler13 at $AB33 reads through it (lo byte of a zero-page pointer) |
| `gPointer_E6` | 0x00E6 | behavioural | DisplayListInterruptHandler7: pointer — checked: DisplayListInterruptHandler7 at $A9C8 reads through it (lo byte of a zero-page pointer) |
| `gPointer_E8` | 0x00E8 | behavioural | DisplayListInterruptHandler7: pointer — checked: DisplayListInterruptHandler7 at $A9CD reads through it (lo byte of a zero-page pointer) |
| `gRandomNumber` | 0x0685 | anchored | VerticalBlankDeferredHandler: its value loaded from RANDOM — checked: VerticalBlankDeferredHandler at $AC30: D_0685's value loaded from RANDOM |
