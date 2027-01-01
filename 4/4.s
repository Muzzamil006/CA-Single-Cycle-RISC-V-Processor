main:
    li x10, 4             
    jal x1, sumSquares       
    j end                     

square:
    mul x10, x10, x10       
    jalr x0, 0(x1)            

sumSquares:
    addi sp, sp, -12        
    sw x1, 8(sp)               
    sw x10, 4(sp)             
    li x6, 0                   
    sw x6, 0(sp)              

    li x5, 1                

loop:
    lw x10, 4(sp)              
    bgt x5, x10, loop_done   

    addi x10, x5, 0            
    jal x1, square           

    lw x6, 0(sp)            
    add x6, x6, x10          
    sw x6, 0(sp)        

    addi x5, x5, 1           
    j loop

loop_done:
    lw x10, 0(sp)
    lw x1, 8(sp)             
    addi sp, sp, 12            
    jalr x0, 0(x1)                 

end:
    j end               