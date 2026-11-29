; never returns (its caller is func_A000): fills D_1028 and D_1438, builds the bit-reversal table at D_2980 and through it copies the bytes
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
        sta     D_00D0
        lda     #>(D_B6ED+$138)
        sta     D_00D1
        lda     #<D_3020
        sta     D_00D2
        lda     #>D_3020
        sta     D_00D3
        ldy     #$00
@L_A0EB:
        lda     (D_00D0),y
        tax
        lda     D_2980,x
        sta     (D_00D2),y
        cmp     #$FF
        beq     @L_A100
        iny
        bne     @L_A0EB
        inc     D_00D1
        inc     D_00D3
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
        sta     D_0524
        lda     #$00
        ldy     #$0F
@L_A1BC:
        sta     D_0600,y
        sta     D_0620,y
        dey
        bpl     @L_A1BC
        sta     D_069E
        sta     D_0682
        sta     D_0683
        sta     D_0684
        sta     D_0695
        sta     D_0696
        lda     #$00
        sta     D_0070
        lda     #$20
        sta     D_0072
        lda     #$06
        sta     D_0071
        sta     D_0073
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
        sta     D_007A
        lda     #$05
        sta     D_007B
        lda     D_0612
        sta     D_0699
        lda     D_0613
        sta     D_054E
        lda     #$C0                    ; NMIEN bits 7 and 6: display list and vertical blank interrupts
        sta     NMIEN
        jsr     func_B6DC
        rts
; probably the frog's death: five frames from the tables at D_B6ED+$261/$26B (the half D_068A picks) go into players
; 0 and 1 at row D_0681 with their colours, then D_069B is counted down; when D_0074 is set and the other block's first
; byte is nonzero, the two state blocks at D_0070/D_0072 are exchanged, else func_A3CF and func_B69C run at zero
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
        sta     D_00D8
        lda     D_B6ED+$262,x
        sta     D_00D9
        lda     D_B6ED+$26B,x
        sta     D_00DA
        lda     D_B6ED+$26C,x
        sta     D_00DB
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
        lda     (D_00D8),y
        sta     D_2400,x
        lda     (D_00DA),y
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
        lda     (D_0072),y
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
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_069B
        ldx     #$00
        iny
@L_A2DC:
        lda     D_0693,x
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_0693,x
        inx
        iny
        cpy     #$04
        bne     @L_A2ED
        inx                             ; D_0696 is not exchanged
@L_A2ED:
        cpy     #$05
        bne     @L_A2DC
        lda     D_069E
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_069E
        iny
        lda     D_0540
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_0540
        lda     #>D_102A
        sta     D_00D5
        lda     #<D_102A
        sta     D_00D4
        ldx     #$00
        stx     D_007E
@L_A312:
        iny
        ldx     D_007E
        lda     D_102A,x
        sta     (D_0070),y
        lda     (D_0072),y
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
        lda     D_007A
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_007A
        iny
        lda     D_0699
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_0699
        iny
        lda     D_054E
        sta     (D_0070),y
        lda     (D_0072),y
        sta     D_054E
        ldx     D_0523
        ldy     D_0524
        stx     D_0524
        sty     D_0523
        ldx     D_0070
        ldy     D_0072
        stx     D_0072
        sty     D_0070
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
; takes two pointers from the table at D_B6ED by the index in X into D_00E0 and D_00E2 and keeps the index in D_2974;
; sets sound channels 1 and 2 to pure tone at volumes 5 and 3 ($A5, $A3) and zeroes the frequencies of channels 1-3;
; D_2873 gets 5 for index 0, 2 for index 2, else 4
func_A3CF:
        lda     D_B6ED,x
        sta     D_00E0
        lda     D_B6ED+1,x
        sta     D_00E1
        lda     D_B6ED+6,x
        sta     D_00E2
        lda     D_B6ED+7,x
        sta     D_00E3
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
; with func_A5DD between runs; then every line's first 48 bytes are repeated after it (probably for a wrap-around scroll)
func_A41A:
        lda     #$08
        sta     D_0FF7
@L_A41F:
        lda     D_0FF7
        asl     a
        tax
        lda     D_B6ED+$424,x
        sta     D_00B8
        clc
        adc     #$60
        sta     D_00BA
        lda     D_B6ED+$425,x
        sta     D_00B9
        adc     #$00
        sta     D_00BB
        lda     D_33E5,x
        sta     D_00BC
        lda     D_33E6,x
        sta     D_00BD
        lda     D_33F7,x
        sta     D_00BE
        lda     D_33F8,x
        sta     D_00BF
        lda     #$00
        sta     D_0FFA
        sta     D_0FFB
        ldx     D_0FF7
        lda     D_0693
        asl     a
        tay
        lda     D_333B,y
        sta     D_009E
        lda     D_333C,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        jsr     func_A62A
        lda     D_0693
        asl     a
        tay
        lda     D_3327,y
        sta     D_009E
        lda     D_3328,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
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
        sta     D_009E
        lda     D_331E,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        bne     @L_A4B6
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     D_009E
        lda     D_3332,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        jsr     func_A5DD
@L_A4B6:
        ldy     D_0FFB
        lda     (D_00BC),y
        ldy     D_0FFA
        sta     (D_00B8),y
        ldy     D_0FFB
        lda     (D_00BE),y
        ldy     D_0FFA
        sta     (D_00BA),y
        inc     D_0FFA
        inc     D_0FFB
        lda     D_0693
        asl     a
        tay
        lda     D_3313,y
        sta     D_009E
        lda     D_3314,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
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
        sta     D_009E
        lda     D_3332,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        jsr     func_A5DD
        jmp     @L_A4B6
@L_A50B:
        lda     D_0693
        asl     a
        tay
        lda     D_331D,y
        sta     D_009E
        lda     D_331E,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        beq     @L_A584
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     D_009E
        lda     D_3332,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        jsr     func_A5DD
        txa
        asl     a
        tay
        lda     D_340A,y
        sta     D_00BD
        lda     D_3409,y
        sta     D_00BC
        lda     D_341C,y
        sta     D_00BF
        lda     D_341B,y
        sta     D_00BE
        lda     #$00
        sta     D_0FFB
@L_A552:
        ldy     D_0FFB
        lda     (D_00BC),y
        ldy     D_0FFA
        sta     (D_00B8),y
        ldy     D_0FFB
        lda     (D_00BE),y
        ldy     D_0FFA
        sta     (D_00BA),y
        inc     D_0FFA
        inc     D_0FFB
        lda     D_0693
        asl     a
        tay
        lda     D_331D,y
        sta     D_009E
        lda     D_331E,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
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
        sta     D_00B8
        clc
        adc     #$30
        sta     D_00BC
        lda     D_B6ED+$425,x
        sta     D_00B9
        adc     #$00
        sta     D_00BD
        ldy     #$2F
@L_A5A3:
        lda     (D_00B8),y
        sta     (D_00BC),y
        dey
        bpl     @L_A5A3
        lda     D_00B8
        clc
        adc     #$60
        sta     D_00B8
        lda     D_00B9
        adc     #$00
        sta     D_00B9
        lda     D_00BC
        clc
        adc     #$60
        sta     D_00BC
        lda     D_00BD
        adc     #$00
        sta     D_00BD
        ldy     #$2F
@L_A5C6:
        lda     (D_00B8),y
        sta     (D_00BC),y
        dey
        bpl     @L_A5C6
        dex
        dex
        bpl     @L_A58E
        lda     #$00
        sta     D_0682
        sta     D_0683
        sta     D_0696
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
        sta     D_009E
        lda     D_3332,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        jsr     func_A62D
        dey
        lda     #$0D
        sta     (D_00B8),y
        sta     (D_00BA),y
        rts
@L_A608:
        ldy     D_0FFA
        lda     #$0D
        sta     (D_00B8),y
        sta     (D_00BA),y
        inc     D_0FFA
        lda     D_0693
        asl     a
        tay
        lda     D_3331,y
        sta     D_009E
        lda     D_3332,y
        sta     D_009F
        txa
        tay
        lda     (D_009E),y
        sec
        sbc     #$01
        ; no rts: the count in A falls through into func_A62A
; stores the accumulator in D_0FF9 and falls through into func_A62D
func_A62A:
        sta     D_0FF9
; clears a run of bytes through both pointers at D_00B8 and D_00BA, starting at the index in D_0FFA, for D_0FF9 bytes
func_A62D:
        ldy     D_0FFA
@L_A630:
        lda     #$00
        sta     (D_00B8),y
        sta     (D_00BA),y
        iny
        dec     D_0FF9
        bne     @L_A630
        sty     D_0FFA
        rts
; the keypad interrupt (func_A000 copies its address into VKYBDI from D_A066); X and Y are pushed after the BIOS's A.
; With D_052F at 2 or more, a code whose low four bits are 9 calls func_A3CF, func_A170 and func_B61A; the five-bit codes
; 3, 7 and 5 toggle D_0074, D_0699 and D_054E, and $1D, $0D, $17, $13 set D_054F to -4, 4, -3, 3
func_A640:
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
        stx     D_0524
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
        sta     (D_0070),y
        bpl     @L_A6D2                 ; always taken: A is 0 or 2
@L_A6A4:
        cmp     #$05
        bne     @L_A6B7
        lda     D_054E
        eor     #$FF
        sta     D_054E
        ldy     #$13
        sta     (D_0070),y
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
; display list interrupt: sets playfield colours 0-2 from D_0501-D_0503 after WSYNC, the character base to $2000 and
; players 2 and 3 from D_0692 and 8 to its right; the next handler is $A70D, its low byte stored here and its high
; byte ($A7, in A) by func_A77C, which also returns from the interrupt
func_A6DD:
        pha
        lda     #$0D
        sta     VDSLST
        lda     D_0501
        sta     WSYNC
        sta     COLPF1
        lda     #$20
        sta     CHBASE
        lda     D_0502
        sta     COLPF0
        lda     D_0503
        sta     COLPF2
        lda     D_0692
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     #$A7
        bne     func_A77C
; second handler of the display list interrupt chain: from its line the playfield is wide ($3F into DMACTL),
; scrolled by D_0080, the background from D_0504 and playfield colours 0-2 from D_0508, D_0506 and D_0507; the next
; handler is func_A73C
func_A70D:
        pha
        lda     #<func_A73C
        sta     VDSLST
        lda     D_0080
        sta     WSYNC
        sta     HSCROL
        lda     D_0504
        sta     COLBK
        lda     #$3F
        sta     DMACTL
        lda     D_0506
        sta     COLPF1
        lda     D_0507
        sta     COLPF2
        lda     D_0508
        sta     COLPF0
        lda     #>func_A73C
        bne     func_A77C
; third handler: its band is scrolled by D_0081 and takes playfield colours 0 and 2 from tables indexed by D_0693;
; players 2 and 3 move to D_0682. X is kept in D_199B because the interrupt saved only A. Falls through into func_A77C
func_A73C:
        pha
        lda     #<func_A781
        sta     VDSLST
        lda     D_0081
        sta     WSYNC
        sta     HSCROL
        lda     D_0509
        sta     COLPF1
        stx     D_199B
        ldx     D_0693
        lda     D_04F1,x
        sta     COLPF0
        lda     D_04F6,x
        sta     COLPF2
        ldx     D_199B
        lda     D_0682
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     D_0520
        sta     COLPM2
        sta     COLPM3
        lda     #>func_A781
; last step of a display list interrupt handler: A becomes the high byte of the next vector, then the saved A is restored
func_A77C:
        sta     VDSLST+1
        pla
        rti
; fourth handler: its band is scrolled by D_0082 and coloured from D_050A-D_050C; the next handler is func_A7A5
func_A781:
        pha
        lda     #<func_A7A5
        sta     VDSLST
        lda     D_0082
        sta     WSYNC
        sta     HSCROL
        lda     D_050B
        sta     COLPF2
        lda     D_050A
        sta     COLPF0
        lda     D_050C
        sta     COLPF1
        lda     #>func_A7A5
        bne     func_A77C
; fifth handler: its band is scrolled by D_0083; players 2 and 3 move to D_0696 in colour D_0522;
; falls through into func_A7D0, whose branch reaches the shared tail
func_A7A5:
        pha
        lda     #<func_A7D2
        sta     VDSLST
        lda     D_0083
        sta     WSYNC
        sta     HSCROL
        lda     D_0696
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     D_0522
        sta     COLPM2
        sta     COLPM3
        lda     D_050D
        sta     COLPF1
        lda     #>func_A7D2
; a relay to the shared tail func_A77C: func_A7A5 falls through into it, and func_A7D2's own branch would land 152 bytes
; back, past a branch's reach
func_A7D0:
        bne     func_A77C
; sixth handler: its band is scrolled by D_0084 and takes playfield colours 0 and 2 from tables indexed by D_0693;
; players 2 and 3 move to D_0684 in colour D_0521. X is kept in D_199B; the next handler is func_A814, its high byte
; passed through func_A7D0 to the shared tail
func_A7D2:
        pha
        lda     #<func_A814
        sta     VDSLST
        lda     D_0084
        sta     WSYNC
        sta     HSCROL
        lda     D_050E
        sta     COLPF1
        stx     D_199B
        ldx     D_0693
        lda     D_04F6,x
        sta     COLPF0
        lda     D_04F1,x
        sta     COLPF2
        ldx     D_199B
        lda     D_0684
        sta     HPOSP2
        clc
        adc     #$08
        sta     HPOSP3
        lda     D_0521
        sta     COLPM2
        sta     COLPM3
        lda     #>func_A814
        bne     func_A7D0
; seventh handler: the character set at $1C00 from its line, one mark per try after the first (D_069B) at D_101D, and six
; countdowns: D_068C steps once every 240 calls, the others cycle animation frames into glyphs of both character sets and
; into players 2 and 3. Keeps X and Y itself, since the interrupt saved only A
func_A814:
        pha
        lda     D_0510
        sta     WSYNC
        sta     COLBK
        lda     #$1C
        sta     CHBASE
        stx     D_199B
        ldx     D_0693
        lda     D_04FB,x
        sta     COLPF3
        lda     #<func_A9F1
        sta     VDSLST
        lda     #>func_A9F1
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
        sta     D_00E6
        lda     #>(D_B6ED+$343)
        sta     D_00E7
        jmp     @L_A9AB
@L_A9A3:
        lda     #<(D_B6ED+$383)
        sta     D_00E6
        lda     #>(D_B6ED+$383)
        sta     D_00E7
@L_A9AB:
        lda     D_0685
        bmi     @L_A9BB
        lda     #<(D_B6ED+$343)
        sta     D_00E8
        lda     #>(D_B6ED+$343)
        sta     D_00E9
        jmp     @L_A9C3
@L_A9BB:
        lda     #<(D_B6ED+$383)
        sta     D_00E8
        lda     #>(D_B6ED+$383)
        sta     D_00E9
@L_A9C3:
        ldx     #$00
@L_A9C5:
        ldy     D_199A
        lda     (D_00E6),y
        sta     D_2653,x
        lda     (D_00E8),y
        sta     D_2684,x
        tya
        clc
        adc     #$20
        tay
        lda     (D_00E6),y
        sta     D_2753,x
        lda     (D_00E8),y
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
; eighth handler: its band is scrolled by D_0085 and coloured from D_0512-D_0514; the next handler is func_AA15
func_A9F1:
        pha
        lda     #<func_AA15
        sta     VDSLST
        lda     D_0085
        sta     WSYNC
        sta     HSCROL
        lda     D_0512
        sta     COLPF0
        lda     D_0513
        sta     COLPF1
        lda     D_0514
        sta     COLPF2
        lda     #>func_AA15
        bne     func_AA37
; ninth handler: its band is scrolled by D_0086 and coloured from D_0515-D_0517; falls through into func_AA37
func_AA15:
        pha
        lda     #<func_AA3C
        sta     VDSLST
        lda     D_0086
        sta     WSYNC
        sta     HSCROL
        lda     D_0515
        sta     COLPF0
        lda     D_0516
        sta     COLPF1
        lda     D_0517
        sta     COLPF2
        lda     #>func_AA3C
; last step of a display list interrupt handler in the lower half: a copy of func_A77C's, which is out of branch range
; there; A becomes the high byte of the next vector, then the saved A is restored
func_AA37:
        sta     VDSLST+1
        pla
        rti
; tenth handler: its band is scrolled by D_0087 and coloured from D_0518-D_051A; the next handler is func_AA60
func_AA3C:
        pha
        lda     #<func_AA60
        sta     VDSLST
        lda     D_0087
        sta     WSYNC
        sta     HSCROL
        lda     D_051A
        sta     COLPF2
        lda     D_0518
        sta     COLPF0
        lda     D_0519
        sta     COLPF1
        lda     #>func_AA60
        bne     func_AA37
; eleventh handler: its band is scrolled by D_0088 and coloured from D_051B-D_051D; the next handler is func_AA84
func_AA60:
        pha
        lda     #<func_AA84
        sta     VDSLST
        lda     D_0088
        sta     WSYNC
        sta     HSCROL
        lda     D_051B
        sta     COLPF0
        lda     D_051C
        sta     COLPF1
        lda     D_051D
        sta     COLPF2
        lda     #>func_AA84
        bne     func_AA37
; twelfth handler: the background colour D_051E and playfield colour 3 from D_0525 from its line, with no scroll;
; the next handler is func_AA9D
func_AA84:
        pha
        lda     D_051E
        sta     WSYNC
        sta     COLBK
        lda     D_0525
        sta     COLPF3
        lda     #<func_AA9D
        sta     VDSLST
        lda     #>func_AA9D
        bne     func_AA37
; last handler (no next vector): playfield colours 3 and 2, then channels 1 and 2 step through the frequency and length
; pairs at D_00E0 and D_00E2 (func_A3CF); unless a length had its top bit set, channel 1 fades while its count runs 5 to 2
; and channel 2 goes quiet below 4. $FF on channel 1 sets D_069C and D_069A (silence), at index 4 calling func_B6DC, func_B61A
func_AA9D:
        pha
        lda     D_0523
        sta     WSYNC
        sta     COLPF3
        lda     D_0524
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
        lda     (D_00E0),y
        cmp     #$FF
        bne     @L_AAE1
        jmp     @L_AB71
@L_AAE1:
        sta     AUDF1
        iny
        lda     (D_00E0),y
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
        sta     D_296F
        sta     AUDC1
        lda     D_00E0
        clc
        adc     #$02
        sta     D_00E0
        lda     D_00E1
        adc     #$00
        sta     D_00E1
        jmp     @L_AB26
@L_AB10:
        cmp     #$06
        bcs     @L_AB26
        cmp     #$02
        bcc     @L_AB26
        lda     D_2971
        bne     @L_AB26
        dec     D_296F
        lda     D_296F
        sta     AUDC1
@L_AB26:
        dec     D_296E
        lda     D_296E
        bne     @L_AB60
        ldy     #$00
        sty     D_2972
        lda     (D_00E2),y
        cmp     #$FF
        beq     @L_AB86
        sta     AUDF2
        iny
        lda     (D_00E2),y
        bpl     @L_AB4A
        and     #$7F
        pha
        lda     #$01
        sta     D_2972
        pla
@L_AB4A:
        jsr     func_AB8E
        sta     D_296E
        lda     D_00E2
        clc
        adc     #$02
        sta     D_00E2
        lda     D_00E3
        adc     #$00
        sta     D_00E3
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
; returns A plus A/2 times D_2873, the factor func_A3CF sets for each sound (5, 2 or 4); probably a note's length
; scaled for the sound being played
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
; @reference func_ABA1
; looks up a byte through a two-level table: A selects a pointer stored in page $07, and the index into the table it
; points to is (X - $19 - D_0080[Y]) / 4, Y being kept in D_37DF while the pointer is read; probably a screen column
; converted to a cell
func_B5A7:
        sty     D_37DF
        sta     D_009C
        lda     #$07
        sta     D_009D
        ldy     #$00
        lda     (D_009C),y
        sta     D_009A
        iny
        lda     (D_009C),y
        sta     D_009B
        ldy     D_37DF
        txa
        sec
        sbc     #$19
        sec
        sbc     D_0080,y
        lsr     a
        lsr     a
        tay
        lda     (D_009A),y
        rts
; stores the codes $67-$69 at (D_00D4)+Y, then $6A-$6D 40 bytes further on (Y+2+$26),
; probably one row below on a 40-byte-wide screen; Y is left at the last byte written
func_B5CC:
        lda     #$67
        sta     (D_00D4),y
        iny
        lda     #$68
        sta     (D_00D4),y
        iny
        lda     #$69
        sta     (D_00D4),y
        tya
        clc
        adc     #$26
        tay
        lda     #$6A
        sta     (D_00D4),y
        iny
        lda     #$6B
        sta     (D_00D4),y
        iny
        lda     #$6C
        sta     (D_00D4),y
        iny
        lda     #$6D
        sta     (D_00D4),y
        rts
; writes a 4-byte pattern at offset X: the codes $60-$63 at D_102A, and $64, $00, $00, $65 40 bytes further on at D_1052,
; probably a frame one row below on a 40-byte-wide screen; func_B61A calls it for X = 0, 8, 16, 24, 32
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
; reads a byte from a table found through two pointers: the low byte of the first comes from a table indexed by D_3BBF, its high byte is $07
; the byte's index is (D_0680 - D_3BC2 - D_0080[D_3BBF-1]) / 4; returns with Z set when the byte is $00 or $0D, game meaning unknown
func_B629:
        lda     D_3BBF
        tax
        lda     D_B6ED+$436,x
        sta     D_00D6
        lda     #$07
        sta     D_00D7
        ldy     #$00
        lda     (D_00D6),y
        sta     D_00D4
        iny
        lda     (D_00D6),y
        sta     D_00D5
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
        lda     (D_00D4),y
        beq     @L_B658
        cmp     #$0D
@L_B658:
        rts
; writes the three BCD bytes at (D_0076)+$0E down to +$0C as six digit codes at D_1700+X, each nibble plus D_007C;
; leading zero nibbles are stored as $00 (probably blank), and when all six are zero the last becomes D_007C alone;
; probably a score or counter shown with its leading zeros suppressed
func_B659:
        ldy     #$0E
@L_B65B:
        lda     (D_0076),y
        and     #$F0
        bne     @L_B680
        sta     D_1700,x
        inx
        lda     (D_0076),y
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
        lda     (D_0076),y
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
        lda     (D_0076),y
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
; clears a group of state variables, then calls func_A371; purpose of the variables unknown
func_B69C:
        lda     #$00
        sta     D_0600
        sta     D_0620
        sta     D_069B
        sta     D_0078
        sta     D_0070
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
