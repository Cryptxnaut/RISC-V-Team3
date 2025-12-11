.text
.globl main
.equ DELAY_COUNT, 500

# run F1 sequence forever
main:
main_loop:
    jal   ra, f1_sequence      # run one full sequence
    jal   zero, main_loop      # jump back, no link (infinite loop)

# f1_sequence:
#   S1..S8 : light up more LEDs each time
#   then turn all off once, then return
#
# Algorithm used to generate pattern:
#   next = (current * 2) + 1
#   starting from 0x01, stopping at 0xFF

f1_sequence:
    addi  a0,  zero, 1         # a0 = 0b00000001 (S1)
    addi  t1,  zero, 0xFF      # t1 = 0b11111111, stop value

seq_loop:
    jal   ra, delay            # show current pattern for a while

    beq   a0,  t1, seq_done    # if a0 == 0xFF, finished going up

    add   t0,  a0,  a0         # t0 = 2 * a0
    addi  a0,  t0,  1          # a0 = 2*a0 + 1  (e.g. 1→3→7→15→...→255)
    jal   zero, seq_loop       # continue sequence

seq_done:
    addi  a0,  zero, 0         # all lights off (S0)
    jal   ra, delay            # keep them off for one delay


    # random_delay = (t2 & 0x3F) + 50   (range 50–113 cycles)
    addi  t0, t2, 0            # t0 = previous countdown (changes each run)
    andi  t0, t0, 0x3F         # keep lowest 6 bits (0–63)
    addi  t0, t0, 50           # guarantee minimum 50-cycle delay

rand_delay_loop:
    addi  t0, t0, -1
    bne   t0, zero, rand_delay_loop

    jalr  zero, 0(ra)          # return to main


# Standard fixed delay routine
delay:
    addi  t2,  zero, DELAY_COUNT

delay_loop:
    addi  t2,  t2,  -1
    bne   t2,  zero, delay_loop
    jalr  zero, 0(ra)          # return
