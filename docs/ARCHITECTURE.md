# Architecture

Frogger is an 8 KB Atari 5200 cartridge on one linear chip ($A000-$BFFF). Its header marks it a diagnostic cartridge
($FF at $BFFD), so the BIOS starts it at once through the start vector $A000, without its own title screen (the header's
last three bytes, `src/data/D_BFFD.s`). What follows is read from the traced code (`docs/CODE-MAP.md`) and the matched
source in `src/`. Nothing here goes beyond what the code shows; each matched function's purpose line is in `docs/functions.tsv`.

## Boot

`CartridgeStart` (the start vector) clears the hardware registers and zero page, then runs a copy table, `D_A066`. The table
holds three source addresses, then a destination and a length for each of 14 entries, and each entry copies length+1
bytes. Entry 0 fills $0100-$3FFF with one byte. The later entries copy into RAM, among them 76 bytes to $0700 and
10 bytes to the BIOS's interrupt vectors at $0200 (see below). It then falls into `func_A0A6`.

`func_A0A6` builds RAM tables: a bit-reversed byte table at $2980 and a BCD sequence at $3BD0. It turns on player-missile
graphics (GRACTL, PMBASE $24) and points the BIOS's display-list shadow SDLSTL/SDLSTH ($05/$06) at $0700, where the copy
table put 76 bytes. It sets SDMCTL ($07) and SKCTL, calls `func_A170`, enables the keypad interrupt ($40 into POKMSK and
IRQEN) and enters its main loop.

## The main loop

`func_A0A6` loops forever. Each pass calls `func_A22D`, then compares the round counter `D_0693` with its copy
`D_3299`. The per-frame handler adds one to `D_0693` when all five slots are filled (below). When the two differ, the
loop keeps the new value; at 5 it adds a try (`inc D_069B`) and starts again at 0, so the counter runs 0 to 4. From 2
on it also stores the value in `D_069E`, which only a game's start clears (`func_A170`): once set, that byte lets two
of the shapes on players 2 and 3 appear (below). The loop then calls `func_A41A`, which redraws the playfield rows for
that round from the row-address table at `D_B6ED`+$424 (what the rows hold: `core.md`, "The rows"); the display list
interrupts take some of their colours from tables indexed by it too.

`D_069B` holds the tries: a game starts with 5 (the keypad handler, below), the round's wrap adds one, and `DisplayListInterruptHandler7`
draws one mark per try after the first. `func_A22D` returns at once unless `D_0689` is set, which every lost-try path
of the per-frame handler does. It then draws five frames into players 0 and 1 with pauses (`func_A3C5`), from one of
two sequences that `D_068A` picks, and takes one try. With `D_0074` set and tries left in the other block, it exchanges
the two state blocks that `gPointer_70` and `gPointer_72` point at ($0600 and $0620: the tries, the round, the slots and more);
otherwise, with tries left, it puts the figure back through `func_A371`; with none, it starts tune 2 (`func_A3CF`) and
ends the game through `func_B69C`. So `D_0074` is set in a two-player game, and each of the two blocks holds one player's
state.

`func_A170` resets the play state (the keypad handler calls it too) and is the routine that enables the display list
and vertical blank interrupts (NMIEN $C0).

## The screen

The display list at $0700 (the 76 bytes the copy table takes from `D_B6ED`+$4A0) lays out the screen from the top. Its
13 lines with the interrupt bit run the 13 handlers of the chain (below), each at the end of its line.

| Lines | ANTIC mode | Screen memory | What the code puts there |
|---|---|---|---|
| 16 blank | | | |
| 1 | 2: 40 characters | $1000-$1027 | the tries' marks: code $0B at $101D, $101F, $1021, $1023 and $1025, one per try after the first, at most five (`DisplayListInterruptHandler7`); the rest stays $00 |
| 2 | 4 | $1028, $1050 | the slot row: the fill $66 over both lines (`func_A0A6`) and the five slots (`func_B61A`, `func_B5CC`, `func_B5F3`) |
| 10 | 4, scrolled | $1078-$13D8 | rows 0 to 4, two lines each (`core.md`, "The rows") |
| 2 | 6: 24 characters | $1438, $1450 | the strip of band 6: the codes $C4 and $C3 in turn, the second line starting with the other (`func_A0A6`), glyphs $04 and $03 in playfield colour 3 |
| 8 | 4, scrolled | $1498-$1738 | rows 5 to 8 |
| 3 blank | | | |
| 1 | 6 | $1798 | TIME at $179A and the clock's bar from $179F (below) |
| 2 blank | | | |
| 1 | 6 | $17B0 | 1UP at $17B2 and player 1's score at $17B5; 2UP at $17BD and player 2's score at $17C0 (`func_B659`, six digits each) |

The display list ends with a jump to $0700 that waits for the vertical blank. The first three lines are at the normal
width that the BIOS's shadow SDMCTL ($3E) gives; `DisplayListInterruptHandler2`, at the end of the slot row, writes DMACTL $3F, the wide
playfield, so a mode 6 line below it holds 24 characters, which the positions of the second score need. A mode 6 code's
top two bits choose its colour: TIME, the bar, 1UP and player 1's digits ($D0 plus the digit) are in playfield colour 3,
2UP and player 2's digits ($90 plus the digit) in colour 2. `DisplayListInterruptHandler12` sets colour 3 for the first status line from
`gPlayfield3Colour_0525` and `DisplayListInterruptHandler13` sets colours 3 and 2 for the second from `D_0523` and `gPlayfield2Colour_0524`, so each player's line has its
own colour. The strip's colour 3 is one of five bytes `gPlayfield3Colour_04FB`-`D_04FF` by the round (`DisplayListInterruptHandler7`).

The game writes CHBASE only in `DisplayListInterruptHandler1` ($2000, at the end of the top line) and `DisplayListInterruptHandler7` ($1C00, before the
strip), so the slot row and rows 0 to 4 use the set at $2000, the rest the set at $1C00. The top line shows with the
set `DisplayListInterruptHandler7` left the frame before, unless the BIOS's vertical blank writes CHBASE, which this project cannot show.

The lines outside the rows use the low codes of the set at $1C00, whose glyphs come
from `D_B6ED`+$500 (88 bytes to $1C08: codes $01 to $0B at +$500 plus 8 times the code less one). In mode 6 a glyph's
set bits take the one colour its code chooses; in mode 2 they are bright pixels half as wide as a mode 6 pixel.

| Code | Where | The glyph's bytes | What it draws |
|---|---|---|---|
| $01 | the clock's bar, its end ($C1) | +$500, eight $C0, refilled with $FF by the clock | the bar's end piece, which loses a column of pixels from the right with each unit of the clock ("The try", below) |
| $02 | the clock's bar ($C2) | +$508, eight $FF | a solid block |
| $03, $04 | the strip ($C3, $C4) | +$510 and +$518 | two rows of blocks with thin gaps between them, the lower row offset from the upper; side by side a wall of bricks or paving stones (judged) |
| $0B | the top line, one per try after the first | +$550 | a line of a centre pair and two outer pixels over a full line, a narrow body, and two legs spread to the edges below: a frog seen from above (judged) |

The codes $00, $0C and $0D are blank: no copy writes $1C00-$1C07 or $1C60-$1C6F, which keep the start routine's
fill, $00. The letters and digits of the status lines and the option words are codes between $10 and $3A, glyphs
the start routine copies from the BIOS ROM ("Not known yet", below).

## Interrupts

The copy table writes the vector table at $0200 (entry 6, from $BBE3). VIMIRQ and VVBLKI keep the BIOS's own handlers
($FC03, $FCB8). The game installs three of its own (`config/atari5200-ca65/entries.json`):

| Vector | Handler | What the code shows |
|---|---|---|
| VVBLKD $0204 (deferred vertical blank) | `VerticalBlankDeferredHandler` | 2,566 bytes calling nine functions. It reads TRIG0, CONSOL, RANDOM and the collision registers; writes the player and missile positions, HSCROL and POKEY channel 4; stores to VDSLST; jumps to the BIOS at $FCB2 |
| VDSLST $0206 (display list interrupt) | `DisplayListInterruptHandler1` | waits on WSYNC and rewrites the playfield colours, CHBASE and two players' positions, then points the vector at the next handler (below) |
| VKYBDI $0208 (keypad) | `KeyboardImmediateHandler` | reads KBCODE (STIMER, the write side of the same address, is never written) and takes it only when `D_052F` is 2 or more: the per-frame handler adds one to that byte each frame and this handler clears it, so it counts the frames since the last keypad interrupt. A code whose low four bits are 9 starts a game: 5 tries, tune 0, `func_A170`, the five slots drawn empty (`func_B61A`). Code 3 toggles `D_0074` and ends the game in progress (`func_B69C`); codes 7 and 5 toggle `D_0699` (the speed) and `D_054E` (keypad or stick), each copied into the player's block; four codes set `D_054F` to -4, 4, -3 or 3 |

Most of the per-frame work happens in the deferred vertical blank, not in the main loop.

### The per-frame handler

`VerticalBlankDeferredHandler` is one handler of 1,125 instructions with no call into it from elsewhere. What its parts show, by address:

- **The chain.** It stores `DisplayListInterruptHandler1`'s address into VDSLST ($AC63) before any branch can pass it.
- **The rows.** The nine rows are numbered 0 to 8 from the top, the order of their scroll bytes `D_0080`-`D_0088`; rows
  0 to 4 are the figure's bands 1 to 5 and rows 5 to 8 its bands 7 to 10. Each row has a delay counter at $36F1 onward.
  When one runs out ($AC72) it reloads from the current player's delays (`D_0531` or `D_0561`, through the pointer
  `gPointer_7A`), plus `D_0699` except for row 6. The row's step from `D_053A` onward (1 or -1 at a game's start) is then
  added to its scroll byte ($ACED), and the row's line address moves by a character when the fine scroll leaves 0 to 3,
  wrapping over 48 characters. Row 6's step is rewritten each frame: 2 once the first change of delays has happened and
  the speed is FAST, else 1 ($AC1A). The same step moves the figure while it stands in that row, one of rows 0 to 4,
  with no vertical hop under way ($AC89), and the shapes on players 2 and 3 in rows 2 and 3 ($ACA9, $ACCB). A countdown
  of 61-frame steps (`D_0694`) replaces the first eight delays with one of four sets at $BB38, chosen at random
  ($ABE3-$AC18).
- **The move.** Every third frame ($ADB0), with tries left and no hop under way, a move is read. With `D_054E` set it
  is the keypad's `D_054F`. Otherwise it comes from the stick's two potentiometer shadows by the player's controller
  number, -4 or 4 from the vertical one, -3 or 3 from the horizontal ($ADC5-$ADF6), and is taken only after a new press
  of the trigger: `D_0530` must be 0, which a press after three frames up makes it ($ABA9), and each hop sets it again.
  A move down is not taken with the figure at line $CE or lower ($AE1A), so it can go one row below its start line
  $CD. A taken move sets `D_0686`, the hop under way: on that pass and the next three the figure moves by the move's
  amount and is redrawn ($AEAE), 16 lines or 12 positions in all, then `D_0686` clears ($AEE9). A hop upward from above
  line $CE adds 10 points ($AE3F). No move is read while tune 4 plays (`D_069D` set, `D_069C` clear: $AD96).
- **The try.** `D_0691`, set to 120 by `func_A371`, loses one every 16 frames while tries remain ($B1AE); passing 0 sets
  `D_0689`, the lost try `func_A22D` acts on ($B180). The clock is the bar after TIME: at 120 it is drawn whole, 14
  codes $C2 and an end code $C1 at $17AD, and `gPlayfield3Colour_0525`, its colour, is set to $34 ($B194). Each unit lost shifts the 8
  bytes of glyph $01 at $1C08, the end piece, one bit to the left ($B1DB); once the piece is empty the end moves one
  character left and the piece is filled again ($B203). The bar thus loses one pixel per unit, 120 pixels over 15
  characters. With 20 left `gPlayfield3Colour_0525` becomes $30, the same hue at its lowest brightness ($B1CB). The other ways a try
  is lost depend on the figure's band, `D_3BBF` = (`D_0681` - $1B) / 16 ($AFFE), and all end at $B171:
  - band 0, the slots: the slot test below;
  - bands 1 to 5, between hops (`D_0686` clear): `func_B629` reads the character under the figure ($B118). $00 or
    $0D, a gap, loses the try with `D_068A` set (the second sequence), as does $54-$59 while `D_22AF` is clear; $01 or
    $02 loses it plainly; any other code is safe. `D_22AF` is not a state byte but the last line of glyph $55 in the
    character set at $2000, which `DisplayListInterruptHandler7` redraws with the eight animation steps of the shape $54-$59: only step
    0, an empty shape held 20 frames of the 150-frame cycle, leaves it clear;
  - band 3, with `D_0681` at $4D: the figure within 4 positions of players 2 and 3 at `gPlayer2HorizontalPosition_0682` (which `DisplayListInterruptHandler3`
    places), the margin set by the sign of `D_0683` ($AF78);
  - band 6, with `D_0681` at $7D: the same test against `gPlayer2HorizontalPosition_0684` (which `DisplayListInterruptHandler6` places) and `gRandomNumber` ($B13E);
  - bands 7 to 10: any of playfield colours 0-2 in collision with players 0 or 1 (P0PF, P1PF: $B163);
  - in any band: a horizontal position below $21 or from $D3 on, which also moves the figure to $E1 or $13 ($AFD2).
- **The slots.** It calls `func_B629` with the offset $31, which reads the character at the figure's position less 1, to
  the left of the figure ($B010). When that character is not an empty slot's $60, it reads the next one, and when that is
  not $60 either, the try is lost. The character two after the $60 says what the slot holds: $72 loses the try, and $6E sets
  `D_068E` to 2 ($B037). The slot is then drawn filled (`func_B5CC`) and scores 50 points plus 5 for each unit left
  on the clock `D_0691` ($B075-$B0CA). When the first characters of all five slots read the filled $67 ($B0D0), it
  starts tune 4 through `func_A3CF`, sets `D_069D`, adds one to the round counter `D_0693` and $10 to the points' high
  byte (1,000), and takes 10 from the block's byte +$10, the base of the `D_0694` countdown, while that is 6 or more.
- **The slot object.** $6E and $72 come from an object the handler shows in the slots ($AF10). `DisplayListInterruptHandler7` steps
  `D_068C` down once every 240 frames. When it passes 0 with no object shown, a random empty slot gets four codes, from
  $6E in rounds 0, 2 and 4 and from $72 in rounds 1 and 3 (`D_B6ED`+$441 by the round's low bit). At the next step
  the slot is drawn empty again (`func_B5F3`), and the following object comes 5 to 8 steps later.
- **The shapes on players 2 and 3.** Three display list interrupt handlers place players 2 and 3 for the rows after
  them, so the pair shows three shapes below the slot row:
  - `gPlayer2HorizontalPosition_0682` (`DisplayListInterruptHandler3`), row 2: an 8-line shape at line $53 that `DisplayListInterruptHandler7` animates, from one of two image sets
    by the sign of `D_0683`. The shape is a wavy band with a thicker end, a snake (judged; "What the images draw",
    below), and the two sets are mirror images, so the sign is the way it faces. It starts at position $21 when the row's line has a run's $48 there ($B52E), then every
    fourth frame steps one position, turning back where the next character is $00 ($B54D), and moves with the row.
  - `gPlayer2HorizontalPosition_0684` (`DisplayListInterruptHandler6`), the unscrolled strip between rows 4 and 5 (band 6): the same shape at line $84, one
    position every second frame in the direction of `gRandomNumber` ($AC36), which is drawn from RANDOM whenever `gPlayer2HorizontalPosition_0684`
    is 0 ($AC2B).
  - `gPlayer2HorizontalPosition_0696` (`DisplayListInterruptHandler5`), row 3: the figure's own 22-line image at line $5D (`func_B6AF`), the one that faces up
    at rest: a second frog (judged). It starts at $21 on a
    run's $48 when its countdown `D_0697` of 16-frame steps is 0 ($B585), and moves with the row. The figure at line
    $5D whose position is from 2 less than the shape's to 1 more takes it ($AF9B): the shape goes, the figure takes its colour `gPlayerMissile2Colour_0522`, `D_0697` restarts
    at 100 to 115, and the next slot filled adds 2 to `D_068E` ($B057).

  While a game is on and `D_069E` is clear, `gPlayer2HorizontalPosition_0682` and `gPlayer2HorizontalPosition_0684` are set to 0 each frame ($B51B). The first two shapes
  thus appear only once the round has reached 2, or with no game on.
- **The score.** The points of a frame (`D_068F`, `D_0690`: 10 for a hop upward, a slot's points) are added in decimal
  mode into the current block's bytes +$0C to +$0E ($B244). Each 2 in `D_068E` adds 200 first ($B234), and a six-line
  image at line 38 of players 2 and 3 then marks the slot for 120 frames (`D_0DA3`). The image is three digits, 200
  when `D_068E` is 2 and 400 otherwise (judged: "What the images draw", below).
- **The display.** It draws the two players' scores, those three bytes of each block, as six digits through `func_B659`
  ($B26A), the option words FAST or SLOW by `D_0699` and JOYSTICK or KEYPAD by `D_054E` ($B288), and six bytes into players 2 and 3 at line 38 ($B20E), and leaves through the BIOS at $FCB2.

### The display list interrupt chain

The display list interrupt is not one handler but thirteen, run in turn down the screen. Each stores the low byte of
the next handler's address into VDSLST ($0206), loads the high byte into A and ends in a shared tail that stores it to
VDSLST+1 and returns from the interrupt: `func_A77C` for the handlers from `DisplayListInterruptHandler1` to `DisplayListInterruptHandler6`, `func_AA37`
for those from `DisplayListInterruptHandler8` to `DisplayListInterruptHandler12` (`DisplayListInterruptHandler7` stores its high byte itself). The order is `DisplayListInterruptHandler1` →
`DisplayListInterruptHandler2` → `DisplayListInterruptHandler3` → `DisplayListInterruptHandler4` → `DisplayListInterruptHandler5` → `DisplayListInterruptHandler6` → `DisplayListInterruptHandler7` → `DisplayListInterruptHandler8` → `DisplayListInterruptHandler9` →
`DisplayListInterruptHandler10` → `DisplayListInterruptHandler11` → `DisplayListInterruptHandler12` → `DisplayListInterruptHandler13`. Two short pieces join them: `func_A7D0`, a single branch to
`func_A77C` for `DisplayListInterruptHandler5` and `DisplayListInterruptHandler6`, whose own branches would not reach it, and `func_AA37`, the copy of
`func_A77C` the lower half uses. The handlers between set a band's horizontal scroll (HSCROL, from $0080-$0088) and its
colours; three of them (`DisplayListInterruptHandler3`, `DisplayListInterruptHandler5`, `DisplayListInterruptHandler6`) also move players 2 and 3, and `DisplayListInterruptHandler7` changes the
character set to $1C00 and runs the animation countdowns. The last, `DisplayListInterruptHandler13`, stores no vector: after two colours
it plays the sound (below). The vertical blank `VerticalBlankDeferredHandler` points VDSLST back at `DisplayListInterruptHandler1` on every path through it
(at $AC63), so the chain runs once a frame. Every store is recorded in `config/atari5200-ca65/entries.json`.

### Sound

Sound is played from the display list interrupt, once a frame. `func_A3CF` (the audio label) starts a sound: it takes
two pointers from `D_B6ED` by the index in X into $00E0 and $00E2 and sets channels 1 and 2 to pure tone. The last
handler `DisplayListInterruptHandler13` then steps both lists: each entry is two bytes, a frequency for AUDF1 or AUDF2 and a length that
`func_AB8E` scales by the factor `func_A3CF` set ($2873: 5, 2 or 4). Unless a length has its top bit set, channel 1's
volume falls by one each call while its count runs from 5 to 2, and channel 2's frequency is cleared below 4. An $FF
frequency on channel 1 ends the sound: $069C and $069A are set, and while $069A is set the handler zeroes AUDC1-AUDC3;
for index 4 it also calls `func_B6DC` and `func_B61A`. An $FF on channel 2 only stops that channel's stepping.
The three tunes (a game's start, the last try lost, all five slots filled: 448, 256 and 384 frames) and the six
effects that `VerticalBlankDeferredHandler` plays on channel 4 are described from their data in `audio.md`.

### Player-missile graphics

`func_A0A6` sets PMBASE to $24 and the DMA shadow $0007 to $3E (single-line player-missile resolution), so the players'
pages are $2400, $2500, $2600 and $2700 for players 0 to 3. Players 0 and 1 are drawn by `func_A22D` and `func_A371`
and positioned together (HPOSP0, and HPOSP1 8 to its right); players 2 and 3 get the 22-byte image from `func_B6AF`
(from row $5D) and their positions from the display list interrupt `DisplayListInterruptHandler1`.

#### What the images draw

A player is 8 pixels wide, one bit a pixel. Players 0 and 1 stand side by side, as do players 2 and 3, so an image is
16 pixels wide in two halves. The images are in `D_B6ED`. `func_A0A6` copies the 282 bytes from +$138 to `D_3020` with
each byte's bits reversed, and a symmetric image takes its right half from that copy. The sizes, offsets and frame
counts below are facts of the bytes; what a picture shows is a reading by eye, marked (judged), as in `core.md`.

- **The figure** (22 lines, 10 to 12 of them with pixels): eight images, one at rest and one in the hop for each of
  the four directions, chosen through the pointers at +$289 to +$2A0 ($AE56). They draw a frog seen from above, its
  head toward the move, with two forelegs and two hind legs (judged). In the hop image the hind legs are stretched
  out. A hop shows the hop image on its first three passes and the rest image on the fourth. The up and down images
  are symmetric, and each is the other turned over; the left and right images are mirrors of each other.
- **The lost try** (21 lines, five frames; `func_A22D` takes the pointers from +$261 and +$26B, the pauses from
  +$252 and the colours from +$257). With `D_068A` set, four frames of single dots ranged around a small centre, each
  frame wider than the one before, in one hue that grows brighter ($84, $88, $8A, $8E): a splash spreading (judged).
  With `D_068A` clear, four frames of the frog's shape from above, each wider and taller than the one before, in
  one hue that grows darker ($DC, $DA, $D8, $D4): the frog squashed flat (judged). Both end in the same fifth frame,
  in colour $1E: a round shape with two holes above two crossed strokes, a skull and crossbones (judged).
- **The 8-line shape** (+$343 and +$383, 64 bytes each: four frames of 8 lines for player 2, then four for player
  3; a frame every 7 calls of `DisplayListInterruptHandler7`). A wavy band whose bends move along it, with a thicker end that has a hole
  in it: a snake with its head and eye (judged). In +$343 the thick end is at the right, and +$383 is its mirror.
- **The slot marker** (six lines: +$3DB for player 3, +$3E1 or +$3E7 for player 2). Player 2's half is one of two
  shapes and the left edge of a ring; player 3's half is the rest of that ring and a second ring. Together they
  read as the numbers 200 and 400 (judged; the two shapes read as the digits 2 and 4).

## Subsystems

- [audio](audio.md) — 1 function(s)
- [core](core.md) — 19 function(s)
- [platform](platform.md) — 19 function(s), the display list interrupt chain among them

## Not known yet

The RAM keeps its systematic names (`include/ram.inc`) until a script-checked fact names a location; the meanings this
page gives (the round, the tries, the score, the options) are readings of the code, not names. What each span of the
2,320-byte block `D_B6ED` holds, and which function reads it, is in `FORMATS.md` ("Asset formats"); no code jumps into
it, and three of its bytes (+$49D to +$49F) no code reads. What the rows' glyphs draw is in `core.md` ("What the
codes draw"), what the other lines' glyphs and the players' images draw above ("The screen", "What the images
draw"). Each reading of a picture there is a
judgment, marked as one: no text or code in the cartridge names a shape, and nothing was seen on a screen, because the
host runs no emulator. Not known: the 360 bytes of the set at $1C00 (codes $0E-$3A) that the start routine copies from
the BIOS ROM at $F870, which this project does not hold. The status lines' letters and digits and the option words use
codes in that range, so what they look like on the screen rests on the BIOS. Nor is it known whether the BIOS's
vertical blank sets CHBASE, which decides the set of the top line. The tunes and the channel-4 effects are described in
`audio.md` from their data: which melodies the tunes are and how any of it sounds are not known.
