main:
    li x6, 0x200
    li x5, 'h'
    sb x5, 0(x6)        # y[0] = 'h'
    li x5, 'i'
    sb x5, 1(x6)        # y[1] = 'i'
    sb x0, 2(x6)        # y[2] = '\0' (null byte)

    li x10, 0x300       # x[] destination address
    li x11, 0x200       # y[] source address
    jal x1, strcpy
    j exit

strcpy:
    addi sp, sp, -4     # 4 bytes for 32-bit
    sw x19, 0(sp)       # save x19

    addi x19, x0, 0     # i = 0

loop:
    add x5, x11, x19    # x5 = address of y[i]
    lb x6, 0(x5)        # x6 = y[i]

    add x7, x10, x19    # x7 = address of x[i]
    sb x6, 0(x7)        # x[i] = y[i]

    beq x6, x0, exit    # if y[i] == 0 stop

    addi x19, x19, 1    # i = i + 1
    j loop

exit:
    lw x19, 0(sp)       # restore