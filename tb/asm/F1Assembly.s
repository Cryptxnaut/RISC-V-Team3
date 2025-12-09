    addi a0, zero, 1      # start with LED 0 on
    addi t0, zero, 8      # number of LEDs
    addi t1, zero, 0      # delay counter

loop:
    # ---- small delay ----
delay:
    addi t1, t1, 1
    bne  t1, t0, delay
    addi t1, zero, 0      # reset delay counter

    # ---- display next LED ----
    slli a0, a0, 1        # shift left (move the light)
    andi a0, a0, 0xFF     # keep a0 to 8 bits for VBuddy

    beq  a0, zero, reset  # if shifted out, restart at 1

    jal  zero, loop       # continue

reset:
    addi a0, zero, 1
    jal  zero, loop
