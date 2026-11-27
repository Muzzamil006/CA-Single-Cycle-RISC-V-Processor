    addi x1, x0, 5
    addi x2, x0, 3
    add  x3, x1, x2
    sub  x4, x1, x2
    and  x5, x1, x2
    or   x6, x1, x2
    xor  x7, x1, x2
    sll  x8, x1, x2
    srl  x9, x8, x2
    sw   x3, 16(x0)
    sw   x8, 20(x0)
    lw   x10, 16(x0)
    lw   x11, 20(x0)
    beq  x10, x3, taken
    addi x12, x0, 99
taken:
    beq  x1, x2, skip
    addi x13, x0, 1
skip:
    sw   x3, 512(x0)
halt:
    beq  x0, x0, halt
