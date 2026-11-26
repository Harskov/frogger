# Frogger — Game Design Document

| | |
|---|---|
| **Document** | Game Design Document (GDD), retrospective |
| **Game** | Frogger (Atari 5200) |
| **Version** | 0.2, 2026-11-26 |
| **Status** | Draft |
| **Coverage** | 23 of 39 game functions matched; last name pass 2026-11-26T08:15:24Z |
| **Source of truth** | The matched source in `src/` and the original's records. Where this document and the source disagree, the source wins |

| Version | Date | Change |
|---|---|---|
| 0.1 | 2026-11-26 | Skeleton |
| 0.2 | 2026-11-26 | First Draft: the game's frame from the 23 matched functions (start, tries, two players, rounds, slots, the lost-try sequences, sound set-up, keypad codes); play itself awaits the per-frame handler |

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

This Draft rests on 23 of the 39 functions. The per-frame handler that runs play itself (`func_ABA1`, 2,566 bytes) is not
matched, so what moves, what kills and what fills a slot are not yet evidenced. What is here is the frame around play:
starting, losing a try, taking turns, the rounds, the screen's fixed parts and the sounds' set-up.

| Fact | Value |
|---|---|
| Platform | Atari 5200, an 8 KB cartridge on one chip ($A000-$BFFF) |
| Start | Straight into the game: the header marks the cartridge diagnostic ($FF at $BFFD), so the console's own title screen is skipped |
| Players | One, or two taking turns (section 6.2) |
| Tries | 5 at the start; one more each time the round counter passes 4 (section 6.1) |
| Playfield | 9 rows, each drawn as two lines 96 bytes apart, refilled for each round |
| Goals (Inferred) | A row of five slots, each drawn empty or filled, kept for each player |
| Text | A few option words the code reads: KEYPAD, JOYSTICK, and SLOW and FAST stored backwards; a copyright line no code reads |
| Input | The keypad, read by its own interrupt (section 5); the stick and the fire button by the per-frame code |
| Set-piece encounters | None in the matched code |

**Core loop.** The two decisions come from the per-frame code, which is not matched; what follows each one is.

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
    C --> I{"Round counter changed?"}
    I -->|"Yes"| J["Nine rows redrawn; at 5 back to 0 and one try more"]
    J --> C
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
are filled for the first round. When you lose a try, five frames replace the figure, the last two held longer than the first
three, and then it is back where it started. When your last try is lost a different sound starts and your figure is removed.
With two players, the game hands over to the other player after each lost try while that player has tries left, and puts back
their slots, their round and their options as they left them.

### 3.3 Key features

- Five tries, and one more for each completed cycle of five rounds.
- Two players in turns, each with their own tries, round, slots and options.
- Keypad codes during play: one starts a game, one switches two-player mode, two toggle per-player options, and four set a
  signed value of 3 or 4 whose use is not yet evidenced.
- Nine playfield rows refilled for each round from per-round tables.

### 3.4 Genre, platform and audience

**Genre (Inferred):** an action game of crossing rows of moving things to reach goals, from the nine rows, the five slots and
the title. **Platform:** Atari 5200, one 8 KB cartridge, the joystick controller with its keypad. **Audience:** none is recorded.

---

## 4. Core gameplay

The matched code holds the game's frame: how a game starts and ends, what a lost try does, and how rounds advance. What
happens inside a round is in the unmatched per-frame code.

**Objectives.** Within a round: Not yet evidenced: the per-frame code that fills a slot and advances the round counter. Across
rounds: the counter `D_0693` (Inferred: the round) runs 0 to 4. Each time it changes, the main loop of `func_A0A6` redraws the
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
(from the start code until `func_B69C`); the per-frame code also writes the players' memory. A second copy of the same image is written into players 2 and 3 from line 93 (`func_B6AF`), and the display interrupts set
players 2 and 3's position from a different byte in each band (`D_0692`, `D_0682`, `D_0696`); which band its lines fall in
and what it stands for in play are not yet evidenced.

### 5.2 Controls

The keypad has its own interrupt, `func_A640`. It acts only when `D_052F` is 2 or more, and every keypad interrupt sets
`D_052F` back to 0, so one press is taken at most until something else counts it up again.

| Keypad code | Effect |
|---|---|
| $09 or $19 (low four bits 9) | Starts a game: five tries, sound 0, the play state reset, five empty slots |
| $03 | Switches two-player mode on or off, and ends any game in progress |
| $07 | Toggles `D_0699` between 0 and 2, kept for the current player |
| $05 | Inverts `D_054E`, kept for the current player |
| $1D, $0D, $17, $13 | Set `D_054F` to -4, 4, -3 and 3 |
| Any other code | Nothing |
| The stick and the fire button | Not yet evidenced: read by the per-frame code, which reads a fire button by the controller number in the current player's block (Inferred: each player uses their own controller) |

Which keys give these codes is an open question (section 16).

### 5.3 Movement

Not yet evidenced: the figure is moved by the per-frame code, which is not matched.

---

## 6. Systems

Four systems are in the matched code: tries, two players in turns, rounds and slots. Their meanings are Inferred from what the
code does with them; their mechanics are Implemented.

### 6.1 Tries

`D_069B` (Inferred: tries, or lives) is set to 5 by the start code, loses one at each lost try, and gains one each time the round
counter wraps from 5 to 0. At zero the game is over, unless the other player in two-player mode still has tries.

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
so the row can scroll sideways without a seam; the display interrupts write the horizontal scroll register).

### 6.4 Slots

Five slots stand in a row, 8 characters apart. `func_B5F3` draws one empty (character codes $60 to $65 over two lines) and
`func_B5CC` draws one filled ($67 to $6D); a game starts with all five empty (`func_B61A`). The slots are part of each player's
block, so each player sees their own. What fills a slot is not yet evidenced.

### 6.5 Who can be hurt by what

Not yet evidenced: the per-frame code reads the collision registers for the figure's two players against the playfield (P0PF,
P1PF), and which collisions set `D_0689` and choose a sequence through `D_068A` is in that unmatched code.

---

## 7. Gameplay elements

Not yet evidenced: the nine rows' contents for each round come from tables the copy table places in RAM (read through
`D_3327`, `D_333B` and the row pointers `D_33E5` and `D_33F7`), and the per-frame code that moves them is not matched.

---

## 8. Bosses

Not yet evidenced: the matched code has no set-piece encounter; the unmatched per-frame code would show one if it exists.

---

## 9. Story

Not applicable: the cartridge holds no story. The only text its code reads is the option words of section 11.2, its one other
text is a copyright line, and the manual is not part of the cartridge.

---

## 10. Level design

Not yet evidenced: the round's nine rows come from tables the matched `func_A41A` reads, but what they place (section 7) and
how a round is finished are in the unmatched per-frame code; a reading of those tables round by round would evidence the beat
chart, the pacing and the element schedule.

---

## 11. User interface

### 11.1 Screens

One screen: the cartridge starts into the game screen, with no title screen of its own and the console's skipped. Other
screens: Not yet evidenced.

### 11.2 The in-game display

- The row of five slots (section 6.4).
- A six-digit number drawn by `func_B659` from three BCD bytes, its leading zeros left blank (Inferred: a score).
- The option words the per-frame code reads: KEYPAD and JOYSTICK, and the letters TSAFWOLS, which read backwards are SLOW and
  FAST, followed by the characters `26:2,Q`. Inferred: the two options keypad codes $07 and $05 toggle; an open question.

### 11.3 Feedback

A lost try is shown by a five-frame sequence in the figure's place and a sound starts the game and ends it (sections 12, 13).

---

## 12. Art direction

**Style.** Character graphics for the playfield, from two character sets (the first display interrupt selects $2000, a later
one $1C00) with colours rewritten
down the screen by a chain of thirteen display interrupts, and player graphics at single-line resolution for the figure.

**The figure.** A small symmetric shape 8 pixels wide and 10 lines tall, narrow at its top and widest near its bottom.

**Losing a try.** Two five-frame sequences, chosen by `D_068A`. In one, a ring of single dots around a small centre spreads
outward over four frames, coloured $84, $88, $8A and $8E (one hue, brightening). In the other, a solid symmetric shape grows
from 10 to 14 pixels wide and from 10 to 12 lines over four frames, coloured $DC, $DA, $D8 and $D4 (one hue, darkening). Both
end on the same fifth frame, a taller shape of 16 lines, coloured $1E.

**Asset budget.** The whole game is 8,192 bytes. One data block of 2,320 bytes holds the figure's images, the tables and the text.

---

## 13. Audio

Two pure-tone voices on POKEY channels 1 and 2, starting at volumes 5 and 3, are set up by `func_A3CF` for a sound chosen by
index, which also sets the frequencies of channels 1 to 3 to 0. The notes are then played by the last display interrupt,
`func_AA9D` (not yet matched), which reads the two sequence pointers `func_A3CF` set and writes channels 1 to 3.

| Sound | Starts | Stops |
|---|---|---|
| 0 | A game starts (keypad start code) | Not yet evidenced |
| 2 | The last try is lost | Not yet evidenced |
| Others | Chosen by the per-frame code | Not yet evidenced |
| Channel 4 | Written by the per-frame code (8 frequency and 14 control stores) | Not yet evidenced |

---

## 14. Technical summary

| Fact | Value |
|---|---|
| Cartridge | 8 KB, one linear chip at $A000-$BFFF; start vector $A000; diagnostic header, so no console title screen |
| Code | 39 functions in 6502 assembly; 4 data blocks |
| Interrupts | Deferred vertical blank `func_ABA1`; a chain of 13 display list interrupts from `func_A6DD`; keypad `func_A640` |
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

**What the design does well (Inferred).** It gives two players a fair alternation in very little code: one exchange of 15
bytes of a 20-byte block at each lost try. **What a follow-up would address (Inferred).** Matching the per-frame code, which holds play.

---

## 16. Open questions

1. Which keypad keys give the codes $09 and $19, $03, $07, $05, $1D, $0D, $17 and $13? The controls table names codes, not
   keys, and the pack holds no map from code to key.
2. What sets `D_0689` (a lost try) and `D_068A` (which sequence plays)? This is the hurt matrix.
3. What do the values -4, 4, -3 and 3 in `D_054F` do? They may be movement steps or speeds.
4. Are keypad codes $07 and $05 the SLOW and FAST and the KEYPAD and JOYSTICK options the text suggests?
5. What advances the round counter, and what fills a slot? These are the objectives within a round. The unmatched per-frame
   code appears to advance it when all five slots read filled; matching it would settle this.
6. What does the second copy of the figure in players 2 and 3 show?
7. What are the characters `26:2,Q` after JOYSTICK, and what does `D_069E` hold? (Inferred: `D_0523` and `D_0524` are
   colours, one per player, since the last display interrupt reads them and writes two playfield colours.)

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
