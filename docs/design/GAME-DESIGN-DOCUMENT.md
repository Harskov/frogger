# Frogger — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Frogger (Atari 5200) |
| **Version** | 0.3, 2026-11-29 |
| **Status** | Draft |
| **Coverage** | 38 of 39 game functions matched; last name pass 2026-11-26T08:15:24Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-11-26 | Skeleton |
| 0.2 | 2026-11-26 | First Draft: the game's frame from the 23 matched functions (start, tries, two players, rounds, slots, the lost-try sequences, sound set-up, keypad codes); play itself awaits the per-frame handler |
| 0.3 | 2026-11-29 | Second Draft: the display interrupt chain and the sound player matched, so the screen's bands, the animations, the tries marks and the three tunes with their lengths; the end of a round read from the per-frame code |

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
| **Inferred** | A reading of intent by the writer of this document | The layouts and the content order |

**Not play-tested.** The game has not been run for this document. Timings are Derived, level routes are read from the
layouts, and difficulty is reported as a count of hazards rather than a measured result.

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

**Hook (Inferred).** Steer a small figure across nine rows that slide sideways and into a row of five slots, with five tries,
alone or taking turns with a second player.

Every function but the per-frame handler `func_ABA1` (2,566 bytes) is matched. Where this Draft says what that handler does,
it reads the original's code at the address it gives; what else it does (what each row carries, what kills, how the figure
moves, what fills a slot) is not yet evidenced. What is here is the frame around play: starting, losing a try, taking turns,
finishing a round, the screen's bands and animations, and the three tunes.

| Fact | Value |
|---|---|
| Platform | Atari 5200, an 8 KB cartridge on one chip ($A000-$BFFF) |
| Start | Straight into the game: the header marks the cartridge diagnostic ($FF at $BFFD), so the console's own title screen is skipped |
| Players | One, or two taking turns (section 6.2) |
| Tries | 5 at the start; one more each time the round counter passes 4 (section 6.1) |
| Playfield | 9 rows, each drawn as two lines 96 bytes apart, refilled for each round, each scrolled sideways at its own speed |
| Goals | A row of five slots, each drawn empty or filled, kept for each player; filling all five ends the round (section 4) |
| Sound | Three two-voice tunes, 4 to 8 seconds long (Derived, section 13) |
| Text | A few option words the code reads: KEYPAD, JOYSTICK, and SLOW and FAST stored backwards; a copyright line no code reads |
| Input | The keypad, read by its own interrupt (section 5); the stick and the fire button by the per-frame code |
| Set-piece encounters | None in the matched code |

**Core loop.** The decisions come from the per-frame code; what follows each one is matched.

```mermaid
flowchart LR
    A["Start code on the keypad"] --> B["Sound 0; five tries; empty slots"]
    B --> C["Play: the per-frame code"]
    C --> D{"Try lost?"}
    D -->|"Yes"| E["Five-frame sequence; one try used"]
    E --> F{"Tries left, here or for the other player?"}
    F -->|"Yes"| G["Figure back at its start; the other player's turn in two-player mode"]
    G --> C
    F -->|"No"| H["Sound 2; the figure is removed"]
    C --> K{"All five slots filled?"}
    K -->|"Yes"| L["Sound 4; round counter plus one"]
    L --> J["Nine rows redrawn; at 5 back to 0 and one try more"]
    J --> M["Slots emptied when sound 4 ends"]
    M --> C
```

**Pillars (Inferred).**

1. **Quick tries.** A lost try costs about half a second of animation and the figure is back at its start (section 15.3).
2. **Two players on one cartridge.** Each player keeps their own tries, round, slots and two keypad options, swapped in at
   a lost try in two-player mode while the other player has tries.
3. **A cycle of five rounds.** The round counter runs 0 to 4 and wraps, paying one try for each pass; the matched code has no
   last round.

---

## 3. Game concept

### 3.1 Introduction

Frogger on the Atari 5200 is an 8 KB cartridge that starts the moment the console is switched on. The console reads no title
from it; its only other text is a copyright line with the year 1983, which no code reads. The player guides one small figure while nine rows of the playfield are
redrawn for each of five rounds in a cycle, and up to two players take turns.

### 3.2 Description

You start a game from the keypad. A two-voice sound begins, a row of five empty slots is drawn, and your figure appears low on
the screen: a small shape whose right half mirrors its left, built from two sprites side by side. Nine rows of the playfield
are filled for the first round, and each slides sideways at its own pace in its own colours. A row of marks counts the tries you
have after this one. When you lose a try, five frames replace the figure, the last two held longer than the first three,
and then it is back where it started. Each try runs against a clock of about half a minute. Fill all five slots and a third
tune plays: your figure takes no move while it plays, the next round's rows are drawn at once, and the slots stand empty
again when the tune ends. When your last try is lost a different sound starts and your figure is removed.
With two players, the game hands over to the other player after each lost try while that player has tries left, and puts back
their slots, their round and their options as they left them.

### 3.3 Key features

- Five tries, and one more for each completed cycle of five rounds.
- Two players in turns, each with their own tries, round, slots and options.
- Keypad codes during play: one starts a game, one switches two-player mode, two toggle per-player options (FAST or SLOW
  rows, stick or keypad control), and four give the keypad's moves.
- A clock on every try: about 32 seconds (Derived, section 6.1).
- Nine playfield rows refilled for each round from per-round tables, each scrolled sideways at its own speed.
- Three two-voice tunes: one to start a game, one when it is lost, one when a round's five slots are filled.

### 3.4 Genre, platform and audience

**Genre (Inferred):** an action game of crossing rows of moving things to reach goals, from the nine rows, the five slots and
the title. **Platform:** Atari 5200, one 8 KB cartridge, the joystick controller with its keypad. **Audience:** none is recorded.

---

## 4. Core gameplay

The matched code holds the game's frame: how a game starts and ends, what a lost try does, and how rounds advance. What
happens inside a round is in the unmatched per-frame code.

**Objectives.** Within a round: fill the five slots. The per-frame code (the original's at $B0D0) tests the first character of
all five slots for the filled shape ($67); when every one holds it, it starts sound 4, sets `D_069D` and adds one to the round
counter. When sound 4 ends, `func_AA9D` calls `func_B6DC` and `func_B61A`, and the five slots are drawn empty for the next
round. What fills one slot is not yet evidenced. Across rounds: the counter `D_0693` (Inferred: the round) runs 0 to 4. Each time it changes, the main loop of `func_A0A6` redraws the
nine rows for the new value through `func_A41A`; a value of 2 or more is also kept in `D_069E`, and a value of 5 sets it back to
0 and adds one try.

**Lose state.** When `D_0689` is set (by the per-frame code), `func_A22D` plays the five-frame sequence and takes one try from
`D_069B`. While tries remain, `func_A371` puts the figure back at its start. At zero, with no other player holding tries,
`func_A3CF` starts sound 2 and `func_B69C` clears the play state, after which the figure is no longer drawn.

**Win state.** None in the matched code: the round counter wraps, so a game ends only when the tries run out (Inferred: an
endless game played for a score).

**Game flow.** The cartridge starts into the game screen; the BIOS's title screen is skipped. A start code begins a game, and
keypad code $03 ends any game in progress as it switches the player mode. After a game ends the screen stays and the next
start code begins again.

---

## 5. Player character and controls

### 5.1 The figure

The figure is two 8-pixel players side by side (player 1 eight positions to the right of player 0), the shape 8 pixels wide (the inner four of each player) and 10 lines tall, left and right halves mirror images: `func_A0A6` builds a bit-reversed copy of the image for the right half. It
starts at horizontal position 120 and line 205 of the player memory (`func_A371`), and `func_A371` draws it there only while `D_0078` is set
(from the start code until `func_B69C`); the per-frame code also writes the players' memory. A second copy of the same image is written into players 2 and 3 from line 93 (`func_B6AF`). Players 2 and 3 hold three other
images too (section 7), and four display interrupts give them a new position in their band (`D_0692`, `D_0682`, `D_0696`,
`D_0684`). `D_0696`, the fifth band's position, moves by the fourth row's step and wraps between $21 and $E1 (the original's
at $ACCB), so whatever that band shows of players 2 and 3 travels with that row. Which band the copy's lines fall in and what
it stands for in play are not yet evidenced.

### 5.2 Controls

The keypad has its own interrupt, `func_A640`. It acts only when `D_052F` is 2 or more, and every keypad interrupt sets
`D_052F` back to 0, so one press is taken at most until something else counts it up again.

| Keypad code | Effect |
|---|---|
| $09 or $19 (low four bits 9) | Starts a game: five tries, sound 0, the play state reset, five empty slots |
| $03 | Switches two-player mode on or off, and ends any game in progress |
| $07 | Toggles `D_0699` between 0 and 2, kept for the current player: shown as FAST at 0 and SLOW at 2; at 2 every row but one waits 2 frames longer between steps (section 6.3) |
| $05 | Inverts `D_054E`, kept for the current player: shown as JOYSTICK while it is 0 and KEYPAD otherwise; while it is set the keypad's moves are used instead of the stick's |
| $1D, $0D, $17, $13 | Set the keypad's move `D_054F` to -4, 4, -3 and 3: the stick's vertical and horizontal moves (below) |
| Any other code | Nothing |
| The stick | Read by the per-frame code (the original's at $ADD2) from the pair of axes the current player's controller number selects: past a threshold, the vertical axis gives -4 or 4 and the horizontal -3 or 3 (Inferred: up, down, left and right) |
| The fire button | Not yet evidenced: read by the per-frame code by the same controller number (Inferred: each player uses their own controller) |

Which keys give these codes is an open question (section 16).

### 5.3 Movement

A move is 4 lines vertically or 3 positions horizontally, from the stick or the keypad (section 5.2). No move is taken while
tune 4 plays (the original's at $AD96). Not yet evidenced: how the per-frame code applies a move to the figure (from $ADF9),
and how often.

---

## 6. Systems

Four systems are in the matched code: tries, two players in turns, rounds and slots. Their meanings are Inferred from what the
code does with them; their mechanics are Implemented.

### 6.1 Tries

`D_069B` (Inferred: tries, or lives) is set to 5 by the start code, loses one at each lost try, and gains one each time the round
counter wraps from 5 to 0. At zero the game is over, unless the other player in two-player mode still has tries.

Each try has a clock: `func_A371` sets `D_0691` to 120 when the figure is put at its start, and the per-frame code takes one
from it every 16 frames while tries remain (the original's at $B1AE); when it passes 0 the try is lost ($B180). With 20 left
it sets `D_0525`, the twelfth band's playfield colour 3, to $30 ($B1CB). Derived: 121 steps of 16 frames, about 1,930 frames,
about 32 s at 59.92 frames a second. The clock stands still while tune 4 plays ($B1A9).

### 6.2 Two players in turns

Keypad code $03 toggles `D_0074`. Each player has a block of state, at $0600 and $0620, that `D_0070` and `D_0072` point at.
When a try is lost in two-player mode and the other player's block holds tries, `func_A22D` exchanges what is in play with that
block: the tries, `D_0693` to `D_0697` except `D_0696`, `D_069E`, `D_0540`, the five slots, `D_007A`, and the two options the
keypad toggles (`D_0699`, `D_054E`); it also swaps `D_0523` with `D_0524` and the two block pointers. Five bytes of each block are not exchanged but read in
place, among them a controller number that `func_A170` sets to 1 for the second player (Inferred: each player plays on
their own controller). When the other player
has no tries left, the current player plays on while they have tries.

### 6.3 Rounds

`D_0693` (Inferred: the round) selects, through tables in RAM, each of the nine rows' gaps, run counts and run lengths for
`func_A41A`. Each row is drawn as two lines 96 bytes apart, and each line's first 48 bytes are repeated after it (Inferred:
so the row can scroll sideways without a seam). The rows do scroll: nine display interrupts each set the horizontal scroll for
their band from their own byte, `D_0080` to `D_0088`. Each row moves one step at a time, its direction its own: `func_A170`
copies the steps into `D_053A` onward, +1, -1, +1, +1, -1, -1, +1, -1, +1 from the first row to the ninth. A row steps only
when its own delay counter runs out (the original's at $AC72); the counter reloads from the current player's delays (copied
by `func_A170` into `D_0531` for the first player and `D_0561` for the second: 3, 2, 1, 2, 4, 3, 2, 2, 3 frames at the start),
plus `D_0699` for every row but the seventh (SLOW, section 5.2). The step is added to the row's scroll byte ($ACED), and the
row's line address moves by one character each time the fine scroll leaves the range 0 to 3. From time to time the per-frame
code replaces the first eight rows' delays with one of four sets of eight at random ($ABE3-$AC18), on a countdown that
steps every 61 frames. So each row's pace changes during play, and differs between the two players.

### 6.4 Slots

Five slots stand in a row, 8 characters apart. `func_B5F3` draws one empty (character codes $60 to $65 over two lines) and
`func_B5CC` draws one filled ($67 to $6D); a game starts with all five empty (`func_B61A`). The slots are part of each player's
block, so each player sees their own. The per-frame code reads, through `func_B629`, the character at the figure's place
(the original's at $B010): unless it is an empty slot's $60, a try is lost ($B023). What then fills the slot is not yet
evidenced.

### 6.5 Who can be hurt by what

Not yet evidenced: the matrix itself. The per-frame code sets `D_0689`, a lost try, in three places: after a test that
includes the figure's collisions with the playfield (P0PF, P1PF; the original's from $B167 to $B171), which the slot test
of section 6.4 also reaches, at $AFE7 after it places the figure's second player, and when the try's clock runs out ($B180,
section 6.1); it sets `D_068A`, which chooses the
lost-try sequence, at $B133. Which rows and which pieces those tests catch, for which forms, needs that code read whole.

---

## 7. Gameplay elements

**Two moving images.** Players 2 and 3 carry an image at line 83 and another at line 132 of their memory. `func_A814`
redraws both every 7 frames from four frames of animation, each from one of two image sets chosen by the sign of `D_0683`
or `D_0685`, the bytes after the positions two bands use (`D_0682`, `D_0684`; Inferred: the direction each moves). The
per-frame code (the original's at $AC2B) moves `D_0684` by one position every 2 frames in the direction of `D_0685`'s sign,
and gives `D_0685` a random value whenever `D_0684` stands at 0. While `D_069E` is 0, which it is until the round counter
first reaches 2, the per-frame code holds both positions at 0 ($B51B), so the two images take part only from then on. What
either image is, and what it does to the figure, is not yet evidenced.

**A third image.** The per-frame code copies six bytes into players 2 and 3 at line 38 (the original's at $B20E), player 2's
from one of two images, and the first band places it from `D_0692` ($B03F, $B06D). What it shows is not
yet evidenced.

**The rows' contents.** Not yet evidenced: the nine rows' contents for each round come from tables the copy table places in
RAM (read through `D_3327`, `D_333B` and the row pointers `D_33E5` and `D_33F7`), and what they place is in the unmatched
per-frame code.

---

## 8. Bosses

Not yet evidenced: the matched code has no set-piece encounter; the unmatched per-frame code would show one if it exists.

---

## 9. Story

Not applicable: the cartridge holds no story. The only text its code reads is the option words of section 11.2, its one other
text is a copyright line, and the manual is not part of the cartridge.

---

## 10. Level design

### 10.1 Structure

The unit is the round: five in a cycle (`D_0693` 0 to 4), each finished by filling the five slots (section 4), each with its
nine rows drawn by `func_A41A` from that round's tables and three bands' colours taken from tables by the round (section 12),
and each pass through the five paying one try (section 6.1). This is read from the matched code and the per-frame code's slot
test. The cartridge keeps no record of a round's contents in a form the facts count, so the tables below are held in prose.

### 10.2 Beat chart

Not yet evidenced: what each round's rows place (section 7) and how fast each moves, which a reading of the round tables and
of the per-frame code round by round would give.

### 10.3 Pacing

Not yet evidenced: a count per round needs the same reading as the beat chart.

### 10.4 Element schedule

Not yet evidenced: which elements a round introduces needs the same reading.

### 10.5 Level seeds

Not yet evidenced: each round's start and goals are the same for every round (the figure's start, the five slots); what sets
one round apart is in its tables, not yet read.

---

## 11. User interface

### 11.1 Screens

One screen: the cartridge starts into the game screen, with no title screen of its own and the console's skipped. Other
screens: Not yet evidenced.

### 11.2 The in-game display

- The row of five slots (section 6.4).
- The tries: up to five marks, one for each try after the one in play, redrawn every frame by `func_A814` from `D_069B`, in
  the same screen line as the option words (`D_101D` on; the words at $1004 and $1010).
- Two six-digit numbers, one for each player's block ($0600 and $0620), drawn by `func_B659` from three BCD bytes each with
  their leading zeros left blank, the first with $D0 and the second with $90 added to each digit (the original's at $B26A).
  Inferred: the two players' scores, each in its player's colour: those top bits select playfield colours 3 and 2 in ANTIC's
  four-colour text modes, which the last display interrupt sets from `D_0523` and `D_0524`.
- The options, written by the per-frame code each frame ($B288): FAST or SLOW for `D_0699` (the letters TSAFWOLS stored
  backwards), and JOYSTICK or KEYPAD for `D_054E`, the two options keypad codes $07 and $05 toggle.

### 11.3 Feedback

A lost try is shown by a five-frame sequence in the figure's place and one mark fewer; a tune starts the game, ends it, and
marks a round's five slots filled (sections 12, 13).

---

## 12. Art direction

**Style.** Character graphics for the playfield, from two character sets (the first display interrupt selects $2000, the
seventh $1C00) with colours rewritten down the screen by a chain of thirteen display interrupts, and player graphics at
single-line resolution for the figure.

**Bands.** The chain cuts the screen into bands, each with its own colours, read from bytes of its own (`D_0501` to
`D_0525`) and, in three bands, from tables indexed by the round counter (`D_04F1`, `D_04F6`, `D_04FB`), so those colours
change from round to round. Nine bands also take their own horizontal scroll (section 6.3): five above the seventh interrupt, where the
character set changes and the background takes `D_0510`, and four below it. The twelfth interrupt sets the background again,
with no scroll, and the last sets two colours from `D_0523` and `D_0524`, which the two players' turns exchange (section 6.2).

**Animation.** `func_A814` runs four glyph animations each frame, each on a countdown of its own: two frames that alternate
every 80 frames in four glyphs of the upper set, three frames changed every 6 frames in the lower set, and two cycles of
three and eight frames whose timing comes from tables, both in the upper set. The moving images of section 7 and the two
lost-try sequences below are the rest of the animation the matched code holds.

**The figure.** A small symmetric shape 8 pixels wide and 10 lines tall, narrow at its top and widest near its bottom.

**Losing a try.** Two five-frame sequences, chosen by `D_068A`. In one, a ring of single dots around a small centre spreads
outward over four frames, coloured $84, $88, $8A and $8E (one hue, brightening). In the other, a solid symmetric shape grows
from 10 to 14 pixels wide and from 10 to 12 lines over four frames, coloured $DC, $DA, $D8 and $D4 (one hue, darkening). Both
end on the same fifth frame, a shape of 16 lines, coloured $1E.

**Asset budget.** The whole game is 8,192 bytes. One data block of 2,320 bytes holds the figure's images, the tables and the text.

---

## 13. Audio

The game has three tunes, each for two pure-tone voices on POKEY channels 1 and 2. `func_A3CF` starts one by its index
(0, 2 or 4): it points `D_00E0` and `D_00E2` at the tune's two lists of notes and sets a length factor, 5, 2 or 4. The last
display interrupt, `func_AA9D`, plays them, so the tunes advance once a frame: the per-frame code points the display
interrupt back at the first handler each frame (the original's at $AC63). A note is two bytes, a pitch and a length; the
length is scaled by the factor (the length plus half of it times the factor, `func_AB8E`). Channel 1 starts each note at
volume 5 and, unless the length byte's top bit is set, fades by one step a frame while the note's count runs from 5 down to 2; channel 2
holds volume 3 and, unless the same bit is set, has its pitch cleared for the note's last three frames (Derived: POKEY's 64 kHz
clock then gives about 32 kHz, above hearing). An end mark on channel 1 ends the tune and silences channels 1 to 3 until the
next one starts; an end mark on channel 2 only stops that voice.

| Tune | Starts | Notes (channel 1, channel 2) | Length (Derived) | When it ends |
|---|---|---|---|---|
| 0 | A game starts (keypad start code) | 28, 30 | 448 frames, about 7.5 s | Silence |
| 2 | The last try is lost (`func_A22D`) | 19, 16; four notes of channel 1 held without the fade | 256 frames, about 4.3 s | Silence |
| 4 | All five slots are filled (the per-frame code at $B0E3) | 24, 29 | 384 frames, about 6.4 s | Silence, and `func_B6DC` and `func_B61A`: the slots are drawn empty |
| Channel 4 | Written by the per-frame code (8 pitch and 14 control stores) | Not yet evidenced | Not yet evidenced | Not yet evidenced |

The lengths are each tune's channel-1 notes summed after scaling, in frames at the NTSC console's 59.92 a second.

---

## 14. Technical summary

| Fact | Value |
|---|---|
| Cartridge | 8 KB, one linear chip at $A000-$BFFF; start vector $A000; diagnostic header, so no console title screen |
| Code | 39 functions in 6502 assembly; 4 data blocks |
| Interrupts | Deferred vertical blank `func_ABA1`, which restarts each frame a chain of 13 display list interrupts from `func_A6DD`, the last of which plays the tunes; keypad `func_A640` |
| Graphics | Character playfield from two character sets ($2000, $1C00); player-missile graphics at single-line resolution, players' memory from $2400 |
| Sound | POKEY, channels 1 to 4 |
| Saving | None |

Boot, the main loop and the interrupt chain are on the [architecture page](../ARCHITECTURE.md); the hardware the game uses is
in [PLATFORM.md](../../PLATFORM.md); the cartridge's layout is in [FORMATS.md](../../FORMATS.md).

---

## 15. Design analysis

### 15.1 Stated against implemented

Not applicable: no author's text states a behaviour to compare. The cartridge's text is option words and a copyright line,
and the manual is not part of it.

### 15.2 Content that exists but is not used

The copyright line at the end of the large data block, 32 bytes before the header, is read by no traced code. Beyond it: Not
yet evidenced: a full reading of the per-frame code and of the data block, which would show any table no code reaches.

### 15.3 Behaviours worth knowing

- **The lost-try sequence is timed by the processor, not by frames.** `func_A3C5` counts down in a loop, so the sequence lasts
  at least 0.459 s (Derived: pauses of 64, 64, 64, 128 and 176 passes, then 144, make 640 passes of 1,284 cycles each, 821,760
  cycles at 1.79 MHz) and longer by whatever the interrupts and the display take. A port that runs the loop faster shortens it.
- **One byte is not exchanged.** The exchange of player blocks skips `D_0696`, between `D_0695` and `D_0697`; `func_A41A`
  sets it to 0 at each round's redraw, and a display interrupt uses it as players 2 and 3's position (Inferred: so the
  exchange need not carry it).
- **The player-mode key ends the game.** Keypad code $03 calls `func_B69C`, so switching between one and two players mid-game
  ends the game in progress.
- **A key needs the gate.** A keypad code is ignored unless `D_052F` is 2 or more, and every keypad interrupt resets it.
- **The tune is a pause.** The five slots are drawn empty when tune 4 ends, not when they fill: the round counter has already
  advanced and the new rows are drawn while the filled slots still show. Until the tune's end mark, the figure takes no move
  and the try's clock stands still ($AD96, $B1A9). A port that drops or shortens the tune must still empty the slots and lift
  that pause at its end, about 6.4 s later (Derived, section 13).
- **The music and the animations run on the display interrupt.** The tunes, the tries marks and the glyph animations step
  once per pass of the interrupt chain, which the per-frame code restarts each frame; a port that runs them from its own
  frame loop keeps their timing only at 59.92 frames a second.

**What the design does well (Inferred).** It gives two players a fair alternation in very little code: one exchange of 15
bytes of a 20-byte block at each lost try. **What a follow-up would address (Inferred).** Matching the per-frame code, which holds play.

---

## 16. Open questions

1. Which keypad keys give the codes $09 and $19, $03, $07, $05, $1D, $0D, $17 and $13? The controls table names codes, not
   keys, and the pack holds no map from code to key.
2. Which collisions, on which rows, lose a try, and which choose the second lost-try sequence? The places that set `D_0689`
   and `D_068A` are known (section 6.5); the tests before them are the hurt matrix.
3. How does the per-frame code apply a move of 4 lines or 3 positions to the figure, and how often (section 5.3)?
4. What fills a slot? The round ends when all five are filled (section 4); what fills one is in the per-frame code, not yet
   read that far.
5. What do players 2 and 3 show: the second copy of the figure and the three images of section 7?
6. Does `D_069E`, which holds the two moving images back until the round counter first reaches 2, do anything else?
7. What does `D_068C` time? The seventh display interrupt counts it down once every 240 frames (Derived: about 4 s), and the
   per-frame code sets it to a random 4 to 7 and acts when it goes below 0 ($AF08). Derived: the countdown runs on its own, so
   the first step comes 1 to 240 frames after the set: 961 to 1,920 frames, about 16 to 32 s. What happens then is not yet
   evidenced.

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
