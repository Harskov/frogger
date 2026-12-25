# core

The functions that touch no audio or display register: called from the main loop, the vertical blank and the keypad
handler, and the short pieces of the display list interrupt chain. What each does is its purpose line in
`docs/functions.tsv`. This page records how they connect (the cross references) and what the matched code shows;
`func_A371`, which positions players 0 and 1, is on the platform page.

The groups the code shows:

- Drawing the playfield: `func_A41A` with its helpers `func_A5DD`, `func_A62A` and `func_A62D` fills nine rows of
  screen memory for the round in `D_0693` and repeats each line's first 48 bytes after it ("The rows", below).
  `func_B5CC` and `func_B5F3` draw a slot filled (codes $67-$6D) and empty ($60-$65), on the slot row's two lines 40
  bytes apart; `func_B61A` draws the five empty slots, and `func_A22D` picks one of the two shapes per slot by whether
  the slot holds $67.
- The players' images: `func_A371` clears players 0 and 1 and places them at row $CD; `func_B6AF` copies the same
  22-byte image (`D_B6ED`+$18A and $3072) into players 2 and 3; `func_A22D` draws five frames into players 0 and 1.
- Reading the screen: `func_B5A7` and `func_B629` take a row's line address from page $07, where the copy table puts
  the display list, and read the byte at (position - offset - the row's fine scroll) / 4 in it (the offset $19, or
  `D_3BC2` for `func_B629`). `func_B629` returns with Z set when the byte is $00 or $0D. The per-frame handler
  calls it with the offset $19 for the lost-try test of bands 1 to 5, which reads the character under the figure, and
  with $31 for the slot test, which reads the character to the left of the figure and compares it with $60 (both tests:
  `ARCHITECTURE.md`).
- The score and the resets: `func_B659` writes a player's score, the three decimal bytes at +$0C to +$0E of a state
  block, as six digits. `func_B69C` ends a game: it clears the tries `D_069B`, each block's saved tries (`D_0600`,
  `D_0620`) and `D_0078`, sets `gPointer_70` back to the first block and calls `func_A371`. `func_B6DC` resets the move
  input: the keypad's move `D_054F`, the hop's step count `D_0552`, the count of frames the trigger has been up
  (`D_052E`), and `D_0530`, which it sets so that the stick's next move waits for a new press of the trigger.

## The rows

`func_A41A` draws the nine rows from the top down (its counter `D_0FF7` runs 8 to 0 over the address table at
`D_B6ED`+$424, which lists the bottom row first, so entry 8, row 0's $1078, comes first). Rows are numbered here 0 to 8 from the top, the order of their scroll
bytes `D_0080`-`D_0088`. Each is two lines of 48 characters: a first gap, then runs with gaps between, their counts and
lengths taken per round from the tables at `D_3313`-`D_333B`. A gap is $00. In rows 0 to 4 `func_A5DD` puts the
code $0D at one end of each gap after the first; `func_B629` treats it as $00, and nothing writes a glyph for it.
Rows 0 to 4 are shown with the character set at $2000 and rows 5 to 8 with the set at $1C00 (`DisplayListInterruptHandler1`,
`DisplayListInterruptHandler7`), so the same code can be a different glyph in the two halves.

| Row | Band | Step | A run's codes, first line over second | Runs in rounds 0 to 4 |
|---|---|---|---|---|
| 0 | 1 | 1 | $46 $47 $48... $49 over $4A $4B $4C... $4D, 10 long; last, from round 1, an 8-long shape $5A-$5F $01 $02 over $03-$0A | 3, 2, 2, 1, 0; from round 1 also the shape |
| 1 | 2 | -1 | groups of triples $4E $4F $50 over $51 $52 $53; the last group is triples $54 $55 $56 over $57 $58 $59 | 2, 3, 3, 3, 2 groups (of 4 triples in round 0, then 2), and the last |
| 2 | 3 | 1 | $46-$4D as row 0, 18 long | 2, 1, 1, 1, 1 |
| 3 | 4 | 1 | $46-$4D as row 0, 8 long | 4, 3, 3, 3, 2 |
| 4 | 5 | -1 | groups of three triples $4E-$53; the last group is three triples $54-$59 | 2, 2, 2, 1, 1 groups, and the last |
| 5 | 7 | -1 | $5A $5B $5C over $5D $5E $5F | 4, 4, 4, 5, 5 |
| 6 | 8 | 1 or 2 | $05 $06 $07 over $08 $09 $0A | 1, 2, 2, 3, 4 |
| 7 | 9 | -1 | $5A-$5F as row 5 | 4, 4, 4, 4, 4 |
| 8 | 10 | 1 | $54 $55 $56 over $57 $58 $59 | 4, 4, 5, 5, 6 |

What the per-frame handler does with them (`ARCHITECTURE.md`, "The per-frame handler"): rows 0 to 4 carry the figure,
and the character under it decides the try: a gap loses it, the codes $46-$53 and $03-$0A and $5A-$5F are safe, $01
and $02 (the end of row 0's shape, two glyphs `DisplayListInterruptHandler7` animates) lose it, and $54-$59 loses it only in the one
animation step of eight that leaves the shape empty. In rows 5 to 8 no character is read: a try is lost when players
0 or 1 collide with playfield colours 0 to 2. `DisplayListInterruptHandler7` animates $4E-$53 (three steps) and $54-$59 (eight) in the
upper set and four glyphs of row 8's shape in the lower one.

### What the codes draw

The nine rows are ANTIC mode 4 lines (the display list's entries $54 and $D4), so a glyph is 4 pixels wide and 8 lines
high, and a pixel takes the background or one of three playfield colours. The glyphs' bytes are in `D_B6ED`: the start
routine copies the fixed ones into the two sets and `DisplayListInterruptHandler7` copies the animated ones at each step. The sizes, the
offsets and the step counts below are facts of the bytes. What a picture shows is a reading by eye, and every such
reading is marked (judged).

| Codes | Set | Bytes at `D_B6ED` | What they draw |
|---|---|---|---|
| $46-$49 over $4A-$4D | $2000 | +$5E8, 64 bytes | A long bar with rounded ends, its lower half the mirror of its upper half. The left end is in a second colour with a third inside it, and short dashes of that third colour lie along the bar. A log seen from the side, its cut end at the left (judged). The middle codes repeat to give the lengths 10, 18 and 8 |
| $4E-$50 over $51-$53 | $2000 | +$2B3, +$2D7, +$2FB: three steps of 6 lines for each column | An oval with a chequered pattern, a small rounded part at its left end and two short strokes on each long side, which change place over the three steps; the lower half mirrors the upper. A turtle seen from above, head to the left, paddling (judged). Each triple is one of them |
| $54-$56 over $57-$59 | $2000 | +$2A1, +$2C5, +$2E9, each 18 bytes before the table of $4E-$53: six pictures for the eight steps | Nothing, then a small centre with scattered dots, then a smaller oval with dots around it, then the three pictures of $4E-$53, and back through the two partial pictures. A turtle that goes under the water and comes up again (judged). The empty picture is the step in which these codes lose the try |
| $5A-$5F $01 $02 over $03-$0A | $2000 | +$628 (the last line of $5C, then $5D-$5F), +$5B8 ($03-$08), +$31B to +$342 (two steps of 5 lines for $01, $02, $09 and $0A) | One body 32 pixels wide, thin at the left and thicker to the right, with two short stubs below it and dashes along it. Its right end has two pictures: an upper and a lower part held apart with a row of dots between them, and the two parts closed. A crocodile seen from the side, tail to the left, opening and closing its jaws (judged). $01 and $02, which lose the try, are the upper part of that end in both steps |
| $5A-$5C over $5D-$5F | $1C00 | +$588, 48 bytes | A rounded body in one colour with a block of a second colour at each of its four corners and a third colour at both ends; the lower half mirrors the upper. A car seen from above, its wheels at the corners (judged). The picture does not show which way it faces |
| $05-$07 over $08-$0A | $1C00 | +$520, 48 bytes | A body that narrows to a point at the right, with a bar across its left end and four blocks at its corners, the left pair larger. A racing car seen from above, nose to the right (judged) |
| $54-$56 over $57-$59 | $1C00 | +$558, 48 bytes; +$315, six bytes for three steps of 6 frames | A solid body with a band of alternating stripes along its upper and lower edge, and at the right an open bracket joined to the body by a bar. The stripes shift at each step. A tracked vehicle seen from above with a blade at its right, a bulldozer, its tracks turning (judged) |

The readings are consistent with the rows' steps: every shape with a front has it at the right where the row's step
is positive (rows 0, 6 and 8) and at the left where it is -1 (the turtles of rows 1 and 4).

The slot row's glyphs are in the set at $2000 too (+$628, codes $5D-$75). The empty slot's $60-$65 draw an opening in
a speckled band of two colours, the texture of the row's fill $66: an alcove in a bank (judged). $60 and $67 are the
same glyph under two codes, so only the code tells a filled slot from an empty one. The filled slot's $68-$6D put a
small figure in the opening, two dots over a round body with a limb at each corner: a frog facing the viewer (judged).
The slot object's four codes from $6E draw a small shape in three colours with a wider part on each side of a narrow
middle: a winged insect, a fly (judged). The four from $72 draw a wedge that opens into an upper and a lower arm
toward the upper right: an animal's head with open jaws, a crocodile's (judged).

## Functions

- `func_A22D`: called each pass of the main loop (`func_A0A6`); calls `func_A371`, `func_A3C5`, `func_A3CF`,
  `func_B5CC`, `func_B5F3`, `func_B69C`; reads `D_B6ED`.
- `func_A3C5`: called from `func_A22D`; 10 bytes.
- `func_A41A`: called from `func_A0A6` (when $0693 changes) and `func_A170`; calls `func_A5DD`, `func_A62A`; writes
  RAM from $3313 upward, where the copy table's entry 12 puts 507 bytes.
- `func_A5DD`, `func_A62D`, `func_A62A`: the chain `func_A41A` → `func_A5DD` → `func_A62D`, and `func_A62A`
  (3 bytes) from `func_A41A`; they share $0FF9 and $0FFA.
- `func_A77C`: 5 bytes, the shared tail of the first six display list interrupt handlers (`DisplayListInterruptHandler1` to
  `DisplayListInterruptHandler6`); writes $0207, the high byte of VDSLST, and returns from the interrupt. Its label's evidence ("it
  touches no audio or display register") is in `docs/functions.tsv`.
- `func_A7D0`: 2 bytes, a branch to `func_A77C`: `DisplayListInterruptHandler5` falls into it, and `DisplayListInterruptHandler6` branches to it because
  `func_A77C` is 152 bytes behind its own branch, past a branch's reach.
- `func_AA37`: 5 bytes, the same tail for handlers 8 to 12 (`DisplayListInterruptHandler8` to `DisplayListInterruptHandler12`), out of `func_A77C`'s range.
- `func_AB8E`: 19 bytes, called only from `DisplayListInterruptHandler13`, for each entry of a tune's two lists; returns A plus `D_2873`
  times A/2. It turns a note's length into frames by the tune's factor: every length in the lists is even, so a unit
  is 3.5, 2 or 3 frames (`audio.md`, "The three tunes").
- `func_B5A7`, `func_B629`, `func_B659`: called only from the vertical blank `VerticalBlankDeferredHandler`.
- `func_B5CC`, `func_B5F3`: called from `func_A22D` and `VerticalBlankDeferredHandler` (`func_B5F3` also from `func_B61A`).
- `func_B61A`: called from `func_A0A6`, `KeyboardImmediateHandler` and `DisplayListInterruptHandler13`; calls `func_B5F3`.
- `func_B69C`: called from `func_A22D` and `KeyboardImmediateHandler`; calls `func_A371`.
- `func_B6AF`: called from `func_A170`; reads `D_B6ED`.
- `func_B6DC`: called from `func_A170`, `func_A371`, `DisplayListInterruptHandler13`, `VerticalBlankDeferredHandler`.

## Evidence

- The callers and callees: the `jsr`, `jmp` and branch operands in `src/code_A0A6.s`, `src/code_B6DC.s` and
  `src/code_A000.s`.
- The label: no audio or display register among the operands of the function's own code in `src/` (each function's
  reason is the evidence column of `docs/functions.tsv`).
- The rows: `func_A41A`'s loop over `D_0FF7` and the tables it reads; the display list the copy table puts at $0700,
  two lines per row, whose address operands `func_B629` finds through `D_B6ED`+$436; the 18 bytes at `D_B6ED`+$3F7,
  nine delays and nine steps (1, -1, 1, 1, -1, -1, 1, -1, 1), which `func_A170` copies to `D_0531`.
