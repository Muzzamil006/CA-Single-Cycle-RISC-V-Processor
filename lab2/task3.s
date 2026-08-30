main:
    li x10, 0x200
    li x22,0
    li x9 , 10
loop1:
    slli x11 , x22 , 2
    add x12 , x10 , x11
    sw x22 , 0(x12)
    addi x22,x22,1
    bne x22,x9, loop1

    li x23,0 #sum=x23
    li x14,0

loop2:
    slli x11 , x14 , 2
    add x15 ,x11, x10  #x15 = current address
    lw x25, 0(x15) 
    add x23 , x23 , x25
    addi x14, x14 , 1
    bne x14 , x22 , loop2
end:
    j end