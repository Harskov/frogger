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
