.text
.globl main

main:
    LI      t0, 0           # t0 = counter
    LI      t1, 200         # t1 = max value (0xC8)
    
loop:
    ADDI    t0, t0, 1       # increment counter
    BNE     t0, t1, loop    # loop while t0 != 200
    
    # When we get here, t0 should equal 200
    ADDI    a0, t0, 0       # a0 = t0 (should be 200)
    
wait:
    BNE     a0, zero, wait  # loop forever
