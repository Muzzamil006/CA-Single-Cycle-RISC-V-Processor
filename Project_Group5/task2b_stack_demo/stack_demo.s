# Sum 1+2+3+4+5 with a loop, push the result on the stack, pop it, mask it.
# LEDs show: 1, 3, 6, 10, 15 (running sum) -> 0 -> 15 (popped from stack) -> 5 (15 AND 5) -> 13 (5 OR 8) -> repeat
# New instructions used: addi, andi, ori, blt.   One step lasts about 1 second at 10 MHz.
    addi x8, x0, 256        # stack pointer (top of stack = byte address 256)
    addi x21, x0, 12
    addi x22, x0, 1220
    sll  x22, x22, x21      # x22 = 1220 << 12 = delay count (about 1 s)
start:
    addi x1, x0, 0          # sum = 0
    addi x2, x0, 1          # i = 1
    addi x3, x0, 6          # limit = 6
loop:
    add  x1, x1, x2         # sum += i
    sw   x1, 512(x0)        # show running sum on the LEDs
    add  x20, x22, x0
d1: addi x20, x20, -1       # delay
    blt  x0, x20, d1        # repeat while 0 < x20
    addi x2, x2, 1          # i++
    blt  x2, x3, loop       # loop while i < 6
    addi x8, x8, -4         # push: sp = sp - 4
    sw   x1, 0(x8)          # push: store sum (15) on the stack
    sw   x0, 512(x0)        # LEDs = 0 (so the next value is clearly from the stack)
    add  x20, x22, x0
d2: addi x20, x20, -1
    blt  x0, x20, d2
    lw   x4, 0(x8)          # pop: read 15 back from the stack
    addi x8, x8, 4          # pop: sp = sp + 4
    sw   x4, 512(x0)        # LEDs = 15
    add  x20, x22, x0
d3: addi x20, x20, -1
    blt  x0, x20, d3
    andi x5, x4, 5          # 15 AND 5 = 5
    sw   x5, 512(x0)        # LEDs = 5
    add  x20, x22, x0
d4: addi x20, x20, -1
    blt  x0, x20, d4
    ori  x6, x5, 8          # 5 OR 8 = 13
    sw   x6, 512(x0)        # LEDs = 13
    add  x20, x22, x0
d5: addi x20, x20, -1
    blt  x0, x20, d5
    beq  x0, x0, start      # run forever
