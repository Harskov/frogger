# Frogger — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Frogger (Atari 5200) |
| **Version** | 1.4, 2026-12-26 |
| **Status** | Final |
| **Coverage** | 39 of 39 game functions matched; last name pass 2026-11-30T11:16:17Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-11-26 | Skeleton |
| 0.2 | 2026-11-26 | First Draft: the game's frame from the 23 matched functions (start, tries, two players, rounds, slots, the lost-try sequences, sound set-up, keypad codes); play itself awaits the per-frame handler |
| 0.3 | 2026-11-29 | Second Draft: the display interrupt chain and the sound player matched, so the screen's bands, the animations, the tries marks and the three tunes with their lengths; the end of a round read from the per-frame code |
| 1.0 | 2026-11-29 | Final: the per-frame handler matched, so play itself is written: the hop, the clock, the scoring, the river and road rules, the hurt matrix, the five rounds' contents, the items, the second frog, the effects |
| 1.1 | 2026-12-09 | Final, issued again: five functions and seven RAM locations are cited by their new names; corrected vehicle kind A's shape, the second frog's pick-up window, channel 2 at a note's end and the colour of the word TIME |
| 1.2 | 2026-12-09 | Final, after an independent read: a keypad code during a lost-try sequence is described; ranges are given for a try's clock, the first speed change, the second frog's first timer and the wait for an item; corrected the edge sequence's drift, the character the slot test reads, the refused hop down and the water effect's pitch |
| 1.3 | 2026-12-26 | Final, issued again: the copyright line's two names are left out; the keypad keys, input during a hop, the screen with no game on and the start of a dive are described; corrected the refused hop down with the stick, the edge during a hop, and what a change of turn or a start code does to an item and to the second frog |
| 1.4 | 2026-12-26 | Final, after an independent read by three readers: a start code leaves the carried second frog's 200 points standing; the pause of tune 4 is counted in the clock, the items and the second frog's timer; corrected when a press or a keypad code during a hop is lost, the colours of each line, the effects' pitch values and the marks after a lost try |

**Contents.** [1 About this document](#1-about-this-document) · [2 One-page design](#2-one-page-design) ·
[3 Game concept](#3-game-concept) · [4 Core gameplay](#4-core-gameplay) · [5 Player character and controls](#5-player-character-and-controls) ·
[6 Systems](#6-systems) · [7 Gameplay elements](#7-gameplay-elements) · [8 Bosses](#8-bosses) · [9 Story](#9-story) ·
[10 Level design](#10-level-design) · [11 User interface](#11-user-interface) · [12 Art direction](#12-art-direction) ·
[13 Audio](#13-audio) · [14 Technical summary](#14-technical-summary) · [15 Design analysis](#15-design-analysis) ·
[16 Open questions](#16-open-questions) · [17 References](#17-references)

---

## 1. About this document

This document describes Frogger as a design: what the player does, why it works the way it does, and how the content is
paced. It is written for designers, porters and students of the game. How the code is organised is the job of the
[architecture page](../ARCHITECTURE.md); this document is the game as a player and a designer see it.

The game shipped long before this document was written, so it records a finished design rather than proposing one. Every
statement carries one of four levels of certainty:

| Label | Meaning | Where it comes from |
|---|---|---|
| **Implemented** | The game does this. Unlabelled statements are at this level | The matched source and the original's records |
| **Stated** | The author's text says this; the code may or may not do it | The game's own text |
| **Derived** | Calculated from implemented values; nobody has measured it | Arithmetic shown with its inputs |
| **Inferred** | A reading of intent by the writer of this document | The shapes, the tables and the content order |

**Not play-tested.** The game has not been run for this document. Timings are Derived, what appears where on the screen is
worked out from the display list and the line numbers the code uses, and difficulty is reported as a count of hazards rather
than a measured result.

**Constants of the console.** The calculated figures also use a few facts about the Atari 5200 that the cartridge does not
hold: 59.92 frames a second, a processor clock of 1.79 MHz, a wide playfield that spans positions 32 to 223 and a normal
one that starts at position 48, line 8 of the picture as the first line of the display list, `CONSOL` as the register
that selects the controller whose keypad is read, and the code that each keypad key gives. They are general knowledge of
the hardware, not evidence from this repository.

**Names of things.** The cartridge names nothing it draws. This document calls the pieces frog, log, turtle, crocodile,
snake, vehicle and slot; each name is Inferred from the game's title and from the shape, and section 7 says what each shape
shows. A *line* is one scan line of the picture, a *position* is one of the hardware's horizontal steps for the frog, and a
*character* of a row is 4 positions wide.

**Left out on purpose.** Market analysis, budget, schedule, team and monetisation sections are normal in a proposal, but no
record of them exists for this game, and inventing them would add nothing. No concept art or screenshots appear, because this
repository publishes no game assets. Diagrams are Mermaid source, not rendered here.

**Companion pages.** Each subject has one home, and this document links to it rather than repeating it.

| Subject | Page |
|---|---|
| Boot, code structure | [ARCHITECTURE.md](../ARCHITECTURE.md) |
| Terms | [GLOSSARY.md](../GLOSSARY.md) |
| Each function's purpose | [functions.tsv](../functions.tsv) |
| The hardware the game uses | [PLATFORM.md](../../PLATFORM.md) |
| The cartridge's layout | [FORMATS.md](../../FORMATS.md) |

---

## 2. One-page design

**Hook (Inferred).** Hop a frog across four lanes of traffic and five rows of drifting logs and turtles into five slots,
one hop at a time, before a 32-second clock runs out.

| Fact | Value |
|---|---|
| Platform | Atari 5200, an 8 KB cartridge on one chip ($A000-$BFFF) |
| Start | Straight into the game screen: the header marks the cartridge diagnostic ($FF at $BFFD), so the console's own title screen is skipped |
| Players | One, or two taking turns, each on their own controller (section 6.3) |
| Tries | 5 at the start; one more for every five rounds finished (section 6.1) |
| Clock | 121 steps of 16 frames for each try, about 32 s (Derived, section 6.1) |
| Playfield | A row of five slots; five river rows; a middle strip; four road lanes; the start, on the clock's bar |
| Rounds | Five layouts in a cycle that never ends; hazards are added round by round (section 10) |
| Scoring | 10 for a hop up, 50 and a time bonus for a slot, 200 for each of two extras, 1,000 for a round (section 6.2) |
| Options | FAST or SLOW rows, JOYSTICK or KEYPAD control, kept for each player |
| Sound | Three two-voice tunes and six effects on a third channel (section 13) |
| Set-piece encounters | None |

**Core loop.**

```mermaid
flowchart LR
    A["Start code on the keypad"] --> B["Tune 0; five tries; empty slots"]
    B --> C["Hop: road, strip, river"]
    C --> D{"Try lost?"}
    D -->|"Yes"| E["Five-frame sequence; one try used"]
    E --> F{"Tries left, here or for the other player?"}
    F -->|"Yes"| G["Frog back at the start; full clock; other player's turn if they have tries"]
    G --> C
    F -->|"No"| H["Tune 2; the frog is removed"]
    C --> I{"Over an empty slot?"}
    I -->|"Yes"| J["Slot filled; points; frog back at the start"]
    J --> K{"All five filled?"}
    K -->|"No"| C
    K -->|"Yes"| L["Tune 4; 1,000 points; next round's rows"]
    L --> C
```

**Pillars (Inferred).**

1. **One hop, one decision.** Every hop is a single committed move of fixed size, and with the stick each hop needs its own
   press of the fire button.
2. **Safe ground that moves.** The road only has to be avoided; the river has to be ridden, and what carries the frog also
   carries it toward the edge of the screen.
3. **A clock the player stands on.** The frog starts on the bar that shows the time left, and a slot pays more the more of
   the bar remains.
4. **Five rounds that tighten.** Each round has more vehicles and no more logs than the one before, and the cycle of five
   returns with more frequent speed changes and with its snakes already out.

---

## 3. Game concept

### 3.1 Introduction

Frogger on the Atari 5200 is an 8 KB cartridge that shows its game screen the moment the console is switched on. The player
guides a frog from the bottom of the screen to five slots at the top: first across four lanes of vehicles, then over a
middle strip, then across five rows of water on logs and turtles that drift sideways. Each try runs against a clock. Five
filled slots end a round and bring the next of five layouts. One or two players play, in turns.

### 3.2 Description

You start a game from the keypad. A two-voice tune plays and your frog appears at the bottom of the screen, on the bar
that shows your time. Above you four lanes of vehicles cross, each lane against the direction of the one before it. Past
them is a patterned strip, and above it five rows of water where logs drift to the right and turtles to the left. You push
the stick and press the fire button, and the frog makes one hop: one row up or down, or three characters to the side. On a
log or on turtles you drift along with them. If you stop on open water the frog is lost in a splash of dots, and in each
row of turtles one group dives from time to time and leaves you in the water. The time bar shortens from its right end
while you play, and just after it is gone the try is lost. Hop from the top row of the river squarely into an empty slot and a
small frog stays sitting there; you score for the time you had left and are back at the bottom with a full bar. Now and
then a second frog in another colour rides one of the short logs: touch it and your frog takes its colour, and bringing it
to a slot pays 200 more. Fill all five slots and a tune plays, 1,000 points are added, and the next round's rows are
already on the screen. Through the five rounds each has more vehicles on the road than the last, and from the second a
crocodile rides the top row of the river: you must not stand on its jaws. After the fifth round the first one returns. When the last try is lost a different tune plays and the frog is gone.

### 3.3 Key features

- Hops of fixed size: one row (16 lines) up or down, or 12 positions sideways, landing 9 frames after they begin.
- A clock on every try, shown as a bar the frog starts on; a slot pays 5 points for each step left on it.
- Five river rows that carry the frog, and four road lanes that must be avoided.
- Diving turtles, a crocodile with deadly jaws, and from the third round two snakes of which only the head bites.
- Two extras worth 200 points each: a winged shape that appears in a slot, and a second frog to carry there.
- Five rounds in an endless cycle, with one more try for each cycle finished.
- Two players in turns, each with their own tries, round, slots, score and options.
- Two options on the keypad at any time: FAST or SLOW rows, JOYSTICK or KEYPAD control.

### 3.4 Genre, platform and audience

**Genre (Inferred):** an action game of crossing lanes and riding moving platforms to reach goals against a clock.
**Platform:** Atari 5200, one 8 KB cartridge, the joystick controller with its keypad. **Audience:** none is recorded.

---

## 4. Core gameplay

The player's whole task is to bring the frog from the start to an empty slot, five times a round, without losing a try on
the way. Everything else serves that: the clock, the score, the extras.

**Objectives.** Within a try: reach an empty slot before the clock runs out. Within a round: fill all five slots. When the
fifth is filled the game starts tune 4, adds 1,000 points and moves the round counter `D_0693` on by one; the main loop of
`func_A0A6` sees the change and redraws the nine rows through `func_A41A`. Across rounds: score. The counter runs 0 to 4;
when it reaches 5 it goes back to 0 and the player gains one try.

**Lose state.** A try is lost in the ways section 6.7 lists. `func_A22D` then plays a five-frame sequence in the frog's place
and takes one try from `D_069B`. While tries remain, `func_A371` puts the frog back at the start with a full clock. At zero,
with no other player holding tries, `func_A3CF` starts tune 2 and `func_B69C` clears the play state, after which the frog is
no longer drawn.

**Win state.** None. The round counter wraps, so play never brings a game to an end while tries remain (Inferred: an endless
game played for a score). Only the keypad does: code $03 ends a game, and a start code replaces it with a new one.

**Game flow.** The cartridge starts into the game screen, with no frog. Nothing is played until a start code comes from the
keypad. A start code begins a game at any time, also during one. Keypad code $03 switches between one and two players and
ends any game in progress. After a game ends the screen keeps running, with the rows of the round in which the game ended
and the last scores, and the next start code begins again. A code given while a lost-try sequence plays is handled
differently (section 15.3).

**With no game on.** There is no demonstration of play. Before the first game the screen shows the first round's rows moving,
the two options, a full clock bar that stands still, and the first player's score as a single 0. The pieces that need no
player also run: the turtles dive, both snakes move, items come and go in the slots, and after about 20 to 21 s (Derived,
section 6.6) the second frog rides its log. The snakes are therefore on this screen although a game holds them back until its third round.

---

## 5. Player character and controls

The player controls one frog. It has four views, moves by itself only in hops, and is lost in one of two ways that the player can tell apart.

### 5.1 The frog

The frog is drawn with two of the hardware's players side by side (player 1 eight positions to the right of player 0). Its
shape at rest is 8 pixels wide and 10 lines tall, in a window of 22 lines; the mid-hop frame is 12 lines tall in a hop up or
down and 10 pixels wide in a hop to the side. Its colour value is $D8, set by `func_A371`.

| View | When | Shape |
|---|---|---|
| Facing up | At the start of a try, and after the last direction given was up | Symmetric left to right; a mid-hop frame has longer hind legs |
| Facing down | After the last direction given was down, unless that hop down was refused (section 15.3) | The facing-up view turned over top to bottom |
| Facing left, facing right | After the last direction given was to that side | Not symmetric; the two are mirror images of each other, built at start-up through a bit-reversal table in `func_A0A6` |
| Carrying the second frog | From touching it until the next slot or lost try, or until a start code or keypad code $03 (section 15.3) | The same shapes in the second frog's colour value, $4C |

With JOYSTICK chosen the frog turns to face the way the stick is pushed even when no hop follows: the direction is taken
before the fire button is tested, and the button is not armed after a hop or at the start of a try.

It starts at position 120 and line 205 (`func_A371`), and is drawn only while a game is on. Derived: its ten
lines there are lines 211 to 220 of the picture, and the display list puts the time bar's eight lines at 211 to 218, the
bar spanning positions 88 to 207; so the frog starts on the time bar. Inputs: the frog's window starts at line 205 and its
shape begins 6 lines into the window; the display list's lines begin at line 8 of the picture and 203 of its lines come
before the bar's line.

### 5.2 Controls

The keypad has its own interrupt routine, `KeyboardImmediateHandler`. Each frame the per-frame handler writes the controller
number of the player in turn, plus 4, to `CONSOL`; on this console that selects the controller whose keypad is read (Derived
from the hardware). The keypad routine acts only when `D_052F` is 2 or more, and every keypad interrupt sets `D_052F` back to 0 while the per-frame handler counts
it up, so a code is taken only after two frames without one.

| Input | Effect |
|---|---|
| Keypad code $19 or $09 (low four bits 9): START, RESET | Starts a game: five tries, tune 0, the play state reset, five empty slots, both scores cleared |
| Keypad code $03: # | Switches two-player mode on or off, and ends any game in progress |
| Keypad code $07: * | Toggles the current player's speed option: FAST (`D_0699` 0) or SLOW (2) |
| Keypad code $05: 0 | Toggles the current player's control option: JOYSTICK (`D_054E` 0) or KEYPAD |
| Keypad codes $1D, $0D, $17, $13: 2, 8, 4, 6 | With KEYPAD chosen: one hop up, down, left, right. With JOYSTICK chosen the code is stored and not used, unless KEYPAD is chosen before the next hop or try ends: then the frog makes that hop |
| Any other code | Nothing |
| The stick | With JOYSTICK chosen: the direction of the next hop. The vertical axis is read first: below 70 is up, 164 or more is down; otherwise the horizontal axis: below 42 is left, 160 or more is right |
| The fire button | With JOYSTICK chosen: arms one hop. The button must have been up for 3 frames before the press counts, and each hop uses the press up |

The cartridge holds the codes, not the keys. The key names are Derived from the console's keypad codes (section 1): the code
is the key's number on the keypad's scan, 0 to 15, times 2, plus 1. The four direction codes then fall on the keys above,
below, left and right of the middle key, 5, which agrees with the hops they give.

Each player uses their own controller: the second player's state names controller 1, and the button, the stick's axes and
the keypad are all read by that number.

**Input during a hop.** The two controls differ. A press of the fire button counts also while a hop is under way, so the
next hop can begin at the first input read after the landing, 3 frames later; an armed press waits until the stick is
pushed. A press is lost when the hop ends in a slot or at the second frog, and when tune 4 ends, because `func_B6DC` then
disarms the button. A keypad code given while a hop is under way is lost, because the hop's last step clears `D_054F`.

### 5.3 Movement

The frog moves by itself only in hops; a river row carries it while it rests. A hop is four steps, one every 3 frames: 4 lines a step up or down, or 3 positions a step to
the side. The first step is taken in the frame the hop begins. Derived: a hop covers 16 lines, the distance between two
rows, or 12 positions, three characters of a row, and the frog lands 9 frames after the hop begins, about 0.15 s at 59.92
frames a second. The first three steps show the mid-hop frame and the last the resting one. Input is read only between
hops, every third frame, so the next hop can begin 12 frames after the last one began. Three things end a hop early: a slot,
the second frog (section 6.6) and the edge of the screen.

| Rule | Value |
|---|---|
| Rows the frog can stand on, by line | 45 to 109 (five river rows), 125 (the strip), 141 to 189 (four lanes), 205 (the start), 221. The slots' row, line 29, is judged before the frog arrives (section 6.5) |
| Down | Refused from line 206 or lower. The start is line 205, so one hop below the start is taken (section 15.3) |
| Sideways limit | A frog whose position falls below 33 or reaches 211 is lost (section 6.7) |
| On the river | While the frog stands on one of the five river rows, or hops sideways on it, every step of that row moves the frog by the same amount. A hop up or down is not carried |
| During tune 4 | No hop is taken |

---

## 6. Systems

Six systems carry the game: tries and the clock, scoring, two players in turns, rounds and row speed, slots and their
items, and the second frog. Their mechanics are Implemented; what the pieces stand for is Inferred.

### 6.1 Tries and the clock

`D_069B` counts tries. The start code sets it to 5, each lost try takes one, and each time the round counter wraps from 5
to 0 the player gains one, with no upper limit. At zero the game is over, unless the other player in two-player mode still
has tries.

Each try has a clock, `D_0691`. `func_A371` sets it to 120 whenever the frog is put at the start, and the per-frame handler
`VerticalBlankDeferredHandler` takes one from it every 16 frames while tries remain. When it passes 0 the try is lost. Derived: 121 steps of 16
frames are 1,936 frames, about 32 s at 59.92 frames a second. That is the longest the clock can run: the 16-frame countdown is
not started again with the clock, so the first step comes 1 to 16 frames after the clock is set, and the clock runs for 1,921
to 1,936 frames. The clock is full again after every slot and every lost try. It stands still while tune 4 plays, so the try
that begins when the fifth slot fills is longer by the tune (Derived: about 384 frames, 6.4 s, in which no hop is taken).

The clock is shown as a bar of 15 cells beside the word TIME (section 11). Each cell lasts 8 steps: the cell at the bar's
right end loses one column of pixels at each step, and when it is empty the bar is one cell shorter. With 20 steps left the
bar's colour value changes from $34 to $30 and a warning sounds (section 13). The word TIME is drawn through the same colour
register, so it changes with the bar.

### 6.2 Scoring

Each player has a score of six digits, kept as three decimal bytes in the player's block. Derived: it wraps past 999,999,
because a carry out of the top byte is dropped.

| Event | Points |
|---|---|
| A hop up, begun from the start line or any line above it | 10. Every such hop scores, also over ground already covered, except the hop that fills a slot: the slot's points replace its 10 in the same frame |
| The frog reaches an empty slot | 50, and 5 for each step left on the clock. Derived: the formula's ceiling is 650, for 120 steps; ten hops must come first, at least 120 frames or 7 steps of the clock, so at most 615 can be reached |
| The slot held the winged shape | 200 more |
| The frog carried the second frog | 200 more; with the winged shape too, 400 |
| The fifth slot of a round | 1,000 more |

The 200 or 400 is drawn for 120 frames at the slot, as a small picture of the number. Tries are not won by score: the only
extra try comes from finishing five rounds.

### 6.3 Two players in turns

Keypad code $03 toggles two-player mode (`D_0074`). Each player has a block of state, at $0600 and $0620. The pointer
`gPointer_70` holds the address of the block of the player in turn, and `gPointer_72` that of the other player's block. A start code gives both players five tries, and
the first player begins. When a try is lost in two-player mode and the other player's
block holds tries, `func_A22D` exchanges what is in play with that block: the tries, the round, the speed-change countdown
and its flag, the second frog's timer, the snakes' gate, lane 2's step, the five slots, the pointer to the player's own
table of row delays, and the two options. It also swaps the two score colours, so the score of the player in turn has the
colour value $9C and the other $D4. Five bytes of each block are not exchanged but used in place: the score, the controller number and the
speed-change base. When the other player has no tries left, the current player plays on alone.

Each player therefore keeps their own round, slots and row speeds, and plays on their own controller with their own
options. The rows are redrawn at an exchange only when the two players' rounds differ. A second frog that rides its log is not
exchanged: when the rounds are the same it stays, and the other player can pick it up. The item cycle (section 6.5) is one
for both players too.

### 6.4 Rounds and row speed

`D_0693` is the round. For each round, tables give every one of the nine moving rows a leading gap, a number of pieces, a
piece length, a gap between pieces and, for three rows, a special last piece; `func_A41A` draws the rows from them. Every
row is 48 characters around and wraps without a seam. Section 10 lists what each round places.

Each row moves one position at a time and waits a number of frames between steps. The directions never change.

| Row (top to bottom) | Carries | Direction (Derived from the step's sign) | Frames per step at a game's start |
|---|---|---|---|
| River 1 | Logs 10 characters long; the crocodile from round 2 | Right | 3 |
| River 2 | Turtles in groups of four (of two from round 2); one group dives | Left | 2 |
| River 3 | Logs 18 characters long; a snake from round 3 | Right | 1 |
| River 4 | Logs 8 characters long; the second frog | Right | 2 |
| River 5 | Turtles in groups of three; one group dives | Left | 4 |
| Lane 1 | Vehicles | Left | 3 |
| Lane 2 | Vehicles | Right | 2 |
| Lane 3 | Vehicles | Left | 2 |
| Lane 4 | Vehicles | Right | 3 |

Derived: at 3 frames a step a row moves about 20 positions, or 5 characters, a second; at 1 frame a step, about 60
positions a second.

**Speed changes.** From time to time the delays of the first eight rows are replaced by one of four sets; lane 4 always
keeps 3. A countdown that steps every 61 frames decides when.

| Set | River 1 | River 2 | River 3 | River 4 | River 5 | Lane 1 | Lane 2 | Lane 3 |
|---|---|---|---|---|---|---|---|---|
| At a game's start | 3 | 2 | 1 | 2 | 4 | 3 | 2 | 2 |
| Set 0 (always the first change) | 2 | 3 | 1 | 3 | 2 | 2 | 1 | 3 |
| Set 1 | 3 | 1 | 1 | 2 | 1 | 2 | 1 | 2 |
| Set 2 | 1 | 2 | 1 | 3 | 1 | 2 | 1 | 2 |
| Set 3 | 1 | 2 | 1 | 3 | 4 | 2 | 1 | 1 |

The first change comes when a count of 100 has run out. Derived: 101 steps of 61 frames, at most 6,161 frames, about 103 s
of a player's own playing time. The 61-frame countdown is not started again with the count, so the first step comes 1 to 61
frames after the count is set and the change comes after 6,101 to 6,161 frames. Later changes pick a set at random, never the set of the last random pick, and wait a base plus a random 1
to 32 steps. The record of the last pick is one byte for both players and a start code does not clear it, so the rule looks
across players and across games. The base is 55 at a game's start and drops by 10 with each finished round until it is 5. Derived: the wait is
about 57 to 89 s at first and about 6 to 38 s from the fifth finished round on.

**Lane 2.** After the first speed change, with FAST chosen, lane 2 moves 2 positions a step instead of 1. Derived: its
vehicles then cover about 120 positions a second, four times their speed at the start of the game.

**SLOW.** With SLOW chosen every row but lane 2 waits 2 frames longer between steps, and lane 2 keeps to 1 position a
step.

### 6.5 Slots and items

Five slots stand in the top row, 8 characters apart, in a textured band. `func_B5F3` draws one empty and `func_B5CC` draws
one filled, with a small seated frog in it. A game and every round start with all five empty (`func_B61A`).

The frog is tested as soon as its hop into the top row begins, at the hop's first step. It must be over an empty slot:
`func_B629` reads the top row's character at the frog's position less 1, which lies to the left of the frog's pixels, and the
try is lost unless that character or the next one is the left edge of an empty slot. Derived: the slot is 16 positions wide and the test passes for 8 positions out of every 32. At each of them the
frog's 8 pixels lie inside the slot; one further position at which they also fit is refused. A filled slot and the band between the slots lose the try.

**Items.** An item appears in one empty slot, picked at random, 20 to 32 s after the last one's time ran out, and stays for
240 frames, about 4 s (Derived from a countdown that steps every 240 frames and is set to a random 4 to 7). After the frog
takes a winged shape the countdown is set between two of its steps, so the next item comes 961 to 1,920 frames later, about
16 to 32 s. The item's step is not run while a lost-try sequence plays, so an item whose time ends during a sequence stays
until the sequence is over. An item that comes due while tune 4 plays finds no empty slot, because the five slots are still
drawn filled, and is tried again every 240 frames. Derived: it appears 240 or 480 frames late, so the wait can reach 2,400
frames, about 40 s. The cycle also runs while no game is on, and a start code does not reset it. Which item depends
on the round:

| Rounds | Item | Entering the slot while it shows |
|---|---|---|
| 1, 3, 5 | A small winged shape | 200 points more |
| 2, 4 | A head with open jaws | The try is lost |

### 6.6 The second frog

A second frog, the frog's facing-up shape in colour value $4C, rides river row 4. It appears at the left edge when its
timer has run out and the body of a log is there, and it moves with the row and wraps around with it. The timer is 75
steps of 16 frames at a game's start (Derived: 1,185 to 1,200 frames, about 20 s) and a random 100 to 115 steps after each
pick-up (Derived: 1,585 to 1,840 frames, about 26 to 31 s). It stands still while tune 4 plays, as the clock does. The log's body then has to reach the left edge. Derived: in the first round at most 7
characters pass between two bodies, so the wait is at most 56 frames at 2 frames a step, about 1 s more. The second frog
appears from the first round on.

The frog picks the second frog up when it is on river row 4, at rest or in a sideways hop, and its position is from 2 less
than the second frog's to 1 more. The second frog then disappears, the frog takes its colour and a sound plays; a sideways
hop in progress ends where the frog is. The next slot the frog reaches pays 200 points more. A lost try ends the carrying with no points; a start code does not
(section 15.3). The timer starts again at the pick-up, so another second frog can appear while the frog still carries one:
touching it sounds the effect and starts the timer again, but the slot pays the 200 only once. A redraw of the rows removes a
second frog that is still riding. Its timer has already run out and is not set again, so it comes back as soon as the body
of a log is at the left edge.

### 6.7 Who can be hurt by what

Threats are down the side and the frog's two states across the top. A cell says whether that threat can lose the try in
that state. The frog is the only thing that can be hurt; carrying the second frog changes nothing here.

| Threat | Frog at rest | Frog in a hop (9 frames) | Sequence |
|---|---|---|---|
| A vehicle (any pixel of the frog on a lane's piece) | Lost | Lost, except on the three steps between lane 1 and the strip | Growing shape |
| Open water, and the unseen marker in it (section 15.3) | Lost | No test | Splash |
| A diving group of turtles | Lost only while it is fully under (Derived: 20 of every 150 frames) | No test | Splash |
| Turtles afloat, a log, the crocodile's body | Carried | Carried in a sideways hop | None |
| The crocodile's jaws (the last 2 of its 8 characters) | Lost | No test | Growing shape |
| The head of the snake on the long log (river row 3) | Lost | Lost in a sideways hop | Growing shape |
| The head of the snake on the middle strip | Lost | Lost in a sideways hop | Growing shape |
| A snake's body | No harm | No harm | None |
| The left or right edge of the screen | Lost | Lost in a sideways hop | Growing shape |
| The top row anywhere but an empty slot | Not reached at rest | Lost at the hop's first step | Growing shape |
| The head with open jaws in a slot | Not reached at rest | Lost at the hop's first step | Growing shape |
| The clock at its end | Lost | Lost | Growing shape |
| The second frog, the winged shape | No harm | No harm | None |

A hop is never tested against the water; only its landing is. Derived: a sideways hop is three characters, so the frog may
cross a gap of up to two characters, and it may hop from row to row over anything. On the road the hop is tested as well: the
hardware reports any overlap of the frog and a vehicle, at rest or in a hop, while the frog's line counts as a lane (lines
139 to 202). The three steps of a hop between lane 1 and the strip fall outside those lines, so there the frog can overlap a vehicle
unharmed until it lands in the lane. A snake is tested only on the exact line of its row,
and only a window of 4 positions at its head end counts.

---

## 7. Gameplay elements

Every element below is drawn from the cartridge's own shapes. The name is Inferred; the last column says what the shape
shows.

| Element | First round | Count | Behaviour | What the shape shows |
|---|---|---|---|---|
| Vehicle, kind A | 1 | 4 to 6 in lane 4 | Moves right; lost try on any overlap | A solid body with a hollow at its left end, a striped band along its top edge and another along its bottom edge, and a thin bracket standing off its right end; the stripes shift through three frames |
| Vehicle, kind B | 1 | 4 or 5 in lane 1, 4 in lane 3 | Moves left | A wider rounded body with four corner pieces |
| Vehicle, kind C | 1 | 1 to 4 in lane 2 | Moves right; the lane that doubles its step (section 6.4) | A body with four corner pieces, a rounded right end and a flat bar across its left end |
| Log | 1 | 9 falling to 3 over the three log rows | Carries the frog right | A bar with a rounded cut end and a grain pattern, 8, 10 or 18 characters long |
| Turtles | 1 | 4 or 5 groups, then 3 | Carry the frog left | Round bodies with four small limbs, three characters each, in three animation frames |
| Diving turtles | 1 | 1 group in each turtle row | Carry the frog, but sink and rise in a cycle of 8 steps and 150 frames; the frog is lost only in the one step where nothing shows. Derived: the shape shrinks for the two steps before it, so the player sees the dive begin 40 frames, about 0.7 s, before it takes the frog | The turtle shape shrinking to a few dots, then nothing |
| Crocodile | 2 | 1 in river row 1 | Carries the frog right on its first 6 characters; the last 2, its jaws, lose the try. The jaws alternate between two frames every 80 frames | A long body 8 characters wide with short legs and jaws at its right end |
| Snake on the log | 3 | 1 | Appears at the left edge when the body of an 18-character log is there, then walks along the log, one position every 4 frames, turning at open water | A wavy line 16 pixels long with a head, in four frames for each heading |
| Snake on the strip | 3 | 1 | Crosses the middle strip, one position every 2 frames; takes a new random heading each time its position passes 0 | The same shape |
| Second frog | 1 | 1 at a time | Section 6.6 | The frog's facing-up shape |
| Winged shape | 1 | 1 at a time, in a slot | Section 6.5 | A small solid body with marks above it, below it and at its left, the same top to bottom (Inferred: a fly) |
| Head with jaws | 2 | 1 at a time, in a slot | Section 6.5 | A head facing right with open jaws (Inferred: a crocodile's) |

Both snakes are held back until a player's round counter first reaches 2, the third round, and stay out for the rest of
that player's game, the rounds of later cycles included. They also move on the screen while no game is on.

---

## 8. Bosses

Not applicable: the game has no set-piece encounter. Every hazard belongs to a row and returns with it.

---

## 9. Story

Not applicable: the cartridge holds no story. Its only text is option words, three labels and a copyright line (sections
11 and 15), and the manual is not part of the cartridge.

---

## 10. Level design

The level unit is the round. There are five, played in a cycle. They differ in what the nine moving rows carry, in which item
shows in the slots, in whether the snakes are out, and in a few colours. The start, the slots and the order of the rows are the same in every round.

### 10.1 Structure

A round is finished by filling the five slots. Its rows are drawn by `func_A41A` from five tables indexed by the round
counter `D_0693`, which the start-up copy places in RAM from the cartridge's large data block. This section is read from
those tables and from `func_A41A`; the cartridge keeps no record of a round in a form the repository's tools count, so the
tables below are written by hand from that reading. After round 5 the counter returns to the first layout and the player
gains a try. The second cycle is not the first again: the snakes stay out, the speed changes keep their short base, and lane
2 keeps its doubled step (sections 6.4 and 7).

### 10.2 Beat chart

| Round | What is new | Goal | Vehicles (lanes 1 to 4) | Logs (river rows 1, 3, 4) | Turtle groups afloat (rows 2, 5) | Diving groups | Crocodile | Snakes |
|---|---|---|---|---|---|---|---|---|
| 1 | The road, the river, diving turtles; the winged shape; the second frog | Five slots | 13 (4, 1, 4, 4) | 9 (3, 2, 4) | 4 (2, 2) | 2 | 0 | 0 |
| 2 | The crocodile; the head with jaws in the slots; turtle groups of two in row 2 | Five slots | 14 (4, 2, 4, 4) | 6 (2, 1, 3) | 5 (3, 2) | 2 | 1 | 0 |
| 3 | Both snakes; the winged shape again | Five slots | 15 (4, 2, 4, 5) | 6 (2, 1, 3) | 5 (3, 2) | 2 | 1 | 2 |
| 4 | The head with jaws again; one turtle group fewer in row 5 | Five slots | 17 (5, 3, 4, 5) | 5 (1, 1, 3) | 4 (3, 1) | 2 | 1 | 2 |
| 5 | River row 1 holds only the crocodile | Five slots | 19 (5, 4, 4, 6) | 3 (0, 1, 2) | 3 (2, 1) | 2 | 1 | 2 |

The story does nothing in any round: there is none (section 9).

### 10.3 Pacing

The road fills as the river empties. Vehicles rise from 13 to 19 over the five rounds.

```mermaid
xychart-beta
    title "Vehicles on the road, by round"
    x-axis ["Round 1", "Round 2", "Round 3", "Round 4", "Round 5"]
    y-axis "Vehicles" 0 --> 20
    bar [13, 14, 15, 17, 19]
```

Derived: of the 240 characters of the five river rows, those that always carry the frog (logs, turtles that do not dive,
and the crocodile's first six characters) number 140, 104, 104, 85 and 61 in rounds 1 to 5. Inputs: each round's piece
counts above times the piece lengths of section 6.4, with three characters for each turtle. In round 5 the only way from
river row 2 to a slot is over the crocodile.

### 10.4 Element schedule

A cell says whether the round has the element; its first appearance is in bold.

| Round | Vehicles | Logs | Turtles | Diving turtles | Second frog | Winged shape | Crocodile | Head with jaws | Snakes |
|---|---|---|---|---|---|---|---|---|---|
| 1 | **Yes** | **Yes** | **Yes** | **Yes** | **Yes** | **Yes** | No | No | No |
| 2 | Yes | Yes | Yes | Yes | Yes | No | **Yes** | **Yes** | No |
| 3 | Yes | Yes | Yes | Yes | Yes | Yes | Yes | No | **Yes** |
| 4 | Yes | Yes | Yes | Yes | Yes | No | Yes | Yes | Yes |
| 5 | Yes | Yes | Yes | Yes | Yes | Yes | Yes | No | Yes |

### 10.5 Level seeds

The start and the goals are the same for every round: the frog starts at position 120 on line 205, and the five slots
accept it at positions 53 to 60, 85 to 92, 117 to 124, 149 to 156 and 181 to 188 on the top row (Derived, section 6.5).

| Round | The idea (Inferred) |
|---|---|
| 1 | Teach the two halves: a road with one almost empty lane, a river with logs in every log row |
| 2 | Take logs away and put a hazard on the last row before the slots, and another inside them |
| 3 | Make the two resting places unsafe: a snake on the longest log and one on the middle strip |
| 4 | Thin the river again: one log beside the crocodile in the top row, one turtle group afloat in the bottom row |
| 5 | Leave the crocodile as the only ride to the slots, above a road with nearly half as many vehicles again as round 1 |

---

## 11. User interface

The whole game is one screen. It shows the options and the tries above the playfield and the clock and the scores below
it, and it never changes to another.

### 11.1 Screens

One screen. The cartridge starts into it, with no title screen of its own and the console's skipped; a finished game leaves
it running.

### 11.2 The in-game display

```text
  FAST        JOYSTICK      m m m m m     options; one mark for each try after this one
  [slot]  [slot]  [slot]  [slot]  [slot]  the five slots
  river row 1    logs, crocodile      ->
  river row 2    turtles              <-
  river row 3    long logs            ->
  river row 4    short logs           ->
  river row 5    turtles              <-
  - - - - - - - middle strip - - - - - -
  lane 1         vehicles             <-
  lane 2         vehicles             ->
  lane 3         vehicles             <-
  lane 4         vehicles             ->
    TIME  ===============                 the clock's bar; the frog starts on it
    1UP 000000    2UP 000000              the two scores
```

- **Options.** The per-frame handler writes FAST or SLOW and JOYSTICK or KEYPAD on the top line every frame, for the player
  in turn. The letters and digits are the console's own: the start-up copy takes 360 bytes of the console's character set
  into the game's character set at $1C00.
- **Tries.** Up to five marks on the same line, one for each try after the one in play, redrawn every frame by the seventh display
  interrupt, `DisplayListInterruptHandler7`, from `D_069B`. The mark is a small shape of the frog's kind, 8 pixels wide and 7 lines tall.
- **The clock.** The word TIME and a bar of 15 cells (section 6.1).
- **Scores.** Beside the labels 1UP and 2UP, two six-digit numbers drawn by `func_B659` with their leading zeros blank; an
  empty score shows a single 0. The
  two use different colour registers, which the last display interrupt sets from `D_0523` and `gPlayfield2Colour_0524`. In one-player mode
  the second holds the value $D0, the value the background of those lines also holds; in two-player mode it holds $D4, and
  the two values change places with the turn. Derived: the 2UP label and number cannot be seen in a one-player game.
- **The bonus.** A picture of 200 or 400 at the slot for 120 frames (section 6.2).

### 11.3 Feedback

A hop chirps. A filled slot clicks twice and shows a seated frog. A lost try shows one of two sequences with its own
sound; the marks then show the tries left, or the other player's when the turn changes. The clock's bar darkens and a warning
sounds at 20 steps left. One tune plays when a game starts, one when the last try is lost and one when a round is finished
(sections 12 and 13); a game ended with keypad code $03 has no tune.

---

## 12. Art direction

**Style.** The playfield is character graphics. The slots and the nine moving rows show four colours a row, the background
included; the options line shows two brightnesses of one hue, the strip and the clock's line one colour on the background, and
the scores' line one colour for each player. The characters come from two sets (the first display interrupt
selects the set at $2000 for the slots and the river, the seventh the set at $1C00 for the road and the text), with the
colours rewritten down the screen by a chain of thirteen display interrupts. The frog, the second frog, the snakes and the
bonus picture are player graphics at single-line resolution. The frog, the vehicles, the logs and the turtles are drawn as
seen from above; the crocodile and the head in the slots are drawn from the side.

**Bands.** The chain cuts the screen into bands and gives each band colours from bytes of its own (in the range from `D_0501`
to `gPlayfield3Colour_0525`). River row 4 sets one colour only and shares the other two with river row 3. Nine bands also take their own horizontal scroll, one for each moving row. Three
sets of colours follow the round: the two turtle rows take theirs from `D_04F1` and `D_04F6`, and the middle strip from
`gPlayfield3Colour_04FB`, so the turtles and the strip change colour from round to round. The river's background value is $82 and the road's is $00.

**Animation.** The seventh display interrupt, `DisplayListInterruptHandler7`, changes the glyphs that are animated, each on
a countdown of its own: the turtles in three frames, the diving turtles in eight steps, the stripes of vehicle kind A in
three frames every 6 frames, and the crocodile's jaws in two frames every 80 frames. The snakes change frame every 7 frames.

**The frog.** A small shape 8 pixels wide and 10 lines tall, narrow at its top and widest near its bottom, with single
pixels standing out to both sides near the top and the bottom (Inferred: its legs). The seated frog in a filled slot and
the tries mark are other small shapes of the same kind.

**Losing a try.** Two five-frame sequences, chosen by `D_068A`. In the water, a small centre with single dots that spread
outward over four frames, in colour values $84, $88, $8A and $8E (one hue, brightening). Everywhere else, a solid symmetric
shape that grows from 10 to 14 pixels wide over four frames, in colour values $DC, $DA, $D8 and $D4 (one hue, darkening).
Both end on the same fifth frame in colour value $1E: a rounded shape with two holes above two crossed strokes (Inferred: a
skull and crossbones).

**Asset budget.** The whole game is 8,192 bytes. One data block of 2,320 bytes holds the shapes, the tables, the tunes and
the text; the letters and digits are borrowed from the console.

---

## 13. Audio

The game has three tunes for two voices and six effects on a third channel. Tune 0 plays over the first 7.5 s of a game;
after it, ordinary play has no music, only the effects.

**Tunes.** Each tune is for two pure-tone voices on POKEY channels 1 and 2. `func_A3CF` starts one by its index (0, 2 or
4): it stores the addresses of the tune's two lists of notes in `gPointer_E0` and `gPointer_E2` and sets a length factor, 5, 2
or 4. The last display interrupt, `DisplayListInterruptHandler13`, plays them, so the tunes advance once a frame. A note is
two bytes, a pitch and a length; the length is scaled by the factor (`func_AB8E`). Channel 1 starts each note at volume 5
and, unless the length byte's top bit is set, fades by one step a frame over the note's last frames. Channel 2 holds volume
3 and, unless the top bit is set, takes pitch value 0 for the last three frames of a note. An end mark on channel 1 ends the
tune and silences channels 1 to 3 until the next one starts.

| Tune | Starts | Notes (channel 1, channel 2) | Length (Derived) | When it ends |
|---|---|---|---|---|
| 0 | A game starts (keypad start code) | 28, 30 | 448 frames, about 7.5 s | Silence. Play goes on while it sounds, except after a start code given during tune 4 (section 15.3) |
| 2 | The last try is lost (`func_A22D`) | 19, 16; four notes of channel 1 held without the fade | 256 frames, about 4.3 s | Silence |
| 4 | The fifth slot is filled | 24, 29 | 384 frames, about 6.4 s | Silence, and the five slots are drawn empty. No hop is taken and the clock stands still while it sounds |

The note counts include rests: 2 and 1 in tune 0, 2 and 1 in tune 2, 1 on channel 1 in tune 4. The lengths are each tune's channel-1 notes summed after scaling, in frames at 59.92 a second.

**Effects.** The per-frame handler plays them on channel 4. An effect that starts cuts off a hop's chirp, and a hop does
not start its chirp over the clock's warning or the pick-up sound.

| Effect | Starts | What it is |
|---|---|---|
| Hop | A hop begins | A pure tone whose pitch value falls from 25 to 5 in steps of 3, with two steps back up; Derived: 11 frames |
| Slot | The frog fills a slot | Two one-frame bursts with two silent frames between them, control value $8A |
| Clock warning | 20 steps left on the clock | A pure tone stepping through pitch values 180, 200 and 220, three times over; Derived: 9 steps of 6 frames, 54 frames |
| Pick-up | The frog touches the second frog | Four runs of three falling pitch values, each run starting lower than the last, from 131, 111, 91 and 71, then a single 29; Derived: 13 steps of 5 frames, 65 frames |
| Lost in the water | The splash sequence starts | A swell and a fade with POKEY's control bits $80: the volume rises at pitch value 8, then falls with the pitch value, which goes from 10 to 1 |
| Lost otherwise | The growing-shape sequence starts | A swell and a fade with control bits $20: the volume rises at pitch value 70, then falls while the pitch value goes from 17 up to 35 |

---

## 14. Technical summary

| Fact | Value |
|---|---|
| Cartridge | 8 KB, one linear chip at $A000-$BFFF; start vector $A000; diagnostic header, so no console title screen |
| Code | 39 functions in 6502 assembly; 4 data blocks |
| Interrupts | Deferred vertical blank `VerticalBlankDeferredHandler`, which holds the play rules and restarts each frame a chain of 13 display list interrupts from `DisplayListInterruptHandler1`, the last of which, `DisplayListInterruptHandler13`, plays the tunes; keypad `KeyboardImmediateHandler` |
| Graphics | Character playfield from two character sets ($2000, $1C00), 48 characters a row in the wide playfield; player-missile graphics at single-line resolution, players' memory from $2400 |
| Sound | POKEY, channels 1, 2 and 4 |
| Saving | None |

Boot, the main loop and the interrupt chain are on the [architecture page](../ARCHITECTURE.md); the hardware the game uses is
in [PLATFORM.md](../../PLATFORM.md); the cartridge's layout is in [FORMATS.md](../../FORMATS.md).

---

## 15. Design analysis

The game's own text is a handful of words, so most of this section is about behaviour a port or a rebuild should keep, and
about bytes the cartridge carries without using.

### 15.1 Stated against implemented

| The game's text says (Stated) | The code does (Implemented) |
|---|---|
| FAST, SLOW | SLOW adds 2 frames to the wait of eight of the nine rows and keeps lane 2 from doubling its step. Lane 2's wait is not lengthened |
| JOYSTICK, KEYPAD | JOYSTICK needs the stick held and a fresh press of the fire button for each hop. KEYPAD takes one code for each hop and no button |
| TIME | A bar of 15 cells of 8 steps; one step is 16 frames |
| 1UP, 2UP | Two scores. The second is drawn in every mode, in the background's colour value while one player plays |
| A copyright line that begins `@1983 PARKER BROS` | No code reads it, and the header gives the console no title to show |

The manual is not part of the cartridge, so nothing it states is compared here.

### 15.2 Content that exists but is not used

- **The copyright line.** 32 bytes at the end of the large data block, just before the header, read by no traced code. It
  begins with a year and a publisher. Two more words follow, which read as people's names (Inferred: a credit to the game's
  makers); this document leaves them out, because it names no person. The game shows no credit on the screen.
- **24 bytes between two functions** (`D_B6C4`, after `func_B6AF`). No traced code reads or reaches them. Derived: they
  decode as eleven 6502 instructions, the first a jump to $FFD1, an address in the console's own ROM (Inferred: a leftover
  fragment).
- **Three bytes** between the colour table and the display list in the large data block, read by no code.
- **Four colour bytes.** Of the 50 colour bytes that the per-frame handler copies into RAM, four, at $0505, $050F, $0511 and
  $051F, are read by no code.
- **The second player's copy of the row steps.** `func_A170` copies the nine delays and the nine steps for both players
  (`D_0531`, `D_0561`). The delays are read for each player; the steps are read only from the first copy (`D_053A`), so the
  second player's nine steps are written and never read.

### 15.3 Behaviours worth knowing

- **The lost-try sequence is timed by the processor, not by frames.** `func_A3C5` counts down in a loop, so the sequence lasts
  at least 0.459 s (Derived: pauses of 64, 64, 64, 128 and 176 passes, then 144, make 640 passes of 1,284 cycles each, 821,760
  cycles at 1.79 MHz) and longer by whatever the interrupts and the display take. The rows keep moving meanwhile. A port that
  runs the loop faster shortens it.
- **Every hop up scores.** The 10 points are given when a hop up begins, with no record of the rows already reached, so
  hopping down and up again scores again.
- **One row lies below the start.** A hop down is refused only from line 206 or lower, and the start is line 205. So one hop
  down from the start is taken, to line 221; from there a further hop down is refused and the hop back up scores nothing.
  Derived: at line 221 the frog's ten lines are lines 227 to 236 of the picture, and the display list's last line is line
  228, so the frog is drawn almost wholly below the score line. The frame that refuses a hop down does nothing else for the
  frog: it skips the frog's drawing, the copy of the colours, the item's step and every test of that frame, and the frog
  faces up when it is next drawn. With JOYSTICK chosen the line is tested before the fire button, so it is enough to hold
  the stick down, and it happens again every third frame while the stick is held. With KEYPAD chosen the refused code stays
  in force, so it happens again every third frame until another direction code comes, JOYSTICK is chosen or the try ends.
- **A start code does not clear the carried second frog.** Only a slot or a lost try clears `D_0698`, the flag that pays the
  extra 200 points. A start code, or keypad code $03 and then a start code, gives the frog its own colour back but leaves the
  flag. Derived, not observed: the first slot of the new game then pays 200 points more, unless a try is lost first.
- **The options shown after a two-player game are those of the player who was in turn.** Keypad code $03 and the end of a game point
  `gPointer_70` back at the first player's block, but `D_0699` and `D_054E` keep the values in play. Derived, not observed:
  when the second player was in turn, the screen shows the second player's options until the next start code, and an option
  key pressed before it stores the opposite of the second player's option as the first player's.
- **Water is tested only at rest.** A frog in a hop is not tested against the river (section 6.7).
- **The slot is tested at the first step.** The frog is judged when its hop into the top row begins, 12 lines before it
  would arrive, and a frog that passes is put straight back at the start.
- **The edge moves the frog before it loses the try.** A frog that leaves on the left is set to position 225 and one that
  leaves on the right to position 19, then the sequence plays there. Derived: at 225 the two players cover positions 225 to
  240, all to the right of the wide playfield (32 to 223); at 19 they cover 19 to 34, and the widest rows of the sequence
  reach position 33, two positions inside the playfield's left edge. A frog lost on a river row is still carried by that row
  while the sequence plays, as in every loss there but two: the splash, and a clock that runs out during a hop up or down. When the row itself carried the frog off an edge, the row
  goes on moving the sequence the same way, so the sequence comes back into the picture from the opposite edge. When the frog
  hopped off the edge against the row's direction, the row moves the sequence further away from the picture.
- **An item's end empties its slot without looking.** When an item's time is up the game draws that slot empty, whatever
  it holds. An exchange of players and a start code both redraw the five slots, so an item that shows then disappears, but
  neither clears the record of where the item was. Derived, not observed: in a two-player game an item showing when the turn
  changes can empty a slot the other player had filled, and in any game an item showing when the start code comes can empty a
  slot filled within the item's 240 frames.
- **The snake and the second frog appear by the fine scroll of the row below.** `func_B5A7` looks for a log's body at
  the left edge with the fine scroll of the next row down, where `func_B629` uses the row's own. Derived: the piece appears
  up to 3 positions early or late. The snake's test for open water uses the same scroll, so the snake also turns up to 3
  positions early or late.
- **The unseen marker.** Some gaps of the river rows hold a marker character whose glyph is blank, placed after a log, just before a
  group of turtles or, in a row with a single piece, alone in the open water up to ten characters before it. The frog's test treats it as water; the snake's test does not.
- **The player-mode key ends the game.** Keypad code $03 calls `func_B69C`, so switching between one and two players
  mid-game ends the game in progress.
- **A keypad code during a lost-try sequence has another result.** The sequence runs for at least 0.459 s with the keypad
  interrupt on, and when it ends `func_A22D` takes one try away without testing the state again. Derived, not observed: a
  start code given during the sequence sets five tries, so the new game begins with four; in two-player mode the second
  player's block then holds five, so the turn changes at once and the second player plays first. Keypad code $03 given during
  the sequence sets the tries to 0, the subtraction leaves 255, and the game goes on with 255 tries, with no end tune. The
  frog is then drawn from the first input read of each try, because the per-frame drawing tests the tries, not `D_0078`.
- **A keypad code is taken only after two frames without one.** The keypad routine ignores a code unless `D_052F` is 2 or
  more; every keypad interrupt sets `D_052F` to 0, and the per-frame handler adds 1 to it each frame.
- **The tune is a pause.** The five slots are drawn empty when tune 4 ends, not when they fill: the round counter has already
  advanced and the new rows are drawn while the filled slots still show. A port that drops or shortens the tune must still
  empty the slots and lift the pause at its end, about 6.4 s later (Derived, section 13).
- **A start code during tune 4 keeps the pause.** The pause that tune 4 sets is lifted only when a tune ends. A start code
  given while tune 4 plays starts tune 0 with the pause still on, so no hop is taken and the clock stands still until tune 0
  ends.
- **The music and the animations run on the display interrupt.** The tunes, the tries marks and the glyph animations step
  once per pass of the interrupt chain, which the per-frame handler restarts each frame; a port that runs them from its own
  frame loop keeps their timing only at 59.92 frames a second.
- **Colours change when the console's idle counter runs high.** In every frame, except during a lost-try sequence and in a frame that
  refuses a hop down, the 50 colour bytes are copied from the cartridge; while `D_0004` has its top bit set each is first combined with `D_0001`. A hop or a start
  code sets `D_0004` to a low value. The include file names the two `ATRACT` and `RTCLOK`, the console's attract counter and
  clock (Inferred: the console's screen saver). The two score colours are not among the 50 bytes. Derived, not observed: in
  one-player mode the 2UP label and number then no longer have the value of their changed background, and show.

**What the design does well (Inferred).** The clock is part of the playfield and of the score: the same bar shows the player
where the frog starts, how much time is left and what a slot is worth. Two sequences and two sounds show the player whether
the frog was lost in the water or in another way. And two players take fair turns with very little code: one exchange of 15 bytes of a
20-byte block at each lost try.

**What a follow-up would address (Inferred).** The hop that scores without progress, the row below the start, and the item
that can empty a filled slot read as oversights rather than as rules. The 2UP score that is drawn but hidden in a
one-player game costs time every frame for nothing.

---

## 16. Open questions

1. Do the keys named in section 5.2 give those codes on a real controller? The codes are read from the code; the keys come
   from general knowledge of the console, and the repository holds no map from code to key. It matters to anyone who wants to
   play or document the controls.
2. Is the row below the start meant? The same line number, 206, limits the hop down and the hop that scores, so the two
   rules agree with each other; whether the designers wanted a row there cannot be read from the code.
3. Does an item really empty a filled slot after a change of turn or a start code (section 15.3)? The code allows it; only a
   play test would show it.
4. What is the unseen marker for? The frog's test and the snake's test read it differently (section 15.3), and no other
   code tells it from open water.
5. How much of the sequence of a frog lost at the edge is seen (section 15.3)? It depends on the row's drift and on how
   much of the picture's border a television shows.
6. Are the two words after the publisher in the copyright line a credit, and what was the 24-byte fragment (section 15.2)?
   Nothing in the code reads either.
7. What does the manual say about the scoring and the extras? It would be the only Stated source for them, and it is not
   part of the cartridge.
8. Can a player give a keypad code inside the lost-try sequence, and does the game then go on with four or with 255 tries
   (section 15.3)? The code allows both; the sequence lasts about half a second, and only a play test would show it.

---

## 17. References

There is no formal industry standard for a GDD, and studios adapt the form to the project. This document combines the parts of
the established guidance that apply to a finished game.

| Used for | Source |
|---|---|
| Concept layout: introduction, second-person description, key features, genre, platform | Tim Ryan, [The Anatomy of a Design Document, Part 1](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-1-documentation-guidelines-for-the-game-concept-and-proposal), Gamasutra, 1999 |
| Functional layout: mechanics, elements, interface, art, sound, story, level diagram, asset revelation schedule, level seeds; a summary at the start of each section | Tim Ryan, [The Anatomy of a Design Document, Part 2](https://www.gamedeveloper.com/design/the-anatomy-of-a-design-document-part-2-documentation-guidelines-for-the-functional-and-technical-specifications), Gamasutra, 1999 |
| The one-page design, the flow chart, the timing diagram and the matrix of relationships | Stone Librande, [One-Page Designs](https://www.stonetronix.com/gdc-2010/), GDC 2010 |
| The beat chart | Scott Rogers, *Level Up! The Guide to Great Video Game Design*, Wiley; Nick Filatov, [Beat-chart: game designer's best friend](https://www.gamedeveloper.com/design/beat-chart-game-designer-s-best-friend), 2015 |
| A design document as reference material: a table of contents, a summary before each section, no back-story tome, no overkill, kept current | Richard Rouse III, [Game Design: Theory & Practice, 2nd ed., chapter 19](https://www.gamedeveloper.com/design/game-design-theory-practice-second-edition-not-all-game-design-documents-are-created-equal-) (excerpt) |

**Evidence.** The matched source in `src/`, the original's records as the repository's tools read them, and the asset manifest.
Nothing from the game's pictures is reproduced, and its text is paraphrased with short quotations.
