main:
    addi x10, x0, 5     
    jal x1, ntri          
end:
    j end                 

ntri:
    addi sp, sp, -8      
    sw x1, 0(sp)           
    sw x10, 4(sp)         
    li x11, 1

    blt x11, x10, else    
    addi x10, x0, 1       
    addi sp, sp, 8
    jalr x0, 0(x1)

else:
    addi x10, x10, -1     
    jal x1, ntri             

    addi x6, x10, 0       
    lw  x10, 4(sp)          
    lw x1, 0(sp)           
    addi sp, sp, 8

    add x10, x10, x6      
    jalr x0, 0(x1)