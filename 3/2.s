addi x10, x0, 10        # g = 10
addi x11, x0, 5         # h = 5
addi x12, x0, 3         # i = 3
addi x13, x0, 2         # j = 2

addi sp, sp, -12        # 3 registers × 4 bytes = 12
sw x18, 8(sp)           # save x18 onto stack
sw x19, 4(sp)           # save x19 onto stack
sw x20, 0(sp)           # save x20 onto stack

jal x1, leaf_example    # call leaf_example

lw x20, 0(sp)           # restore x20
lw x19, 4(sp)           # restore x19
lw x18, 8(sp)           # restore x18
addi sp, sp, 12         # give stack space back
j exit
leaf_example:
    add x18, x10, x11   # x18 = g + h
    add x19, x12, x13   # x19 = i + j
    sub x20, x18, x19   # x20 = (g + h) - (i + j)

    addi x10, x20, 0    # copy result into x10

    jalr x0, 0(x1)
exit:
    j exit 