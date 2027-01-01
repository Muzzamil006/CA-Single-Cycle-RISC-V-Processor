main:
    li x10, 4             
    jal x1, fact            
    j end

fact:
    li x15, 1               
loop:
    bge x0, x10, jump      
    mul x15, x15, x10      
    addi x10, x10, -1      
    j loop

jump:
    addi x10, x15, 0       
    jalr x0, 0(x1)            

end:
    j end                  