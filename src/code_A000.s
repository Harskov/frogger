; Clear POKEY, GTIA, ANTIC and the zero page, then copy the blocks the table at D_A066 lists
; (source words, then destination words at +6, lengths at +$22) until a zero length.
; Entry 0's source is never stepped, so it fills; entries past 2 read on from the last source.
CartridgeStart:
        lda     #$00
        tax
@L_A003:
        sta     AUDF1,x
        sta     HPOSP0,x
        sta     DMACTL,x
        sta     D_0000,x
        inx
        bne     @L_A003
        ldx     #$FF
        stx     D_0016
@L_A015:
        inc     D_0016
        lda     D_0016
        asl     a
        tax
        cmp     #$06
        bcs     @L_A029
        lda     D_A066,x
        sta     D_0010
        lda     D_A066+1,x
        sta     D_0011
@L_A029:
        lda     D_A066+6,x
        sta     D_0014
        lda     D_A066+7,x
        sta     D_0015
        lda     D_A066+$22,x
        sta     D_0012
        lda     D_A066+$23,x
        sta     D_0013
        ora     D_0012
        beq     func_A0A6
        ldy     #$00
@L_A043:
        lda     (D_0010),y
        sta     (D_0014),y
        cpx     #$00
        beq     @L_A051
        inc     D_0010
        bne     @L_A051
        inc     D_0011
@L_A051:
        inc     D_0014
        bne     @L_A057
        inc     D_0015
@L_A057:
        lda     D_0012
        bne     @L_A061
        lda     D_0013
        beq     @L_A015
        dec     D_0013
@L_A061:
        dec     D_0012
        jmp     @L_A043
