# audio

POKEY's sound channels. One function is labelled audio. The last display list interrupt handler `DisplayListInterruptHandler13` plays the
tune it starts on channels 1 and 2, and the deferred vertical blank `VerticalBlankDeferredHandler` plays six effects on channel 4; both
carry the platform label as interrupt handlers.

How this page describes a sound. A frequency is the byte written to AUDF1, AUDF2 or AUDF4. A pitch in Hz is computed
from it: POKEY's 64 kHz clock divided by twice the byte plus one, since AUDCTL stays 0 (only the start routine's clear
of the registers writes it). The kind of sound is read from the top three bits of the AUDC value by Atari's hardware
manual: %101 a pure tone, %100 noise from the 17-bit counter, %001 a tone gated by the 5-bit counter. The low four bits
are the volume. Nothing here was heard, because the host runs no emulator.

## Functions

- `func_A3CF`: called from `func_A22D`, the keypad handler `KeyboardImmediateHandler` and the vertical blank `VerticalBlankDeferredHandler`; writes
  POKEY's channels 1 to 3 (AUDF1-AUDF3, AUDC1, AUDC2) and reads `D_B6ED`. It starts a tune by the index in X: it
  takes channel 1's list pointer from `D_B6ED`+X and channel 2's from `D_B6ED`+6+X into $00E0 and $00E2, keeps the
  index in `D_2974`, sets channels 1 and 2 to pure tone at volumes 5 and 3, zeroes the frequencies of channels 1 to 3,
  clears the end flags `D_069C` and `D_069A` and sets the length factor `D_2873`. `DisplayListInterruptHandler13` then steps the two lists
  once a frame (`ARCHITECTURE.md`, "Sound").

## The three tunes

The first 312 bytes of `D_B6ED` are the tunes: six pointers, then six lists. A list is two-byte entries, a frequency
and a length, and ends with $FF (a second $FF follows two of the lists). `func_AB8E` turns a length into frames: the
length plus the factor times half the length. Every length in the lists is even, so a unit of length is 3.5 frames
at factor 5, 2 at factor 2 and 3 at factor 4. An entry with frequency 0 is counted below as a rest: it is the highest
pitch the divider gives, about 32 kHz.

| Index | Started | Factor | Channel 1 | Channel 2 | Frames |
|---|---|---|---|---|---|
| 0 | by the keypad handler `KeyboardImmediateHandler`, when a game starts | 5 | +$49: 26 notes of 14 or 28 frames and 2 rests of 28; six pitches, bytes $32-$55 (about 370 to 630 Hz) | +$0C: 28 notes of 14 frames and one of 28, then a rest of 28; eight pitches, bytes $72-$E6 (about 140 to 280 Hz) | 448 |
| 2 | by `func_A22D`, when the last try is lost | 2 | +$A4: 17 notes of 4 to 24 frames and 2 rests of 16; nine pitches, bytes $2D-$72 (about 280 to 690 Hz) | +$83: 15 notes of 16 frames, then a rest of 16; four pitches, bytes $99-$E6 (about 140 to 210 Hz) | 256 |
| 4 | by `VerticalBlankDeferredHandler`, when all five slots are filled | 4 | +$107: 23 notes of 12 or 24 frames, then a rest of 24; five pitches, bytes $39-$55 (about 370 to 550 Hz) | +$CC: 28 notes of 12 frames and one of 24; four pitches, bytes $72-$AD (about 180 to 280 Hz) | 384 |

At about 60 frames a second the three last about 7.5, 4.3 and 6.4 seconds. In each, channel 1 carries the higher line and
channel 2 a lower one in which every second note repeats one pitch for long stretches. Channel 1's volume falls by
one a frame near a note's end (from 5 to 1 on a note of six frames or more) and channel 2's frequency is zeroed for a
note's last three frames, so the notes are separated. Four entries of tune 2's channel 1 have the length's top bit
set, which keeps the note at full volume: two of the four four-frame notes in its middle and the 16-frame note on
each side of them. Tune 4's channel 2 list ends 24 frames before channel 1's,
during channel 1's closing rest. While tune 4 plays no move is read, and at its end `DisplayListInterruptHandler13` resets the move input
(`func_B6DC`) and draws the five slots empty (`func_B61A`).

## The six effects on channel 4

Channel 4 is the per-frame handler's own. Each effect starts when `VerticalBlankDeferredHandler` finds its flag set, and the handler
clears the flag. The frames count from the frame that finds the flag to the write that silences the channel.

| Flag | Set when | Sound | Course | Frames |
|---|---|---|---|---|
| `D_06F0` | a hop starts ($AE44) | pure tone, volume 4 ($A4) | the frequency byte falls by 3 a frame from 25 and steps back up by 5 twice, below the limits 15 and 10 that the copy table puts at `D_0BA2`: 25, 22, 19, 16, 18, 15, 12, 14, 11, 8, 5. The pitch rises from about 1.2 to 5.3 kHz | 11 |
| `D_06F1` | the try's clock `D_0691` reaches 20 ($B1CB) | pure tone, volume 8 ($A8) | three notes with the bytes 180, 200 and 220 (about 177, 159 and 145 Hz, falling), each sounded 4 frames and silent 2; the three are played 3 times | 54 |
| `D_06F2` | a slot is filled ($B075) | noise, volume 10 ($8A) | two bursts of one frame each, on frames 1 and 4, at the frequency byte 15; the pattern is the bits of $15 shifted out | 7 |
| `D_06F3` | the row-3 shape is taken ($AF9B) | pure tone, volume 9 ($A9) | 13 notes, each sounded 4 frames and silent 1. The byte falls by 15 from each of the starts 131, 111, 91 and 71 (`D_B6ED`+$3ED) while it stays at or above that start's limit (+$3F2), three notes each, and the last note is 29. The pitch rises in four overlapping runs from about 240 to 760 Hz, then to about 1,070 Hz | 65 |
| `D_06F4` | `func_A22D` begins a lost try with `D_068A` set (the gap in rows 0 to 4, the diving shape) | noise ($81-$8D) | the volume rises 1, 5, 9, 13 in two-frame steps at the frequency byte 8, then falls from 11 to 1 in three-frame steps, the frequency byte equal to the volume from 10 down | 40 |
| `D_06F5` | `func_A22D` begins a lost try with `D_068A` clear (every other cause) | tone gated by the 5-bit counter ($21-$2D) | the volume rises 1, 5, 9, 13 in one-frame steps at the frequency byte 70, then falls from 11 to 1 in three-frame steps while the byte rises from 17 to 35 by 2, a falling pitch | 35 |

The effects share the one channel. The start of any other effect ends the hop's, and the hop's does not start while
`D_06F1`'s or `D_06F3`'s runs. `D_06F1`'s and `D_06F3`'s end each other, and the two lost-try effects end both.

## Not known

- Which melodies the three tunes are. Nothing in the cartridge names them, and this page does not identify them by
  ear or from memory of the game; it gives their length, their note counts and their range.
- How the tunes and effects sound. The pitches and the kinds of sound are computed from the register values.
- What each effect is meant to be. The table gives when it starts and its course; that `D_06F4`'s swelling and
  fading noise is a splash and `D_06F5`'s falling buzz a collision is a judgment from when they start.

## Evidence

- The label: `func_A3CF` stores to POKEY's AUDC1 at $A3F0 (`docs/functions.tsv`).
- The registers, callers and the lists' reader: `func_A3CF` and `DisplayListInterruptHandler13` in `src/code_A0A6.s` (the `(gPointer_E0),y` and
  `(gPointer_E2),y` loads); the three callers load X with 0, 2 and 4 before the `jsr`.
- The tunes: the pointers at `D_B6ED`+$00 to +$0B and the lists they point at, from +$0C to the last $FF at +$137;
  the counts and frame totals are those lists stepped by `DisplayListInterruptHandler13`'s rules with `func_AB8E`'s scaling.
- Channel 4: the six blocks of `VerticalBlankDeferredHandler` from $B2BE to $B51B, each opening with a load of its flag and ending in
  stores to AUDF4 and AUDC4; the courses are those blocks stepped frame by frame from the start values in the code,
  the two tables at `D_B6ED`+$3ED and +$3F2 (five bytes each) and the four bytes the copy table puts at `D_0BA0`
  ($FF, $00, $0F, $0A, from `D_B6ED`+$8EC).
