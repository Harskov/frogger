# Platform boundary

What the game asks of the Atari 5200: the hardware registers and BIOS locations its code reads and
writes, the BIOS routines it calls or jumps to, and the interrupt vectors it points at its own code. A port or an
emulator provides these.

## Registers and BIOS locations

| Name | Address | Reads | Writes | Functions |
|---|---|---|---|---|
| HPOSP0 | $C000 | 0 | 2 | 2 |
| HPOSP1 | $C001 | 0 | 1 | 1 |
| PRIOR | $C01B | 0 | 1 | 1 |
| GRACTL | $C01D | 0 | 1 | 1 |
| DMACTL | $D400 | 0 | 1 | 1 |
| PMBASE | $D407 | 0 | 1 | 1 |
| NMIEN | $D40E | 0 | 1 | 1 |
| AUDF1 | $E800 | 0 | 2 | 2 |
| AUDC1 | $E801 | 0 | 1 | 1 |
| AUDF2 | $E802 | 0 | 1 | 1 |
| AUDC2 | $E803 | 0 | 1 | 1 |
| AUDF3 | $E804 | 0 | 1 | 1 |
| IRQEN | $E80E | 0 | 1 | 1 |
| SKCTL | $E80F | 0 | 1 | 1 |

## BIOS routines

| Address | Calls and jumps | Functions |
|---|---|---|

## Interrupt vectors the game sets

| Vector | Handler |
|---|---|
