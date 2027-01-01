
main:
    addi x07 , x00 , 5 
    addi x08 , x00 , 0 
    addi x07 , x08 , 32  
    li x10 , 5     

    add x09 , x07 , x08 
    sub x11 , x09 , x10  
    sub x12, x07,x11
    sub x13 , x08 , x07
    add x14 , x12 , x13
    add x15 , x14 , x11   
    add x16 , x11 , x15
    add x15 , x09 , x16
end:
    j end

    
