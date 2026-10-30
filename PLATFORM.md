# Platform boundary

What the game asks of the Atari 5200: the hardware registers and BIOS locations its code reads and
writes, the BIOS routines it calls or jumps to, and the interrupt vectors it points at its own code. A port or an
emulator provides these.

## Registers and BIOS locations

| Name | Address | Reads | Writes | Functions |
|---|---|---|---|---|
| VDSLST | $0206 | 0 | 2 | 2 |
| HPOSP0 | $C000 | 0 | 5 | 3 |
| HPOSP1 | $C001 | 0 | 4 | 2 |
| HPOSP2 | $C002 | 0 | 1 | 1 |
| HPOSP3 | $C003 | 0 | 1 | 1 |
| P0PF | $C004 | 1 | 0 | 1 |
| P1PF | $C005 | 1 | 0 | 1 |
| TRIG0 | $C010 | 1 | 0 | 1 |
| COLPF0 | $C016 | 0 | 1 | 1 |
| COLPF1 | $C017 | 0 | 1 | 1 |
| COLPF2 | $C018 | 0 | 1 | 1 |
| PRIOR | $C01B | 0 | 1 | 1 |
| GRACTL | $C01D | 0 | 1 | 1 |
| HITCLR | $C01E | 0 | 1 | 1 |
| CONSOL | $C01F | 0 | 1 | 1 |
| DMACTL | $D400 | 0 | 1 | 1 |
| HSCROL | $D404 | 0 | 1 | 1 |
| PMBASE | $D407 | 0 | 1 | 1 |
| CHBASE | $D409 | 0 | 1 | 1 |
| WSYNC | $D40A | 0 | 1 | 1 |
| NMIEN | $D40E | 0 | 1 | 1 |
| AUDF1 | $E800 | 0 | 2 | 2 |
| AUDC1 | $E801 | 0 | 1 | 1 |
| AUDF2 | $E802 | 0 | 1 | 1 |
| AUDC2 | $E803 | 0 | 1 | 1 |
| AUDF3 | $E804 | 0 | 1 | 1 |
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
| VVBLKD | func_ABA1 |
| VDSLST | func_A6DD |
| VKYBDI | func_A640 |
