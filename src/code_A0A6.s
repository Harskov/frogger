; never returns (its caller is CartridgeStart): fills D_1028 and D_1438, builds the bit-reversal table at D_2980 and through it copies the bytes
; from D_B6ED+$138 to D_3020 mirrored, up to the first $FF; builds 32 decimal counts at D_3BD0, sets the display and
; interrupt state, calls func_A170, then loops on func_A22D, calling func_A41A whenever D_0693 differs from D_3299
func_A0A6:
        lda     #$66
        ldx     #$4F
@L_A0AA:
        sta     D_1028,x
        dex
        bpl     @L_A0AA
        jsr     func_B61A
        ldx     #$2F
@L_A0B5:
        lda     #$C4
        sta     D_1438,x
        dex
        bmi     @L_A0CA
        lda     #$C3
        sta     D_1438,x
        dex
        cpx     #$17
        bne     @L_A0B5
        dex
        bpl     @L_A0B5
@L_A0CA:
        ldx     #$00
@L_A0CC:
        ldy     #$07
        txa
@L_A0CF:
        lsr     a
        rol     D_2980,x
        dey
        bpl     @L_A0CF
        inx
        bne     @L_A0CC
        lda     #<(D_B6ED+$138)
        sta     gPointer_D0
        lda     #>(D_B6ED+$138)
        sta     gPointerHi_D1
        lda     #<D_3020
        sta     gPointer_D2
        lda     #>D_3020
        sta     gPointerHi_D3
        ldy     #$00
@L_A0EB:
        lda     (gPointer_D0),y
        tax
        lda     D_2980,x
        sta     (gPointer_D2),y
        cmp     #$FF
        beq     @L_A100
        iny
        bne     @L_A0EB
        inc     gPointerHi_D1
        inc     gPointerHi_D3
        bne     @L_A0EB
@L_A100:
        sed
        ldx     #$00
        txa
        clc
@L_A105:
        sta     D_3BD0,x
        adc     #$01
        inx
        cpx     #$20
        bne     @L_A105
        cld
        ldy     #$0A
        lda     #$02
@L_A114:
        sta     D_36F1,y
        sta     D_199D,y
        dey
        bpl     @L_A114
        sta     D_069A
        sta     D_2FD0
        lda     #$00
        sta     D_0005
        lda     #$07
        sta     D_0006
        lda     #$03
        sta     GRACTL
        lda     #$24
        sta     PMBASE
        lda     #$3E
        sta     D_0007
        lda     #$02
        sta     SKCTL
        jsr     func_A170
        lda     #$40
        sta     D_0000
        sta     IRQEN
        cli
@L_A149:
        jsr     func_A22D
        lda     D_0693
        cmp     D_3299
        beq     @L_A16D
        cmp     #$02
        bcc     @L_A15B
        sta     D_069E
@L_A15B:
        cmp     #$05
        bcc     @L_A164
        inc     D_069B
        lda     #$00
@L_A164:
        sta     D_3299
        sta     D_0693
        jsr     func_A41A
@L_A16D:
        jmp     @L_A149
; copies 18 bytes from the table at D_B6ED+$3F7 into D_0531 and D_0561, clears D_007F-D_0090 and D_0600/D_0620,
; calls func_A41A, func_A371 and func_B6AF, sets the shadow registers, PRIOR and a block of state bytes,
; then enables the display list and vertical blank interrupts and calls func_B6DC
func_A170:
        ldx     #$11
@L_A172:
        lda     D_B6ED+$3F7,x
        sta     D_0531,x
        sta     D_0561,x
        dex
        bpl     @L_A172
        lda     #$00
        ldx     #$11
@L_A182:
        sta     D_007F,x
        dex
        bpl     @L_A182
        sta     D_0693
        jsr     func_A41A
        jsr     func_A371
        jsr     func_B6AF
        lda     #$38
        sta     D_000D
        lda     #$D0
        sta     D_000E
        sta     D_0010
        lda     #$11
        sta     PRIOR
        lda     #$EF
        sta     D_000A
        sta     D_000B
        lda     #$9C
        sta     D_0523
        lda     #$D0
        ldx     D_0074
        beq     @L_A1B5
        lda     #$D4
@L_A1B5:
        sta     gPlayfield2Colour_0524
        lda     #$00
        ldy     #$0F
@L_A1BC:
        sta     D_0600,y
        sta     D_0620,y
        dey
        bpl     @L_A1BC
        sta     D_069E
        sta     gPlayer2HorizontalPosition_0682
        sta     D_0683
        sta     gPlayer2HorizontalPosition_0684
        sta     D_0695
        sta     gPlayer2HorizontalPosition_0696
        lda     #$00
        sta     gPointer_70
        lda     #$20
        sta     gPointer_72
        lda     #$06
        sta     gPointerHi_71
        sta     gPointerHi_73
        lda     #$64
        sta     D_0622
        sta     D_0694
        lda     D_069B
        sta     D_0620
        lda     #$01
        sta     D_062F
        sta     D_0626
        lda     #$61
        sta     D_0631
        lda     #$4B
        sta     D_0697
        sta     D_0624
        lda     #$37
        sta     D_0610
        sta     D_0630
        lda     #$31
        sta     gPointer_7A
        lda     #$05
        sta     gPointerHi_7B
        lda     D_0612
        sta     D_0699
        lda     D_0613
        sta     D_054E
        lda     #$C0                    ; NMIEN bits 7 and 6: display list and vertical blank interrupts
        sta     NMIEN
        jsr     func_B6DC
        rts
; the lost try, once the per-frame handler has set D_0689: five frames from D_B6ED+$261/$26B (the sequence D_068A
; picks) into players 0 and 1 with func_A3C5 pauses, then one of the tries D_069B taken; two players (D_0074) with tries
; left in the other block: the state blocks at gPointer_70/gPointer_72 are exchanged; else func_A371, or at none tune 2 and func_B69C
func_A22D:
        lda     D_0689
        bne     @L_A233
        rts
@L_A233:
        lda     #$00
        sta     D_2C93
        sta     D_0550
        sta     D_0551
        sta     D_0698
        ldx     #$01
        lda     D_068A
        beq     @L_A24D
        stx     D_06F4
        bne     @L_A250                 ; X is 1: always taken
@L_A24D:
        stx     D_06F5
@L_A250:
        lda     D_2C93
        tay
        asl     a
        ldx     D_068A
        bne     @L_A25D
        clc
        adc     #$14
@L_A25D:
        tax
        lda     D_B6ED+$261,x
        sta     gPointer_D8
        lda     D_B6ED+$262,x
        sta     gPointerHi_D9
        lda     D_B6ED+$26B,x
        sta     gPointer_DA
        lda     D_B6ED+$26C,x
        sta     gPointerHi_DB
        tya
        ldy     D_068A
        bne     @L_A27B
        clc
        adc     #$05
@L_A27B:
        tay
        lda     D_B6ED+$257,y
        sta     PCOLR0
        sta     PCOLR1
        ldx     D_0681
        ldy     #$00
@L_A288:
        lda     (gPointer_D8),y
        sta     D_2400,x
        lda     (gPointer_DA),y
        sta     D_2500,x
        inx
        iny
        cpy     #$15
        bcc     @L_A288
        ldx     D_2C93
        lda     D_B6ED+$252,x
        jsr     func_A3C5
        inc     D_2C93
        lda     D_2C93
        cmp     #$05
        bcc     @L_A250
        lda     #$90
        jsr     func_A3C5
        dec     D_069B
        lda     D_0074
        beq     @L_A2BD
        ldy     #$00
        lda     (gPointer_72),y
        bne     @L_A2CF
@L_A2BD:
        lda     D_069B
        beq     @L_A2C6
        jsr     func_A371
        rts
@L_A2C6:
        ldx     #$02
        jsr     func_A3CF
        jsr     func_B69C
        rts
@L_A2CF:
        lda     D_069B
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     D_069B
        ldx     #$00
        iny
@L_A2DC:
        lda     D_0693,x
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     D_0693,x
        inx
        iny
        cpy     #$04
        bne     @L_A2ED
        inx                             ; gPlayer2HorizontalPosition_0696 is not exchanged
@L_A2ED:
        cpy     #$05
        bne     @L_A2DC
        lda     D_069E
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     D_069E
        iny
        lda     D_0540
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     D_0540
        lda     #>D_102A
        sta     gPointerHi_D5
        lda     #<D_102A
        sta     gPointer_D4
        ldx     #$00
        stx     D_007E
@L_A312:
        iny
        ldx     D_007E
        lda     D_102A,x
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        cmp     #$67
        bne     @L_A32B
        sty     D_007D
        ldy     D_007E
        jsr     func_B5CC
        ldy     D_007D
        bne     @L_A32E
@L_A32B:
        jsr     func_B5F3
@L_A32E:
        lda     D_007E
        clc
        adc     #$08
        sta     D_007E
        cmp     #$21
        bcc     @L_A312
        ldy     #$11
        lda     gPointer_7A
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     gPointer_7A
        iny
        lda     D_0699
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     D_0699
        iny
        lda     D_054E
        sta     (gPointer_70),y
        lda     (gPointer_72),y
        sta     D_054E
        ldx     D_0523
        ldy     gPlayfield2Colour_0524
        stx     gPlayfield2Colour_0524
        sty     D_0523
        ldx     gPointer_70
        ldy     gPointer_72
        stx     gPointer_72
        sty     gPointer_70
        jsr     func_A371
        rts
; clears the pages at D_2400 and D_2500, sets players 0 and 1 to horizontal positions $78 and $80 and D_0681 to $CD,
; and, when D_0078 is nonzero, copies the 22 bytes func_B6AF also copies into each page from offset $CD (A still holds
; it); then clears D_0688-D_068A, sets D_0008 and D_0009 to $D8 and calls func_B6DC
func_A371:
        ldy     #$00
        tya
@L_A374:
        sta     D_2400,y
        sta     D_2500,y
        dey
        bne     @L_A374
        sta     D_0550
        sta     D_0551
        lda     #$78
        sta     D_0691
        sta     D_0680
        sta     HPOSP0
        clc
        adc     #$08
        sta     HPOSP1
        lda     #$CD
        sta     D_0681
        ldx     D_0078
        beq     @L_A3B0
        tay
        ldx     #$15
@L_A3A0:
        lda     D_B6ED+$18A,x
        sta     D_2400,y
        lda     D_3072,x
        sta     D_2500,y
        iny
        dex
        bpl     @L_A3A0
@L_A3B0:
        lda     #$00
        sta     D_0689
        sta     D_0688
        sta     D_068A
        lda     #$D8
        sta     D_0008
        sta     D_0009
        jsr     func_B6DC
        rts
; delay loop: A holds the number of 256-iteration passes to wait
func_A3C5:
        tay
        ldx     #$00
@L_A3C8:
        dex
        bne     @L_A3C8
        dey
        bne     @L_A3C8
        rts
; takes two pointers from the table at D_B6ED by the index in X into gPointer_E0 and gPointer_E2 and keeps the index in D_2974;
; sets sound channels 1 and 2 to pure tone at volumes 5 and 3 ($A5, $A3) and zeroes the frequencies of channels 1-3;
; D_2873 gets 5 for index 0, 2 for index 2, else 4
func_A3CF:
        lda     D_B6ED,x
        sta     gPointer_E0
        lda     D_B6ED+1,x
        sta     gPointerHi_E1
        lda     D_B6ED+6,x
        sta     gPointer_E2
        lda     D_B6ED+7,x
        sta     gPointerHi_E3
        stx     D_2974
        lda     #$01
        sta     D_296D
        sta     D_296E
        lda     #$A5
        sta     AUDC1
        lda     #$A3
        sta     AUDC2
        lda     #$00
        sta     AUDF1
        sta     AUDF2
        sta     AUDF3
        sta     D_069C
        sta     D_069A
        ldy     #$04
        cpx     #$00
        bne     @L_A410
        iny
@L_A410:
        cpx     #$02
        bne     @L_A416
        dey
        dey
@L_A416:
        sty     D_2873
        rts
; fills nine rows, two lines $60 apart from the addresses in the table at D_B6ED+$424: for D_0693, the tables at D_333B,
; D_3327, D_3313, D_331D and D_3331 give each row's gap, run count and run length, copied from the D_33E5/D_33F7 pointers
; with func_A5DD between runs; every line's first 48 bytes are repeated after it, as the scroll wraps over 48 characters
func_A41A:
        lda     #$08
        sta     D_0FF7
@L_A41F:
        lda     D_0FF7
        asl     a
        tax
        lda     D_B6ED+$424,x
        sta     gPointer_B8
        clc
        adc     #$60
        sta     gPointer_BA
        lda     D_B6ED+$425,x
        sta     gPointerHi_B9
        adc     #$00
        sta     gPointerHi_BB
        lda     D_33E5,x
        sta     gPointer_BC
        lda     D_33E6,x
        sta     gPointerHi_BD
        lda     D_33F7,x
        sta     gPointer_BE
        lda     D_33F8,x
        sta     gPointerHi_BF
        lda     #$00
        sta     D_0FFA
        sta     D_0FFB
        ldx     D_0FF7
        lda     D_0693
        asl     a
        tay
        lda     D_333B,y
        sta     gPointer_9E
        lda     D_333C,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        jsr     func_A62A
        lda     D_0693
        asl     a
        tay
        lda     D_3327,y
        sta     gPointer_9E
        lda     D_3328,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        bne     @L_A484
        jmp     @L_A50B
@L_A484:
        sta     D_0FF8
        cmp     #$01
        bne     @L_A4B6
        lda     D_0693
        asl     a
        tay
        lda     D_331D,y
        sta     gPointer_9E
        lda     D_331E,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        bne     @L_A4B6
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     gPointer_9E
        lda     D_3332,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        jsr     func_A5DD
@L_A4B6:
        ldy     D_0FFB
        lda     (gPointer_BC),y
        ldy     D_0FFA
        sta     (gPointer_B8),y
        ldy     D_0FFB
        lda     (gPointer_BE),y
        ldy     D_0FFA
        sta     (gPointer_BA),y
        inc     D_0FFA
        inc     D_0FFB
        lda     D_0693
        asl     a
        tay
        lda     D_3313,y
        sta     gPointer_9E
        lda     D_3314,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        cmp     D_0FFB
        bne     @L_A4B6
        lda     #$00
        sta     D_0FFB
        dec     D_0FF8
        beq     @L_A50B
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     gPointer_9E
        lda     D_3332,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        jsr     func_A5DD
        jmp     @L_A4B6
@L_A50B:
        lda     D_0693
        asl     a
        tay
        lda     D_331D,y
        sta     gPointer_9E
        lda     D_331E,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        beq     @L_A584
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     gPointer_9E
        lda     D_3332,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        jsr     func_A5DD
        txa
        asl     a
        tay
        lda     D_340A,y
        sta     gPointerHi_BD
        lda     D_3409,y
        sta     gPointer_BC
        lda     D_341C,y
        sta     gPointerHi_BF
        lda     D_341B,y
        sta     gPointer_BE
        lda     #$00
        sta     D_0FFB
@L_A552:
        ldy     D_0FFB
        lda     (gPointer_BC),y
        ldy     D_0FFA
        sta     (gPointer_B8),y
        ldy     D_0FFB
        lda     (gPointer_BE),y
        ldy     D_0FFA
        sta     (gPointer_BA),y
        inc     D_0FFA
        inc     D_0FFB
        lda     D_0693
        asl     a
        tay
        lda     D_331D,y
        sta     gPointer_9E
        lda     D_331E,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        cmp     D_0FFB
        bne     @L_A552
@L_A584:
        dec     D_0FF7
        bmi     @L_A58C
        jmp     @L_A41F
@L_A58C:
        ldx     #$10
@L_A58E:
        lda     D_B6ED+$424,x
        sta     gPointer_B8
        clc
        adc     #$30
        sta     gPointer_BC
        lda     D_B6ED+$425,x
        sta     gPointerHi_B9
        adc     #$00
        sta     gPointerHi_BD
        ldy     #$2F
@L_A5A3:
        lda     (gPointer_B8),y
        sta     (gPointer_BC),y
        dey
        bpl     @L_A5A3
        lda     gPointer_B8
        clc
        adc     #$60
        sta     gPointer_B8
        lda     gPointerHi_B9
        adc     #$00
        sta     gPointerHi_B9
        lda     gPointer_BC
        clc
        adc     #$60
        sta     gPointer_BC
        lda     gPointerHi_BD
        adc     #$00
        sta     gPointerHi_BD
        ldy     #$2F
@L_A5C6:
        lda     (gPointer_B8),y
        sta     (gPointer_BC),y
        dey
        bpl     @L_A5C6
        dex
        dex
        bpl     @L_A58E
        lda     #$00
        sta     gPlayer2HorizontalPosition_0682
        sta     D_0683
        sta     gPlayer2HorizontalPosition_0696
        rts
; stores A in D_0FF9 as the clear count; X below 4 clears that many bytes through func_A62D;
; X of 4 or 7 clears, then puts $0D at the last cleared index; any other X puts $0D at D_0FFA, steps past it,
; and falls through into func_A62A with the X'th byte of the D_3331 table entry for D_0693, less one, as the count
func_A5DD:
        sta     D_0FF9
        cpx     #$04
        bcc     func_A62D
        beq     @L_A5EA
        cpx     #$07
        bne     @L_A608
@L_A5EA:
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     gPointer_9E
        lda     D_3332,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        jsr     func_A62D
        dey
        lda     #$0D
        sta     (gPointer_B8),y
        sta     (gPointer_BA),y
        rts
@L_A608:
        ldy     D_0FFA
        lda     #$0D
        sta     (gPointer_B8),y
        sta     (gPointer_BA),y
        inc     D_0FFA
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     gPointer_9E
        lda     D_3332,y
        sta     gPointerHi_9F
        txa
        tay
        lda     (gPointer_9E),y
        sec
        sbc     #$01
        ; no rts: the count in A falls through into func_A62A
; stores the accumulator in D_0FF9 and falls through into func_A62D
func_A62A:
        sta     D_0FF9
; clears a run of bytes through both pointers at gPointer_B8 and gPointer_BA, starting at the index in D_0FFA, for D_0FF9 bytes
func_A62D:
        ldy     D_0FFA
@L_A630:
        lda     #$00
        sta     (gPointer_B8),y
        sta     (gPointer_BA),y
        iny
        dec     D_0FF9
        bne     @L_A630
        sty     D_0FFA
        rts
; the keypad interrupt (CartridgeStart copies its address into VKYBDI from D_A066); X and Y are pushed after the BIOS's A.
; With D_052F at 2 or more, a code whose low four bits are 9 calls func_A3CF, func_A170 and func_B61A; the five-bit codes
; 3, 7 and 5 toggle D_0074, D_0699 and D_054E, and $1D, $0D, $17, $13 set D_054F to -4, 4, -3, 3
KeyboardImmediateHandler:
        txa
        pha
        tya
        pha
        lda     D_052F
        cmp     #$02
        bcc     @L_A66D
        lda     KBCODE
        and     #$1F
        tax
        and     #$0F
        cmp     #$09
        bne     @L_A670
        sta     D_0004
        lda     #$05
        sta     D_069B
        ldx     #$00
        jsr     func_A3CF
        lda     #$01
        sta     D_0078
        jsr     func_A170
        jsr     func_B61A
@L_A66D:
        jmp     @L_A6D2
@L_A670:
        txa
        cmp     #$03
        bne     @L_A68E
        ldy     #$00
        ldx     D_0074
        bne     @L_A681
        ldx     #$D4
        ldy     #$01
        bne     @L_A683                 ; always taken: Y is 1
@L_A681:
        ldx     #$D0
@L_A683:
        sty     D_0074
        stx     gPlayfield2Colour_0524
        jsr     func_B69C
        jmp     @L_A6D2
@L_A68E:
        cmp     #$07
        bne     @L_A6A4
        lda     #$02
        ldx     D_0699
        beq     @L_A69B
        lda     #$00
@L_A69B:
        sta     D_0699
        ldy     #$12
        sta     (gPointer_70),y
        bpl     @L_A6D2                 ; always taken: A is 0 or 2
@L_A6A4:
        cmp     #$05
        bne     @L_A6B7
        lda     D_054E
        eor     #$FF
        sta     D_054E
        ldy     #$13
        sta     (gPointer_70),y
        jmp     @L_A6D2
@L_A6B7:
        ldx     #$FC
        cmp     #$1D
        beq     @L_A6CF
        ldx     #$04
        cmp     #$0D
        beq     @L_A6CF
        ldx     #$FD
        cmp     #$17
        beq     @L_A6CF
        ldx     #$03
        cmp     #$13
        bne     @L_A6D2
@L_A6CF:
        stx     D_054F
@L_A6D2:
        lda     #$00
        sta     D_052F
        pla
        tay
        pla
        tax
        pla
        rti
; display list interrupt: sets playfield colours 0-2 from D_0501-gPlayfield2Colour_0503 after WSYNC, the character base to $2000 and
; players 2 and 3 from gPlayer2HorizontalPosition_0692 and 8 to its right; the next handler is $A70D, its low byte stored here and its high
; byte ($A7, in A) by func_A77C, which also returns from the interrupt
DisplayListInterruptHandler1:
        pha
        lda     #$0D
        sta     VDSLST
        lda     D_0501
        sta     WSYNC
        sta     COLPF1
        lda     #$20
        sta     CHBASE
        lda     gPlayfield0Colour_0502
        sta     COLPF0
        lda     gPlayfield2Colour_0503
        sta     COLPF2
        lda     gPlayer2HorizontalPosition_0692
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     #$A7
        bne     func_A77C
; second handler of the display list interrupt chain: from its line the playfield is wide ($3F into DMACTL),
; scrolled by D_0080, the background from gBackgroundColour and playfield colours 0-2 from gPlayfield0Colour_0508, gPlayfield1Colour_0506 and gPlayfield2Colour_0507; the next
; handler is DisplayListInterruptHandler3
DisplayListInterruptHandler2:
        pha
        lda     #<DisplayListInterruptHandler3
        sta     VDSLST
        lda     D_0080
        sta     WSYNC
        sta     HSCROL
        lda     gBackgroundColour
        sta     COLBK
        lda     #$3F
        sta     DMACTL
        lda     gPlayfield1Colour_0506
        sta     COLPF1
        lda     gPlayfield2Colour_0507
        sta     COLPF2
        lda     gPlayfield0Colour_0508
        sta     COLPF0
        lda     #>DisplayListInterruptHandler3
        bne     func_A77C
; third handler: its band is scrolled by D_0081 and takes playfield colours 0 and 2 from tables indexed by D_0693;
; players 2 and 3 move to gPlayer2HorizontalPosition_0682. X is kept in D_199B because the interrupt saved only A. Falls through into func_A77C
DisplayListInterruptHandler3:
        pha
        lda     #<DisplayListInterruptHandler4
        sta     VDSLST
        lda     D_0081
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield1Colour_0509
        sta     COLPF1
        stx     D_199B
        ldx     D_0693
        lda     D_04F1,x
        sta     COLPF0
        lda     D_04F6,x
        sta     COLPF2
        ldx     D_199B
        lda     gPlayer2HorizontalPosition_0682
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     gPlayerMissile2Colour_0520
        sta     COLPM2
        sta     COLPM3
        lda     #>DisplayListInterruptHandler4
; last step of a display list interrupt handler: A becomes the high byte of the next vector, then the saved A is restored
func_A77C:
        sta     VDSLST+1
        pla
        rti
; fourth handler: its band is scrolled by D_0082 and coloured from gPlayfield0Colour_050A-gPlayfield1Colour_050C; the next handler is DisplayListInterruptHandler5
DisplayListInterruptHandler4:
        pha
        lda     #<DisplayListInterruptHandler5
        sta     VDSLST
        lda     D_0082
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield2Colour_050B
        sta     COLPF2
        lda     gPlayfield0Colour_050A
        sta     COLPF0
        lda     gPlayfield1Colour_050C
        sta     COLPF1
        lda     #>DisplayListInterruptHandler5
        bne     func_A77C
; fifth handler: its band is scrolled by D_0083; players 2 and 3 move to gPlayer2HorizontalPosition_0696 in colour gPlayerMissile2Colour_0522;
; falls through into func_A7D0, whose branch reaches the shared tail
DisplayListInterruptHandler5:
        pha
        lda     #<DisplayListInterruptHandler6
        sta     VDSLST
        lda     D_0083
        sta     WSYNC
        sta     HSCROL
        lda     gPlayer2HorizontalPosition_0696
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     gPlayerMissile2Colour_0522
        sta     COLPM2
        sta     COLPM3
        lda     gPlayfield1Colour_050D
        sta     COLPF1
        lda     #>DisplayListInterruptHandler6
; a relay to the shared tail func_A77C: DisplayListInterruptHandler5 falls through into it, and DisplayListInterruptHandler6's own branch would land 152 bytes
; back, past a branch's reach
func_A7D0:
        bne     func_A77C
; sixth handler: its band is scrolled by D_0084 and takes playfield colours 0 and 2 from tables indexed by D_0693;
; players 2 and 3 move to gPlayer2HorizontalPosition_0684 in colour gPlayerMissile2Colour_0521. X is kept in D_199B; the next handler is DisplayListInterruptHandler7, its high byte
; passed through func_A7D0 to the shared tail
DisplayListInterruptHandler6:
        pha
        lda     #<DisplayListInterruptHandler7
        sta     VDSLST
        lda     D_0084
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield1Colour_050E
        sta     COLPF1
        stx     D_199B
        ldx     D_0693
        lda     D_04F6,x
        sta     COLPF0
        lda     D_04F1,x
        sta     COLPF2
        ldx     D_199B
        lda     gPlayer2HorizontalPosition_0684
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     gPlayerMissile2Colour_0521
        sta     COLPM2
        sta     COLPM3
        lda     #>DisplayListInterruptHandler7
        bne     func_A7D0
; seventh handler: the character set at $1C00 from its line, one mark per try after the first (D_069B) at D_101D, and six
; countdowns: D_068C steps once every 240 calls, the others cycle animation frames into glyphs of both character sets and
; into players 2 and 3. Keeps X and Y itself, since the interrupt saved only A
DisplayListInterruptHandler7:
        pha
        lda     D_0510
        sta     WSYNC
        sta     COLBK
        lda     #$1C
        sta     CHBASE
        stx     D_199B
        ldx     D_0693
        lda     gPlayfield3Colour_04FB,x
        sta     COLPF3
        lda     #<DisplayListInterruptHandler8
        sta     VDSLST
        lda     #>DisplayListInterruptHandler8
        sta     VDSLST+1
        sty     D_199C
        ldx     D_069B
        ldy     #$00
@L_A841:
        lda     #$00
        cpx     #$02
        bcc     @L_A84A
        dex
        lda     #$0B
@L_A84A:
        sta     D_101D,y
        lda     #$00
        sta     D_101E,y
        iny
        iny
        cpy     #$0A
        bcc     @L_A841
        dec     D_199D
        bne     @L_A865
        lda     #$F0
        sta     D_199D
        dec     D_068C
@L_A865:
        dec     D_199E
        bne     @L_A8B6
        ldx     D_19B1
        lda     D_B6ED+$446,x
        sta     D_199E
        inc     D_19B1
        lda     D_19B1
        cmp     #$03
        bcc     @L_A882
        lda     #$00
        sta     D_19B1
@L_A882:
        tay
        ldx     D_B6ED+$30D,y
        ldy     #$05
@L_A888:
        lda     D_B6ED+$2B3,x
        sta     D_2288,y
        lda     D_B6ED+$2D7,x
        sta     D_2290,y
        lda     D_B6ED+$2FB,x
        sta     D_2298,y
        inx
        dey
        bpl     @L_A888
        ldy     #$05
@L_A8A0:
        dex
        lda     D_B6ED+$2B3,x
        sta     D_2272,y
        lda     D_B6ED+$2D7,x
        sta     D_227A,y
        lda     D_B6ED+$2FB,x
        sta     D_2282,y
        dey
        bpl     @L_A8A0
@L_A8B6:
        dec     D_199F
        bne     @L_A8E7
        lda     #$06
        sta     D_199F
        inc     D_19B2
        lda     D_19B2
        cmp     #$03
        bcc     @L_A8CF
        lda     #$00
        sta     D_19B2
@L_A8CF:
        tax
        ldy     #$02
@L_A8D2:
        lda     D_B6ED+$315,x
        sta     D_1EA2,y
        sta     D_1EBB,y
        lda     D_B6ED+$318,x
        sta     D_1EAA,y
        sta     D_1EC3,y
        dey
        bpl     @L_A8D2
@L_A8E7:
        dec     D_19A0
        bne     @L_A938
        ldx     D_19B3
        lda     D_B6ED+$443,x
        sta     D_19A0
        inc     D_19B3
        lda     D_19B3
        cmp     #$08
        bcc     @L_A904
        lda     #$00
        sta     D_19B3
@L_A904:
        tay
        ldx     D_B6ED+$30D,y
        ldy     #$05
@L_A90A:
        lda     D_B6ED+$2A1,x
        sta     D_22B8,y
        lda     D_B6ED+$2C5,x
        sta     D_22C0,y
        lda     D_B6ED+$2E9,x
        sta     D_22C8,y
        inx
        dey
        bpl     @L_A90A
        ldy     #$05
@L_A922:
        dex
        lda     D_B6ED+$2A1,x
        sta     D_22A2,y
        lda     D_B6ED+$2C5,x
        sta     D_22AA,y
        lda     D_B6ED+$2E9,x
        sta     D_22B2,y
        dey
        bpl     @L_A922
@L_A938:
        dec     D_19A1
        bne     @L_A974
        lda     #$50
        sta     D_19A1
        inc     D_19B4
        lda     D_19B4
        ldx     #$05
        cmp     #$02
        bcc     @L_A954
        lda     #$00
        sta     D_19B4
        tax
@L_A954:
        ldy     #$00
@L_A956:
        lda     D_B6ED+$31B,x
        sta     D_200B,y
        lda     D_B6ED+$325,x
        sta     D_2012,y
        lda     D_B6ED+$32F,x
        sta     D_2048,y
        lda     D_B6ED+$339,x
        sta     D_2050,y
        inx
        iny
        cpy     #$05
        bcc     @L_A956
@L_A974:
        dec     D_19A2
        bne     @L_A9E9
        lda     #$07
        sta     D_19A2
        inc     D_19B5
        lda     D_19B5
        cmp     #$04
        bcc     @L_A98D
        lda     #$00
        sta     D_19B5
@L_A98D:
        asl     a
        asl     a
        asl     a
        sta     D_199A
        lda     D_0683
        bmi     @L_A9A3
        lda     #<(D_B6ED+$343)
        sta     gPointer_E6
        lda     #>(D_B6ED+$343)
        sta     gPointerHi_E7
        jmp     @L_A9AB
@L_A9A3:
        lda     #<(D_B6ED+$383)
        sta     gPointer_E6
        lda     #>(D_B6ED+$383)
        sta     gPointerHi_E7
@L_A9AB:
        lda     gRandomNumber
        bmi     @L_A9BB
        lda     #<(D_B6ED+$343)
        sta     gPointer_E8
        lda     #>(D_B6ED+$343)
        sta     gPointerHi_E9
        jmp     @L_A9C3
@L_A9BB:
        lda     #<(D_B6ED+$383)
        sta     gPointer_E8
        lda     #>(D_B6ED+$383)
        sta     gPointerHi_E9
@L_A9C3:
        ldx     #$00
@L_A9C5:
        ldy     D_199A
        lda     (gPointer_E6),y
        sta     D_2653,x
        lda     (gPointer_E8),y
        sta     D_2684,x
        tya
        clc
        adc     #$20
        tay
        lda     (gPointer_E6),y
        sta     D_2753,x
        lda     (gPointer_E8),y
        sta     D_2784,x
        inc     D_199A
        inx
        cpx     #$08
        bcc     @L_A9C5
@L_A9E9:
        ldy     D_199C
        ldx     D_199B
        pla
        rti
; eighth handler: its band is scrolled by D_0085 and coloured from gPlayfield0Colour_0512-gPlayfield2Colour_0514; the next handler is DisplayListInterruptHandler9
DisplayListInterruptHandler8:
        pha
        lda     #<DisplayListInterruptHandler9
        sta     VDSLST
        lda     D_0085
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield0Colour_0512
        sta     COLPF0
        lda     gPlayfield1Colour_0513
        sta     COLPF1
        lda     gPlayfield2Colour_0514
        sta     COLPF2
        lda     #>DisplayListInterruptHandler9
        bne     func_AA37
; ninth handler: its band is scrolled by D_0086 and coloured from gPlayfield0Colour_0515-gPlayfield2Colour_0517; falls through into func_AA37
DisplayListInterruptHandler9:
        pha
        lda     #<DisplayListInterruptHandler10
        sta     VDSLST
        lda     D_0086
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield0Colour_0515
        sta     COLPF0
        lda     gPlayfield1Colour_0516
        sta     COLPF1
        lda     gPlayfield2Colour_0517
        sta     COLPF2
        lda     #>DisplayListInterruptHandler10
; last step of a display list interrupt handler in the lower half: a copy of func_A77C's, which is out of branch range
; there; A becomes the high byte of the next vector, then the saved A is restored
func_AA37:
        sta     VDSLST+1
        pla
        rti
; tenth handler: its band is scrolled by D_0087 and coloured from gPlayfield0Colour_0518-gPlayfield2Colour_051A; the next handler is DisplayListInterruptHandler11
DisplayListInterruptHandler10:
        pha
        lda     #<DisplayListInterruptHandler11
        sta     VDSLST
        lda     D_0087
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield2Colour_051A
        sta     COLPF2
        lda     gPlayfield0Colour_0518
        sta     COLPF0
        lda     gPlayfield1Colour_0519
        sta     COLPF1
        lda     #>DisplayListInterruptHandler11
        bne     func_AA37
; eleventh handler: its band is scrolled by D_0088 and coloured from gPlayfield0Colour_051B-gPlayfield2Colour_051D; the next handler is DisplayListInterruptHandler12
DisplayListInterruptHandler11:
        pha
        lda     #<DisplayListInterruptHandler12
        sta     VDSLST
        lda     D_0088
        sta     WSYNC
        sta     HSCROL
        lda     gPlayfield0Colour_051B
        sta     COLPF0
        lda     gPlayfield1Colour_051C
        sta     COLPF1
        lda     gPlayfield2Colour_051D
        sta     COLPF2
        lda     #>DisplayListInterruptHandler12
        bne     func_AA37
; twelfth handler: the background colour D_051E and playfield colour 3 from gPlayfield3Colour_0525 from its line, with no scroll;
; the next handler is DisplayListInterruptHandler13
DisplayListInterruptHandler12:
        pha
        lda     D_051E
        sta     WSYNC
        sta     COLBK
        lda     gPlayfield3Colour_0525
        sta     COLPF3
        lda     #<DisplayListInterruptHandler13
        sta     VDSLST
        lda     #>DisplayListInterruptHandler13
        bne     func_AA37
; last handler (no next vector): playfield colours 3 and 2, then channels 1 and 2 step through the frequency and length
; pairs at gPointer_E0 and gPointer_E2 (func_A3CF); unless a length had its top bit set, channel 1 fades while its count runs 5 to 2
; and channel 2 goes quiet below 4. $FF on channel 1 sets D_069C and D_069A (silence), at index 4 calling func_B6DC, func_B61A
DisplayListInterruptHandler13:
        pha
        lda     D_0523
        sta     WSYNC
        sta     COLPF3
        lda     gPlayfield2Colour_0524
        sta     COLPF2
        sty     D_296B
        stx     D_296C
        lda     D_069A
        beq     @L_AAC6
        lda     #$00
        sta     AUDC1
        sta     AUDC2
        sta     AUDC3
        jmp     @L_AB86
@L_AAC6:
        lda     #$A3
        sta     AUDC2
        dec     D_296D
        lda     D_296D
        bne     @L_AB10
        ldy     #$00
        sty     D_2971
        lda     (gPointer_E0),y
        cmp     #$FF
        bne     @L_AAE1
        jmp     @L_AB71
@L_AAE1:
        sta     AUDF1
        iny
        lda     (gPointer_E0),y
        bpl     @L_AAF2
        and     #$7F
        pha
        lda     #$01
        sta     D_2971
        pla
@L_AAF2:
        jsr     func_AB8E
        sta     D_296D
        lda     #$A5
        sta     gChannel1AudioControl
        sta     AUDC1
        lda     gPointer_E0
        clc
        adc     #$02
        sta     gPointer_E0
        lda     gPointerHi_E1
        adc     #$00
        sta     gPointerHi_E1
        jmp     @L_AB26
@L_AB10:
        cmp     #$06
        bcs     @L_AB26
        cmp     #$02
        bcc     @L_AB26
        lda     D_2971
        bne     @L_AB26
        dec     gChannel1AudioControl
        lda     gChannel1AudioControl
        sta     AUDC1
@L_AB26:
        dec     D_296E
        lda     D_296E
        bne     @L_AB60
        ldy     #$00
        sty     D_2972
        lda     (gPointer_E2),y
        cmp     #$FF
        beq     @L_AB86
        sta     AUDF2
        iny
        lda     (gPointer_E2),y
        bpl     @L_AB4A
        and     #$7F
        pha
        lda     #$01
        sta     D_2972
        pla
@L_AB4A:
        jsr     func_AB8E
        sta     D_296E
        lda     gPointer_E2
        clc
        adc     #$02
        sta     gPointer_E2
        lda     gPointerHi_E3
        adc     #$00
        sta     gPointerHi_E3
        jmp     @L_AB86
@L_AB60:
        cmp     #$04
        bcs     @L_AB86
        lda     D_2972
        bne     @L_AB86
        lda     #$00
        sta     AUDF2
        jmp     @L_AB86
@L_AB71:
        lda     #$01
        sta     D_069C
        sta     D_069A
        ldy     D_2974
        cpy     #$04
        bne     @L_AB86
        jsr     func_B6DC
        jsr     func_B61A
@L_AB86:
        ldy     D_296B
        ldx     D_296C
        pla
        rti
; returns A plus A/2 times D_2873: a note's length turned into frames by the factor func_A3CF sets for the tune
; (5, 2 or 4)
func_AB8E:
        tay
        lsr     a
        sta     D_296A
        tya
        ldy     D_2873
        beq     @L_ABA0
@L_AB99:
        clc
        adc     D_296A
        dey
        bne     @L_AB99
@L_ABA0:
        rts
; the deferred vertical blank (VVBLKD): each frame it points VDSLST back at DisplayListInterruptHandler1, steps the nine rows, reads the
; stick's or the keypad's move, runs the try's clock, the collision and slot tests, draws the two players' six-digit numbers
; and the options, and leaves through the BIOS at $FCB2
VerticalBlankDeferredHandler:
        lda     D_052F
        bmi     @L_ABA9
        inc     D_052F
@L_ABA9:
        ldy     #$0F
        lda     (gPointer_70),y
        tax
        clc
        adc     #$04
        sta     CONSOL
        lda     TRIG0,x
        beq     @L_ABC3
        lda     D_052E
        bmi     @L_ABD4
        inc     D_052E
        bne     @L_ABD4
@L_ABC3:
        lda     D_052E
        cmp     #$03
        bcc     @L_ABCF
        lda     #$00
        sta     D_0530
@L_ABCF:
        lda     #$00
        sta     D_052E
@L_ABD4:
        dec     D_36CF
        bpl     @L_AC1A
        lda     #$3C
        sta     D_36CF
        dec     D_0694
        bpl     @L_AC1A
        lda     RANDOM
        and     #$1F
        ldy     #$10
        adc     (gPointer_70),y
        sta     D_0694
        lda     D_0695
        bne     @L_ABFC
        inc     D_0695
        lda     #$00
        jmp     @L_AC0C
@L_ABFC:
        lda     RANDOM
        and     #$03
        cmp     D_371E
        beq     @L_ABFC
        sta     D_371E
        asl     a
        asl     a
        asl     a
@L_AC0C:
        tax
        ldy     #$00
@L_AC0F:
        lda     D_B6ED+$44B,x
        sta     (gPointer_7A),y
        inx
        iny
        cpy     #$08
        bcc     @L_AC0F
@L_AC1A:
        ldx     #$01
        lda     D_0695
        beq     @L_AC28
        lda     D_0699
        bne     @L_AC28
        ldx     #$02
@L_AC28:
        stx     D_0540
        lda     gPlayer2HorizontalPosition_0684
        bne     @L_AC36
        lda     RANDOM
        sta     gRandomNumber
@L_AC36:
        dec     D_36CE
        bne     @L_AC4E
        lda     #$02
        sta     D_36CE
        lda     gRandomNumber
        bpl     @L_AC4B
        dec     gPlayer2HorizontalPosition_0684
        jmp     @L_AC4E
@L_AC4B:
        inc     gPlayer2HorizontalPosition_0684
@L_AC4E:
        lda     D_0681
        sec
        sbc     #$2B
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        cmp     #$05
        bcc     @L_AC5E
        lda     #$0A
@L_AC5E:
        sta     D_36D0
        ldx     #$08
        lda     #<DisplayListInterruptHandler1
        sta     VDSLST
        lda     #>DisplayListInterruptHandler1
        sta     VDSLST+1
        lda     #$00
        sta     HSCROL
@L_AC72:
        dec     D_36F1,x
        lda     D_36F1,x
        beq     @L_AC7D
        jmp     @L_AD88
@L_AC7D:
        txa
        tay
        lda     (gPointer_7A),y
        cpx     #$06
        beq     @L_AC89
        clc
        adc     D_0699
@L_AC89:
        sta     D_36F1,x
        cpx     D_36D0
        bne     @L_ACA9
        lda     D_0688
        bne     @L_ACA9
        lda     D_0680
        clc
        adc     D_053A,x
        sta     D_0680
        sta     HPOSP0
        clc
        adc     #$08
        sta     HPOSP1
@L_ACA9:
        cpx     #$02
        bne     @L_ACCB
        lda     gPlayer2HorizontalPosition_0682
        beq     @L_ACCB
        clc
        adc     D_053A,x
        sta     gPlayer2HorizontalPosition_0682
        cmp     #$21
        bcs     @L_ACC2
        lda     #$E1
        jmp     @L_ACC8
@L_ACC2:
        cmp     #$E1
        bcc     @L_ACCB
        lda     #$21
@L_ACC8:
        sta     gPlayer2HorizontalPosition_0682
@L_ACCB:
        cpx     #$03
        bne     @L_ACED
        lda     gPlayer2HorizontalPosition_0696
        beq     @L_ACED
        clc
        adc     D_053A,x
        sta     gPlayer2HorizontalPosition_0696
        cmp     #$21
        bcs     @L_ACE4
        lda     #$E1
        jmp     @L_ACEA
@L_ACE4:
        cmp     #$E1
        bcc     @L_ACED
        lda     #$21
@L_ACEA:
        sta     gPlayer2HorizontalPosition_0696
@L_ACED:
        lda     D_0080,x
        clc
        adc     D_053A,x
        cmp     #$04
        bcs     @L_ACFC
        sta     D_0080,x
        jmp     @L_AD88
@L_ACFC:
        pha
        txa
        tay
        lda     D_B6ED+$409,y
        sta     gPointer_C0
        clc
        adc     #$03
        sta     gPointer_C2
        lda     #$07
        sta     gPointerHi_C1
        sta     gPointerHi_C3
        ldy     #$00
        pla
        cmp     #$00
        bpl     @L_AD46
        clc
        adc     #$04
        sta     D_0080,x
        lda     (gPointer_C0),y
        clc
        adc     #$01
        sta     (gPointer_C0),y
        iny
        lda     (gPointer_C0),y
        adc     #$00
        sta     (gPointer_C0),y
        dey
        lda     (gPointer_C0),y
        sec
        sbc     D_B6ED+$412,x
        sec
        sbc     #$30
        bcc     @L_AD43
        clc
        adc     D_B6ED+$412,x
        sta     (gPointer_C0),y
        iny
        lda     D_B6ED+$41B,x
        adc     #$00
        sta     (gPointer_C0),y
@L_AD43:
        jmp     @L_AD78
@L_AD46:
        sec
        sbc     #$04
        sta     D_0080,x
        lda     (gPointer_C0),y
        sec
        sbc     #$01
        sta     (gPointer_C0),y
        iny
        lda     (gPointer_C0),y
        sbc     #$00
        sta     (gPointer_C0),y
        dey
        cmp     D_B6ED+$41B,x
        bcc     @L_AD6A
        bne     @L_AD78
        lda     (gPointer_C0),y
        cmp     D_B6ED+$412,x
        bcc     @L_AD6A
        bne     @L_AD78
@L_AD6A:
        lda     (gPointer_C0),y
        clc
        adc     #$30
        sta     (gPointer_C0),y
        iny
        lda     (gPointer_C0),y
        adc     #$00
        sta     (gPointer_C0),y
@L_AD78:
        ldy     #$00
        lda     (gPointer_C0),y
        clc
        adc     #$60
        sta     (gPointer_C2),y
        iny
        lda     (gPointer_C0),y
        adc     #$00
        sta     (gPointer_C2),y
@L_AD88:
        dex
        bmi     @L_AD8E
        jmp     @L_AC72
@L_AD8E:
        lda     D_0689
        beq     @L_AD96
@L_AD93:
        jmp     @L_B180
@L_AD96:
        lda     D_069D
        beq     @L_ADA8
        lda     D_069C
        bne     @L_ADA3
        jmp     @L_AEF5
@L_ADA3:
        lda     #$00
        sta     D_069D
@L_ADA8:
        lda     D_069B
        bne     @L_ADB0
        jmp     @L_AEF5
@L_ADB0:
        dec     D_2FD0
        beq     @L_ADB8
        jmp     @L_AEF5
@L_ADB8:
        lda     #$03
        sta     D_2FD0
        lda     D_0686
        beq     @L_ADC5
        jmp     @L_AE56
@L_ADC5:
        lda     D_054E
        beq     @L_ADD2
        ldx     D_054F
        bne     @L_ADF9
        jmp     @L_AE56
@L_ADD2:
        ldy     #$0F
        lda     (gPointer_70),y
        asl     a
        tay
        ldx     #$FC
        lda     D_0012,y
        cmp     #$46
        bcc     @L_ADF9
        ldx     #$04
        cmp     #$A4
        bcs     @L_ADF9
        ldx     #$FD
        lda     D_0011,y
        cmp     #$2A
        bcc     @L_ADF9
        ldx     #$03
        cmp     #$A0
        bcs     @L_ADF9
        jmp     @L_AE56
@L_ADF9:
        lda     #$00
        sta     D_0550
        sta     D_0551
        txa
        cmp     #$FC
        beq     @L_AE24
        cmp     #$04
        beq     @L_AE1A
        sta     D_0550
        ldy     D_054E
        bne     @L_AE17
        ldy     D_0530
        bne     @L_AE56
@L_AE17:
        jmp     @L_AE44
@L_AE1A:
        ldy     D_0681
        cpy     #$CE
        bcc     @L_AE24
        jmp     @L_AD93
@L_AE24:
        sta     D_0551
        ldy     D_054E
        bne     @L_AE31
        ldy     D_0530
        bne     @L_AE56
@L_AE31:
        sta     D_0688
        cmp     #$00
        bpl     @L_AE44
        lda     D_0681
        cmp     #$CE
        bcs     @L_AE44
        lda     #$10
        sta     D_068F
@L_AE44:
        lda     #$01
        sta     D_0686
        sta     D_06F0
        sta     D_0004
        sta     D_0530
        lda     #$03
        sta     D_0552
@L_AE56:
        ldx     #$00
        lda     D_0552
        beq     @L_AE5F
        ldx     #$02
@L_AE5F:
        lda     D_0550
        beq     @L_AE8E
        bmi     @L_AE7A
        lda     #<D_3020
        sta     gPointer_D2
        lda     #>D_3020
        sta     gPointerHi_D3
        lda     D_B6ED+$289,x
        sta     gPointer_D0
        lda     D_B6ED+$28A,x
        sta     gPointerHi_D1
        bne     @L_AEAE
@L_AE7A:
        lda     #<(D_B6ED+$138)
        sta     gPointer_D0
        lda     #>(D_B6ED+$138)
        sta     gPointerHi_D1
        lda     D_B6ED+$28D,x
        sta     gPointer_D2
        lda     D_B6ED+$28E,x
        sta     gPointerHi_D3
        bne     @L_AEAE
@L_AE8E:
        lda     D_0551
        cmp     #$04
        bne     @L_AE9A
        txa
        clc
        adc     #$08
        tax
@L_AE9A:
        lda     D_B6ED+$291,x
        sta     gPointer_D0
        lda     D_B6ED+$292,x
        sta     gPointerHi_D1
        lda     D_B6ED+$295,x
        sta     gPointer_D2
        lda     D_B6ED+$296,x
        sta     gPointerHi_D3
@L_AEAE:
        lda     D_0686
        beq     @L_AED0
        lda     D_0680
        clc
        adc     D_0550
        sta     D_0680
        sta     HPOSP0
        clc
        adc     #$08
        sta     HPOSP1
        lda     D_0681
        clc
        adc     D_0551
        sta     D_0681
@L_AED0:
        lda     D_0681
        tax
        ldy     #$15
@L_AED6:
        lda     (gPointer_D0),y
        sta     D_2400,x
        lda     (gPointer_D2),y
        sta     D_2500,x
        inx
        dey
        bpl     @L_AED6
        dec     D_0552
        bpl     @L_AEF5
        sta     D_0686
        sta     D_0688
        sta     D_0552
        sta     D_054F
@L_AEF5:
        ldx     #$31
@L_AEF7:
        lda     D_B6ED+$46B,x
        ldy     D_0004
        bpl     @L_AF02
        eor     D_0001
        and     #$F6
@L_AF02:
        sta     D_04F1,x
        dex
        bpl     @L_AEF7
        lda     D_068C
        bmi     @L_AF10
        jmp     @L_AF70
@L_AF10:
        lda     D_068D
        cmp     #$FF
        bne     @L_AF5A
        lda     #$00
        sta     D_068C
        ldy     #$40
@L_AF1E:
        dey
        bpl     @L_AF24
        jmp     @L_AF70
@L_AF24:
        lda     RANDOM
        and     #$07
        cmp     #$05
        bcs     @L_AF1E
        asl     a
        asl     a
        asl     a
        tax
        lda     D_102A,x
        cmp     #$60
        bne     @L_AF1E
        stx     D_068D
        lda     D_0693
        and     #$01
        tay
        lda     D_B6ED+$441,y
        sta     D_102C,x
        clc
        adc     #$01
        sta     D_1052,x
        adc     #$01
        sta     D_1053,x
        adc     #$01
        sta     D_1054,x
        jmp     @L_AF70
@L_AF5A:
        ldx     D_068D
        lda     #$FF
        sta     D_068D
        jsr     func_B5F3
        lda     RANDOM
        and     #$03
        clc
        adc     #$04
        sta     D_068C
@L_AF70:
        lda     D_0689
        beq     @L_AF78
        jmp     @L_B180
@L_AF78:
        lda     D_0681
        cmp     #$4D
        bne     @L_AF9B
        lda     D_0680
        sec
        sbc     gPlayer2HorizontalPosition_0682
        ldx     D_0683
        bpl     @L_AF91
        clc
        adc     #$09
        jmp     @L_AF94
@L_AF91:
        sec
        sbc     #$06
@L_AF94:
        cmp     #$04
        bcs     @L_AF9B
        jmp     @L_B171
@L_AF9B:
        lda     D_0681
        cmp     #$5D
        bne     @L_AFD2
        lda     D_0680
        sec
        sbc     gPlayer2HorizontalPosition_0696
        clc
        adc     #$02
        cmp     #$04
        bcs     @L_AFD2
        lda     #$00
        sta     gPlayer2HorizontalPosition_0696
        sta     D_0686
        jsr     func_B6DC
        lda     RANDOM
        and     #$0F
        adc     #$64
        sta     D_0697
        lda     gPlayerMissile2Colour_0522
        sta     D_0008
        sta     D_0009
        sta     D_0698
        sta     D_06F3
@L_AFD2:
        lda     D_0680
        cmp     #$21
        bcs     @L_AFF5
        lda     #$E1
@L_AFDB:
        sta     D_0680
        sta     HPOSP0
        clc
        adc     #$08
        sta     HPOSP1
        sta     D_0689
        sta     D_068B
        lda     #$00
        sta     D_0686
        jmp     @L_B180
@L_AFF5:
        cmp     #$D3
        bcc     @L_AFFE
        lda     #$13
        jmp     @L_AFDB
@L_AFFE:
        lda     D_0681
        sec
        sbc     #$1B
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        sta     D_3BBF
        beq     @L_B010
        jmp     @L_B10C
@L_B010:
        lda     #$31
        sta     D_3BC2
        jsr     func_B629
        cmp     #$60
        beq     @L_B026
        iny
        lda     (gPointer_D4),y
        cmp     #$60
        beq     @L_B026
        jmp     @L_B171
@L_B026:
        iny
        iny
        lda     (gPointer_D4),y
        dey
        dey
        cmp     #$6E
        beq     @L_B037
        cmp     #$72
        bne     @L_B057
        jmp     @L_B171
@L_B037:
        lda     D_0680
        and     #$F0
        clc
        adc     #$08
        sta     gPlayer2HorizontalPosition_0692
        lda     #$02
        sta     D_068E
        lda     #$FF
        sta     D_068D
        lda     RANDOM
        and     #$03
        clc
        adc     #$04
        sta     D_068C
@L_B057:
        lda     D_0698
        beq     @L_B075
        lda     D_068E
        clc
        adc     #$02
        sta     D_068E
        lda     D_0680
        and     #$F0
        clc
        adc     #$08
        sta     gPlayer2HorizontalPosition_0692
        lda     #$00
        sta     D_0698
@L_B075:
        jsr     func_B5CC
        sta     D_06F2
        lda     #$00
        sta     D_0690
        lda     D_0691
        lsr     a
        php
        and     #$1F
        tax
        lda     D_3BD0,x
        sta     D_068F
        sed
        lda     D_0691
        lsr     a
        and     #$20
        beq     @L_B0A0
        lda     D_068F
        clc
        adc     #$32
        sta     D_068F
@L_B0A0:
        lda     D_068F
        asl     a
        rol     D_0690
        asl     a
        rol     D_0690
        asl     a
        rol     D_0690
        asl     a
        rol     D_0690
        clc
        adc     #$50
        sta     D_068F
        bcc     @L_B0BE
        inc     D_0690
@L_B0BE:
        plp
        bcc     @L_B0CA
        lda     D_068F
        clc
        adc     #$05
        sta     D_068F
@L_B0CA:
        cld
        lda     #$00
        sta     D_0686
        lda     D_102A
        and     D_1032
        and     D_103A
        and     D_1042
        and     D_104A
        cmp     #$67
        bne     @L_B106
        ldx     #$04
        jsr     func_A3CF
        lda     #$01
        sta     D_069D
        inc     D_0693
        lda     #$10
        clc
        adc     D_0690
        sta     D_0690
        ldy     #$10
        lda     (gPointer_70),y
        cmp     #$06
        bcc     @L_B106
        sec
        sbc     #$0A
        sta     (gPointer_70),y
@L_B106:
        jsr     func_A371
        jmp     @L_B180
@L_B10C:
        cmp     #$06
        bcs     @L_B13E
        lda     D_0686
        beq     @L_B118
        jmp     @L_B180
@L_B118:
        lda     #$19
        sta     D_3BC2
        jsr     func_B629
        beq     @L_B133
        cmp     #$03
        bcc     @L_B171
        cmp     #$54
        bcc     @L_B180
        cmp     #$5A
        bcs     @L_B180
        lda     D_22AF
        bne     @L_B180
@L_B133:
        lda     #$01
        sta     D_0688
        sta     D_068A
        jmp     @L_B171
@L_B13E:
        bne     @L_B163
        lda     D_0681
        cmp     #$7D
        bne     @L_B180
        lda     D_0680
        sec
        sbc     gPlayer2HorizontalPosition_0684
        ldx     gRandomNumber
        bpl     @L_B159
        clc
        adc     #$09
        jmp     @L_B15C
@L_B159:
        sec
        sbc     #$06
@L_B15C:
        cmp     #$04
        bcs     @L_B180
        jmp     @L_B171
@L_B163:
        cmp     #$0B
        bcs     @L_B180
        lda     P0PF
        ora     P1PF
        and     #$07
        beq     @L_B180
@L_B171:
        lda     #$00
        sta     D_0686
        lda     #$01
        sta     D_0689
        lda     #$FE
        sta     D_0691
@L_B180:
        lda     D_0691
        cmp     #$FF
        beq     @L_B171
        cmp     #$78
        bne     @L_B1A9
        lda     #$34
        sta     gPlayfield3Colour_0525
        lda     #$C2
        ldy     #$0D
@L_B194:
        sta     D_179F,y
        dey
        bpl     @L_B194
        lda     #$C1
        sta     D_17AD
        lda     #$FF
        ldy     #$07
@L_B1A3:
        sta     D_1C08,y
        dey
        bpl     @L_B1A3
@L_B1A9:
        lda     D_069D
        bne     @L_B209
        dec     D_0DA2
        bpl     @L_B209
        lda     #$0F
        sta     D_0DA2
        lda     D_0697
        beq     @L_B1C0
        dec     D_0697
@L_B1C0:
        lda     D_069B
        beq     @L_B209
        dec     D_0691
        lda     D_0691
        cmp     #$14
        bne     @L_B1D9
        lda     #$30
        sta     gPlayfield3Colour_0525
        lda     #$01
        sta     D_06F1
@L_B1D9:
        ldx     #$07
@L_B1DB:
        asl     D_1C08,x
        dex
        bpl     @L_B1DB
        lda     D_1C08
        bne     @L_B209
        lda     D_0691
        bmi     @L_B209
        beq     @L_B209
        sec
        sbc     #$01
        lsr     a
        lsr     a
        lsr     a
        tax
        inx
        lda     #$00
        sta     D_179F,x
        lda     #$C1
        sta     D_179E,x
        lda     #$FF
        ldy     #$07
@L_B203:
        sta     D_1C08,y
        dey
        bpl     @L_B203
@L_B209:
        lda     D_068E
        beq     @L_B244
        ldx     #$05
        cmp     #$02
        bne     @L_B220
@L_B214:
        lda     D_B6ED+$3E1,x
        sta     D_2626,x
        dex
        bpl     @L_B214
        jmp     @L_B229
@L_B220:
        lda     D_B6ED+$3E7,x
        sta     D_2626,x
        dex
        bpl     @L_B220
@L_B229:
        ldx     #$05
@L_B22B:
        lda     D_B6ED+$3DB,x
        sta     D_2726,x
        dex
        bpl     @L_B22B
        sed
        lda     D_0690
        clc
        adc     D_068E
        sta     D_0690
        lda     #$78
        sta     D_0DA3
@L_B244:
        ldy     #$0C
        sed
        lda     D_068F
        clc
        adc     (gPointer_70),y
        sta     (gPointer_70),y
        iny
        lda     (gPointer_70),y
        adc     D_0690
        sta     (gPointer_70),y
        iny
        lda     (gPointer_70),y
        adc     #$00
        sta     (gPointer_70),y
        cld
        lda     #$00
        sta     D_068F
        sta     D_0690
        sta     D_068E
        lda     #>D_0600
        sta     gPointerHi_77
        ldx     #$B5
        lda     #<D_0600
        sta     gPointer_76
        lda     #$D0
        sta     D_007C
        jsr     func_B659
        ldx     #$C0
        lda     #<D_0620
        sta     gPointer_76
        lda     #$90
        sta     D_007C
        jsr     func_B659
        lda     D_0699
        asl     a
        tax
        ldy     #$03
@L_B28F:
        lda     D_B6ED+$3C3,x
        sta     D_1004,y
        inx
        dey
        bpl     @L_B28F
        ldy     #$07
        ldx     #$0F
        lda     D_054E
        beq     @L_B2A4
        ldx     #$07
@L_B2A4:
        lda     D_B6ED+$3CB,x
        sta     D_1010,y
        dex
        dey
        bpl     @L_B2A4
        ldy     #$00
        lda     D_0DA3
        beq     @L_B2BB
        dec     D_0DA3
        ldy     gPlayer2HorizontalPosition_0692
@L_B2BB:
        sty     gPlayer2HorizontalPosition_0692
        lda     D_06F0
        beq     @L_B2DB
        lda     #$00
        sta     D_06F0
        lda     D_0BA7
        ora     D_0BAC
        bne     @L_B315
        sta     D_0BA0
        lda     #$19
        sta     D_0BA1
        jmp     @L_B300
@L_B2DB:
        ldx     D_0BA0
        cpx     #$FF
        beq     @L_B315
        dec     D_0BA1
        dec     D_0BA1
        dec     D_0BA1
        lda     D_0BA1
        cmp     #$05
        bcc     @L_B30B
        cmp     D_0BA2,x
        bcs     @L_B300
        inc     D_0BA0
        clc
        adc     #$05
        sta     D_0BA1
@L_B300:
        sta     AUDF4
        lda     #$A4
        sta     AUDC4
        jmp     @L_B315
@L_B30B:
        lda     #$00
        sta     AUDC4
        lda     #$FF
        sta     D_0BA0
@L_B315:
        lda     D_06F1
        beq     @L_B336
        lda     #$00
        sta     D_06F1
        sta     D_0BAC
        lda     #$FF
        sta     D_0BA0
        lda     #$03
        sta     D_0BA5
        lda     #$06
        sta     D_0BA7
        lda     #$B4
        jmp     @L_B370
@L_B336:
        lda     D_0BA7
        beq     @L_B37B
        dec     D_0BA7
        beq     @L_B34C
        cmp     #$04
        bcs     @L_B37B
        lda     #$A0
        sta     AUDC4
        jmp     @L_B37B
@L_B34C:
        lda     #$06
        sta     D_0BA7
        lda     D_0BA6
        clc
        adc     #$14
        cmp     #$DD
        bcc     @L_B370
        dec     D_0BA5
        beq     @L_B365
        lda     #$B4
        jmp     @L_B370
@L_B365:
        lda     #$00
        sta     D_0BA7
        sta     AUDC4
        jmp     @L_B37B
@L_B370:
        sta     D_0BA6
        sta     AUDF4
        lda     #$A8
        sta     AUDC4
@L_B37B:
        lda     D_06F2
        beq     @L_B394
        lda     #$00
        sta     D_06F2
        lda     #$FF
        sta     D_0BA0
        lda     #$15
        sta     D_0BA9
        lda     #$02
        sta     D_0BA8
@L_B394:
        lda     D_0BA8
        beq     @L_B3BF
        dec     D_0BA8
        bne     @L_B3BF
        lsr     D_0BA9
        bne     @L_B3AB
        lda     #$00
        sta     AUDC4
        jmp     @L_B3BF
@L_B3AB:
        lda     #$00
        ldx     #$02
        bcc     @L_B3B4
        dex
        lda     #$8A
@L_B3B4:
        sta     AUDC4
        stx     D_0BA8
        lda     #$0F
        sta     AUDF4
@L_B3BF:
        lda     D_06F3
        beq     @L_B3E2
        lda     #$00
        sta     D_06F3
        sta     D_0BA7
        lda     #$FF
        sta     D_0BA0
        lda     #$05
        sta     D_0BAC
        lda     #$04
        sta     D_0BAA
        tax
        lda     D_B6ED+$3ED,x
        jmp     @L_B422
@L_B3E2:
        lda     D_0BAC
        beq     @L_B42D
        dec     D_0BAC
        beq     @L_B3F8
        cmp     #$03
        bcs     @L_B42D
        lda     #$A0
        sta     AUDC4
        jmp     @L_B42D
@L_B3F8:
        lda     #$05
        sta     D_0BAC
        ldx     D_0BAA
        lda     D_0BAB
        sec
        sbc     #$0F
        cmp     D_B6ED+$3F2,x
        bcs     @L_B422
        dec     D_0BAA
        bmi     @L_B417
        dex
        lda     D_B6ED+$3ED,x
        jmp     @L_B422
@L_B417:
        lda     #$00
        sta     D_0BAC
        sta     AUDC4
        jmp     @L_B42D
@L_B422:
        sta     D_0BAB
        sta     AUDF4
        lda     #$A9
        sta     AUDC4
@L_B42D:
        lda     D_06F4
        beq     @L_B451
        lda     #$00
        sta     D_06F4
        sta     D_0BA7
        sta     D_0BAC
        lda     #$02
        sta     D_0BB7
        sta     D_0BB9
        lda     #$FF
        sta     D_0BA0
        lda     #$01
        sta     D_0BB8
        bne     @L_B497
@L_B451:
        lda     D_0BB9
        beq     @L_B49C
        dec     D_0BB9
        bne     @L_B49C
        lda     D_0BB7
        sta     D_0BB9
        cmp     #$02
        beq     @L_B47B
        dec     D_0BB8
        lda     D_0BB8
        beq     @L_B472
        sta     AUDF4
        bne     @L_B497
@L_B472:
        sta     D_0BB9
        sta     AUDC4
        jmp     @L_B49C
@L_B47B:
        lda     #$08
        sta     AUDF4
        lda     D_0BB8
        clc
        adc     #$04
        sta     D_0BB8
        cmp     #$10
        bcc     @L_B497
        lda     #$03
        sta     D_0BB7
        lda     #$0B
        sta     D_0BB8
@L_B497:
        ora     #$80
        sta     AUDC4
@L_B49C:
        lda     D_06F5
        beq     @L_B4C0
        lda     #$00
        sta     D_06F5
        sta     D_0BA7
        sta     D_0BAC
        lda     #$01
        sta     D_0BBA
        sta     D_0BBC
        lda     #$FF
        sta     D_0BA0
        lda     #$01
        sta     D_0BBB
        bne     @L_B516
@L_B4C0:
        lda     D_0BBC
        beq     @L_B51B
        dec     D_0BBC
        bne     @L_B51B
        lda     D_0BBA
        sta     D_0BBC
        cmp     #$01
        beq     @L_B4FA
        dec     D_0BBB
        lda     D_0BBB
        beq     @L_B4F1
        sta     D_0BBD
        lda     #$0B
        sec
        sbc     D_0BBD
        asl     a
        clc
        adc     #$0F
        sta     AUDF4
        lda     D_0BBB
        bne     @L_B516
@L_B4F1:
        sta     D_0BBC
        sta     AUDC4
        jmp     @L_B51B
@L_B4FA:
        lda     #$46
        sta     AUDF4
        lda     D_0BBB
        clc
        adc     #$04
        sta     D_0BBB
        cmp     #$10
        bcc     @L_B516
        lda     #$03
        sta     D_0BBA
        lda     #$0B
        sta     D_0BBB
@L_B516:
        ora     #$20
        sta     AUDC4
@L_B51B:
        lda     D_069B
        beq     @L_B52E
        lda     D_069E
        bne     @L_B52E
        sta     gPlayer2HorizontalPosition_0682
        sta     gPlayer2HorizontalPosition_0684
        jmp     @L_B585
@L_B52E:
        lda     gPlayer2HorizontalPosition_0682
        bne     @L_B54D
        ldy     #$03
        ldx     #$21
        lda     #$16
        jsr     func_B5A7
        cmp     #$48
        beq     @L_B543
        jmp     @L_B585
@L_B543:
        lda     #$21
        sta     gPlayer2HorizontalPosition_0682
        lda     #$01
        sta     D_0683
@L_B54D:
        dec     D_37E0
        bne     @L_B585
        lda     #$04
        sta     D_37E0
        ldy     #$03
        ldx     #$01
        lda     D_0683
        bpl     @L_B562
        ldx     #$FF
@L_B562:
        txa
        clc
        adc     gPlayer2HorizontalPosition_0682
        tax
        lda     #$16
        jsr     func_B5A7
        bne     @L_B57B
        ldx     #$FF
        lda     D_0683
        bpl     @L_B578
        ldx     #$01
@L_B578:
        stx     D_0683
@L_B57B:
        lda     gPlayer2HorizontalPosition_0682
        clc
        adc     D_0683
        sta     gPlayer2HorizontalPosition_0682
@L_B585:
        lda     D_0697
        bne     @L_B5A1
        lda     gPlayer2HorizontalPosition_0696
        bne     @L_B5A1
        lda     #$1C
        ldx     #$21
        ldy     #$04
        jsr     func_B5A7
        cmp     #$48
        bne     @L_B5A1
        lda     #$21
        sta     gPlayer2HorizontalPosition_0696
@L_B5A1:
        sta     HITCLR
        jmp     $FCB2
; reads the character at horizontal position X in a screen line: A is the low byte of the line's address operand in the
; display list (page $07), and the index is (X - $19 - D_0080[Y]) / 4, D_0080[Y] the row's fine scroll; Y is kept in
; D_37DF while the pointer is read
func_B5A7:
        sty     D_37DF
        sta     gPointer_9C
        lda     #$07
        sta     gPointerHi_9D
        ldy     #$00
        lda     (gPointer_9C),y
        sta     gPointer_9A
        iny
        lda     (gPointer_9C),y
        sta     gPointerHi_9B
        ldy     D_37DF
        txa
        sec
        sbc     #$19
        sec
        sbc     D_0080,y
        lsr     a
        lsr     a
        tay
        lda     (gPointer_9A),y
        rts
; draws a filled slot: the codes $67-$69 at (gPointer_D4)+Y on the slot row's first line, then $6A-$6D 40 bytes on
; (Y+2+$26), on its second; Y is left at the last byte written
func_B5CC:
        lda     #$67
        sta     (gPointer_D4),y
        iny
        lda     #$68
        sta     (gPointer_D4),y
        iny
        lda     #$69
        sta     (gPointer_D4),y
        tya
        clc
        adc     #$26
        tay
        lda     #$6A
        sta     (gPointer_D4),y
        iny
        lda     #$6B
        sta     (gPointer_D4),y
        iny
        lda     #$6C
        sta     (gPointer_D4),y
        iny
        lda     #$6D
        sta     (gPointer_D4),y
        rts
; draws an empty slot at offset X: the codes $60-$63 at D_102A on the slot row's first line, and $64, $00, $00, $65
; 40 bytes on at D_1052, on its second; func_B61A calls it for the five slots, X = 0, 8, 16, 24, 32
func_B5F3:
        lda     #$60
        sta     D_102A,x
        lda     #$61
        sta     D_102B,x
        lda     #$62
        sta     D_102C,x
        lda     #$63
        sta     D_102D,x
        lda     #$64
        sta     D_1052,x
        lda     #$00
        sta     D_1053,x
        sta     D_1054,x
        lda     #$65
        sta     D_1055,x
        rts
func_B61A:
        ldx     #$00
@L_B61C:
        jsr     func_B5F3
        txa
        clc
        adc     #$08
        tax
        cmp     #$21
        bcc     @L_B61C
        rts
; reads the character at (D_0680 - D_3BC2 - D_0080[D_3BBF-1]) / 4 in the screen line of the figure's band D_3BBF, whose
; address operand D_B6ED+$436 finds in the display list (page $07): under the figure when D_3BC2 is $19 (bands 1 to 5),
; at D_0680 less 1, to the figure's left, when it is $31 (the slot row); Z is set when the byte is $00 or $0D, a gap
func_B629:
        lda     D_3BBF
        tax
        lda     D_B6ED+$436,x
        sta     gPointer_D6
        lda     #$07
        sta     gPointerHi_D7
        ldy     #$00
        lda     (gPointer_D6),y
        sta     gPointer_D4
        iny
        lda     (gPointer_D6),y
        sta     gPointerHi_D5
        ldx     D_3BBF
        dex
        lda     D_0680
        sec
        sbc     D_3BC2
        sec
        sbc     D_0080,x
        lsr     a
        lsr     a
        tay
        lda     (gPointer_D4),y
        beq     @L_B658
        cmp     #$0D
@L_B658:
        rts
; writes a player's score, the three BCD bytes at (gPointer_76)+$0E down to +$0C, as six digit codes at D_1700+X, each
; nibble plus D_007C; leading zero nibbles are stored as $00, and when all six are zero the last becomes D_007C alone
func_B659:
        ldy     #$0E
@L_B65B:
        lda     (gPointer_76),y
        and     #$F0
        bne     @L_B680
        sta     D_1700,x
        inx
        lda     (gPointer_76),y
        and     #$0F
        bne     @L_B68F
        sta     D_1700,x
        inx
        dey
        cpy     #$0B
        bne     @L_B65B
        dex
        lda     D_007C
        sta     D_1700,x
        bne     @L_B69B
@L_B67C:
        lda     (gPointer_76),y
        and     #$F0
@L_B680:
        lsr     a
        lsr     a
        lsr     a
        lsr     a
        clc
        adc     D_007C
        sta     D_1700,x
        inx
        lda     (gPointer_76),y
        and     #$0F
@L_B68F:
        clc
        adc     D_007C
        sta     D_1700,x
        inx
        dey
        cpy     #$0B
        bne     @L_B67C
@L_B69B:
        rts
; ends a game: clears the tries D_069B, each player block's saved tries (D_0600, D_0620), D_0078 (which func_A371
; tests before drawing the figure) and gPointer_70, the pointer back to the first block, then calls func_A371
func_B69C:
        lda     #$00
        sta     D_0600
        sta     D_0620
        sta     D_069B
        sta     D_0078
        sta     gPointer_70
        jsr     func_A371
        rts
; copies 22 bytes from two tables into the pages at $2600 and $2700 from offset $5D on; the source is read backward, the destination written forward
func_B6AF:
        ldy     #$5D
        ldx     #$15
@L_B6B3:
        lda     D_B6ED+$18A,x
        sta     D_2600,y
        lda     D_3072,x
        sta     D_2700,y
        iny
        dex
        bpl     @L_B6B3
        rts
