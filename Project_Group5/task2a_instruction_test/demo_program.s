    addi x1, x0, 5        # x1 = 5
    addi x2, x0, -3       # x2 = -3 (negative immediate)
    andi x3, x1, 6        # x3 = 5 & 6 = 4
    andi x4, x2, 255      # x4 = 0xFFFFFFFD & 0xFF = 253
    blt  x2, x1, L1       # -3 < 5 : TAKEN
    addi x5, x0, 99       # skipped
L1: blt  x1, x2, L2       # 5 < -3 : NOT taken (signed compare)
    addi x6, x0, 1        # executed, x6 = 1
L2: blt  x1, x1, L3       # 5 < 5  : NOT taken
    addi x7, x0, 2        # executed, x7 = 2
L3: addi x8, x0, 64       # stack pointer = 64
    addi x8, x8, -4       # push: sp -= 4
    sw   x3, 0(x8)        # store x3 on stack
    lw   x9, 0(x8)        # pop value into x9
    addi x8, x8, 4        # sp += 4
    blt  x2, x0, L4       # -3 < 0 : TAKEN
    addi x10, x0, 99      # skipped
L4: blt  x0, x2, L5       # 0 < -3 : NOT taken
    addi x11, x0, 7       # executed, x11 = 7
L5: ori  x12, x1, 8        # x12 = 5 | 8 = 13
halt:
    beq  x0, x0, halt
