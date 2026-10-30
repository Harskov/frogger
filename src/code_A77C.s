; last step of a display list interrupt handler: A becomes the high byte of the next vector, then the saved A is restored
func_A77C:
        sta     VDSLST+1
        pla
        rti
