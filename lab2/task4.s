main:
    li x5,5 #a=5
    li x6, 5 #b=5
    li x7 ,0 #i=0
    li x10, 0x200

loop1:
    li x29 ,0 #j=0
loop2:
    slli x16,x29,4
    add x17 , x10 , x16
    add  x15 , x7 , x29
    sw x15 , 0(x17)
    addi x29 , x29 ,1
    bne x29 ,x6 , loop2
    addi x7 , x7 ,1
    bne x7 , x5 , loop1
end:
    j end