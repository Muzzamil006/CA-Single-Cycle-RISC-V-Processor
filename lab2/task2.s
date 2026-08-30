main:
    addi x20 , x0, 2 #x=2
    addi x21 , x0, 0 
    addi x22, x0 , 5 #b=5
    addi x23, x0 , 3 #c=3
    addi x28 , x0 , 2
    
    
    addi x5,x0,1 #case1
    addi x6,x0,2 #case 2
    addi x7,x0,3 #case3
    addi x29,x0,4 #case4

    beq x20,x5,case1
    beq x20,x6,case2
    beq x20,x7,case3
    beq x20,x29,case4
     
    

    

    case1: add  x21,x22,x23
    j end 
    case2: sub  x21,x22,x23 
    j end
    case3: mul x21, x22,x28 
    j end
    case4: div x21, x22,x28 
    j end
    

end:
    j end




