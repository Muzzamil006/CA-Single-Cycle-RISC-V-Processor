# FSM program (from Lab 10): wait for a non-zero switch value, show it on the LEDs and count down to 0
# (one step per second), then go back to waiting. Reset (BTNC) restarts the program.
# LED address = 512 (0x200), switch address = 768 (0x300), 10 MHz clock.
# The processor has no jal/jalr, so a "call" puts the return address in x1 and jumps with beq x0,x0.
start0:
        addi x2, x0, 512        # stack pointer
        addi x18, x0, 512       # LED address
        addi x19, x0, 768       # switch address
        sw   x0, 0(x18)         # LEDs = 0
wait:   lw   x5, 0(x19)         # read switches
        beq  x5, x0, wait       # zero -> keep waiting (input-waiting state)
        addi x10, x5, 0         # argument = captured switch value
        addi x1, x0, 36         # return address = main_ret
        beq  x0, x0, countdown  # call countdown(x10)
main_ret:
        beq  x0, x0, wait       # finished -> back to input-waiting state
countdown:
        addi x2, x2, -16        # push: make room on the stack
        sw   x1, 12(x2)         # save return address
        sw   x8, 8(x2)          # save x8
        sw   x9, 4(x2)          # save x9
        addi x8, x10, 0         # x8 = counter
        addi x9, x0, 512        # x9 = LED address
cd_loop:
        sw   x8, 0(x9)          # LEDs = current counter value
        addi x1, x0, 76         # return address for the delay routine
        beq  x0, x0, delay      # call delay (about 1 second)
after_delay:
        beq  x8, x0, cd_done    # counter reached 0 -> finish
        addi x8, x8, -1         # counter--
        beq  x0, x0, cd_loop
cd_done:
        lw   x9, 4(x2)          # pop: restore x9
        lw   x8, 8(x2)          # restore x8
        lw   x1, 12(x2)         # restore return address
        addi x2, x2, 16         # free the stack space
        addi x5, x0, 36
        beq  x1, x5, main_ret   # return to the caller
        beq  x0, x0, start0 # safety: restart
delay:
        addi x5, x0, 813
        addi x6, x0, 12
        sll  x5, x5, x6         # 813 << 12 = delay count
dloop:  addi x5, x5, -1
        beq  x5, x0, d_end
        beq  x0, x0, dloop
d_end:  addi x6, x0, 76
        beq  x1, x6, after_delay  # return to the caller
        beq  x0, x0, start0       # safety: restart
