main:
    addi sp, sp, -20       

    li x5, 5
    sw x5, 0(sp)              

    li x5, 2
    sw x5, 4(sp)             

    li x5, 8
    sw x5, 8(sp)          

    li x5, 1
    sw x5, 12(sp)          

    li x5, 9
    sw x5, 16(sp)       

    addi x10, sp, 0       
    li x11, 5               

    jal x1, bubble

    lw x20, 0(x10)
    lw x21, 4(x10)
    lw x22, 8(x10)
    lw x23, 12(x10)
    lw x24, 16(x10)

    j end

bubble:
    beq x10, x0, done       
    beq x11, x0, done     

    li x5, 0              
outer:
    bge x5, x11, done       
    addi x6, x5, 0          
inner:
    bge x6, x11, next_i     

    slli x7, x5, 2           
    add x7, x10, x7           
    lw x28, 0(x7)               

    slli x29, x6, 2           
    add x29, x10, x29          
    lw x30, 0(x29)           

    bge x28, x30, no_swap  

    sw x30, 0(x7)             
    sw x28, 0(x29)            

no_swap:
    addi x6, x6, 1           
    j inner

next_i:
    addi x5, x5, 1          
    j outer

done:
    jalr x0, 0(x1)               

end:
    j end