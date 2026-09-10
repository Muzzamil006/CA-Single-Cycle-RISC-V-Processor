main:
    # initialize array at 0x200 with some values
    li x6, 0x200        # base address
    li x5, 10
    sw x5, 0(x6)        # v[0] = 10
    li x5, 20
    sw x5, 4(x6)        # v[1] = 20
    li x5, 30
    sw x5, 8(x6)        # v[2] = 30
    li x5, 40
    sw x5, 12(x6)       # v[3] = 40

    li x11, 2           # k = 2
    li x10, 0x200       # base address of array
    jal x1, swap        # call swap
    j exit

swap:
    slli x11, x11, 2    # k = k * 4
    add x6, x10, x11    # x6 = address of v[k]
    lw x5, 0(x6)        # x5 = v[k]
    lw x7, 4(x6)        # x7 = v[k+1]
    sw x7, 0(x6)        # v[k] = v[k+1]
    sw x5, 4(x6)        # v[k+1] = v[k]

    jalr x0, 0(x1)

exit:
    j exit