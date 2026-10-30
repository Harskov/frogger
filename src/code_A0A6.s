; @reference func_A0A6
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
; clears the pages at D_2400 and D_2500, puts players 0 and 1 at horizontal positions $78 and $80,
; and, when D_0078 is nonzero, copies 22 bytes into each page from offset $78; then resets state and calls func_B6DC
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
; takes two pointers from the table at D_B6ED by the index in X into D_00E0 and D_00E2, keeps the index,
; sets the controls of sound channels 1 and 2 and silences channels 1-3' frequencies;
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
; @reference func_A41A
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
; probably the keypad interrupt (through VKYBDI): the BIOS has pushed A, so X and Y are saved here and A is pulled
; last. Acts only when D_052F is 2 or more; the key code's low four bits pick the action: 9 restarts through
; func_A3CF, func_A170 and func_B61A, 3 toggles D_0074 and D_0524 ($D0/$D4), 7 toggles D_0699 (0/2), 5 inverts
; D_054E, and four other codes set D_054F to -4, 4, -3 or 3; D_052F is cleared on the way out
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
; display list interrupt: points VDSLST's low byte at $0D for the next handler, sets playfield colours 0-2 from
; D_0501-D_0503 after WSYNC, the character base to $2000, players 2 and 3 from D_0692 and 8 to its right;
; probably func_A77C stores A ($A7) as the vector's high byte and returns from the interrupt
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
