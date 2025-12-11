.text
.globl main

# Simple BNE loop test - count from 0 to 10
main:
    ADDI a0, zero, 0      # a0 = counter = 0
    ADDI a1, zero, 10     # a1 = limit = 10

loop:
    ADDI a0, a0, 1        # increment counter
    BNE a0, a1, loop      # if a0 != 10, continue loop

done:
    # a0 should be 10
    BNE a0, zero, done    # infinite loop
