# Platform boundary

What the game asks of the Atari 5200: the hardware registers and BIOS locations its code reads and
writes, the BIOS routines it calls or jumps to, and the interrupt vectors it points at its own code. A port or an
emulator provides these.

## Registers and BIOS locations

| Name | Address | Reads | Writes | Functions |
|---|---|---|---|---|
| VDSLST | $0206 | 0 | 13 | 13 |
| HPOSP0 | $C000 | 0 | 5 | 3 |
| HPOSP1 | $C001 | 0 | 4 | 2 |
| HPOSP2 | $C002 | 0 | 4 | 4 |
| HPOSP3 | $C003 | 0 | 4 | 4 |
| P0PF | $C004 | 1 | 0 | 1 |
| P1PF | $C005 | 1 | 0 | 1 |
| TRIG0 | $C010 | 1 | 0 | 1 |
| COLPM2 | $C014 | 0 | 3 | 3 |
| COLPM3 | $C015 | 0 | 3 | 3 |
| COLPF0 | $C016 | 0 | 9 | 9 |
| COLPF1 | $C017 | 0 | 10 | 10 |
| COLPF2 | $C018 | 0 | 10 | 10 |
| COLPF3 | $C019 | 0 | 3 | 3 |
| COLBK | $C01A | 0 | 3 | 3 |
| PRIOR | $C01B | 0 | 1 | 1 |
| GRACTL | $C01D | 0 | 1 | 1 |
| HITCLR | $C01E | 0 | 1 | 1 |
| CONSOL | $C01F | 0 | 1 | 1 |
| DMACTL | $D400 | 0 | 2 | 2 |
| HSCROL | $D404 | 0 | 10 | 10 |
| PMBASE | $D407 | 0 | 1 | 1 |
| CHBASE | $D409 | 0 | 2 | 2 |
| WSYNC | $D40A | 0 | 13 | 13 |
| NMIEN | $D40E | 0 | 1 | 1 |
| AUDF1 | $E800 | 0 | 3 | 3 |
| AUDC1 | $E801 | 0 | 4 | 2 |
| AUDF2 | $E802 | 0 | 3 | 2 |
| AUDC2 | $E803 | 0 | 3 | 2 |
| AUDF3 | $E804 | 0 | 1 | 1 |
| AUDC3 | $E805 | 0 | 1 | 1 |
| AUDF4 | $E806 | 0 | 8 | 1 |
| AUDC4 | $E807 | 0 | 14 | 1 |
| KBCODE | $E809 | 1 | 0 | 1 |
| RANDOM | $E80A | 7 | 0 | 1 |
| IRQEN | $E80E | 0 | 1 | 1 |
| SKCTL | $E80F | 0 | 1 | 1 |

## BIOS routines

| Address | Calls and jumps | Functions |
|---|---|---|
| $FCB2 | 1 | 1 |

## Interrupt vectors the game sets

| Vector | Handler |
|---|---|
| VVBLKD | VerticalBlankDeferredHandler |
| VDSLST | DisplayListInterruptHandler1 |
| VDSLST | DisplayListInterruptHandler2 |
| VDSLST | DisplayListInterruptHandler3 |
| VDSLST | DisplayListInterruptHandler4 |
| VDSLST | DisplayListInterruptHandler5 |
| VDSLST | DisplayListInterruptHandler6 |
| VDSLST | DisplayListInterruptHandler7 |
| VDSLST | DisplayListInterruptHandler8 |
| VDSLST | DisplayListInterruptHandler9 |
| VDSLST | DisplayListInterruptHandler10 |
| VDSLST | DisplayListInterruptHandler11 |
| VDSLST | DisplayListInterruptHandler12 |
| VDSLST | DisplayListInterruptHandler13 |
| VKYBDI | KeyboardImmediateHandler |
