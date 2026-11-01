# Code map

The cartridge image, $A000-$BFFF, in address order: each code unit's functions and each data block.
A function starts at the start vector, a JSR target, an interrupt vector the code sets, an added entry or another
function's branch target; a data block is bytes no path of the trace reached.

| Address | Name | Kind | Size (bytes) | File |
|---|---|---|---|---|
| $A000 | func_A000 | function | 102 | src/code_A000.s |
| $A066 | D_A066 | data (bytes) | 64 | — |
| $A0A6 | func_A0A6 | function | 202 | src/code_A0A6.s |
| $A170 | func_A170 | function | 189 | src/code_A0A6.s |
| $A22D | func_A22D | function | 324 | src/code_A0A6.s |
| $A371 | func_A371 | function | 84 | src/code_A0A6.s |
| $A3C5 | func_A3C5 | function | 10 | src/code_A0A6.s |
| $A3CF | func_A3CF | function | 75 | src/code_A0A6.s |
| $A41A | func_A41A | function | 451 | src/code_A0A6.s |
| $A5DD | func_A5DD | function | 77 | src/code_A0A6.s |
| $A62A | func_A62A | function | 3 | src/code_A0A6.s |
| $A62D | func_A62D | function | 19 | src/code_A0A6.s |
| $A640 | func_A640 | function | 157 | src/code_A0A6.s |
| $A6DD | func_A6DD | function | 48 | src/code_A0A6.s |
| $A70D | func_A70D | function | 47 | src/code_A0A6.s |
| $A73C | func_A73C | function | 64 | src/code_A0A6.s |
| $A77C | func_A77C | function | 5 | src/code_A0A6.s |
| $A781 | func_A781 | function | 36 | src/code_A0A6.s |
| $A7A5 | func_A7A5 | function | 43 | src/code_A0A6.s |
| $A7D0 | func_A7D0 | function | 2 | src/code_A0A6.s |
| $A7D2 | func_A7D2 | function | 66 | src/code_A0A6.s |
| $A814 | func_A814 | function | 477 | src/code_A0A6.s |
| $A9F1 | func_A9F1 | function | 36 | src/code_A0A6.s |
| $AA15 | func_AA15 | function | 34 | src/code_A0A6.s |
| $AA37 | func_AA37 | function | 5 | src/code_A0A6.s |
| $AA3C | func_AA3C | function | 36 | src/code_A0A6.s |
| $AA60 | func_AA60 | function | 36 | src/code_A0A6.s |
| $AA84 | func_AA84 | function | 25 | src/code_A0A6.s |
| $AA9D | func_AA9D | function | 241 | src/code_A0A6.s |
| $AB8E | func_AB8E | function | 19 | src/code_A0A6.s |
| $ABA1 | func_ABA1 | function | 2566 | src/code_A0A6.s |
| $B5A7 | func_B5A7 | function | 37 | src/code_A0A6.s |
| $B5CC | func_B5CC | function | 39 | src/code_A0A6.s |
| $B5F3 | func_B5F3 | function | 39 | src/code_A0A6.s |
| $B61A | func_B61A | function | 15 | src/code_A0A6.s |
| $B629 | func_B629 | function | 48 | src/code_A0A6.s |
| $B659 | func_B659 | function | 67 | src/code_A0A6.s |
| $B69C | func_B69C | function | 19 | src/code_A0A6.s |
| $B6AF | func_B6AF | function | 21 | src/code_A0A6.s |
| $B6C4 | D_B6C4 | data (bytes) | 24 | — |
| $B6DC | func_B6DC | function | 17 | src/code_B6DC.s |
| $B6ED | D_B6ED | data (bytes) | 2320 | — |
| $BFFD | D_BFFD | data (header) | 3 | — |
