main:
    li x28, 0x100     
    li x29, 0x200     
    li x30, 0x300


    #a={1,2,3,4}
    li x5, 1
    sb x5, 0(x28)
    li x5, 2
    sb x5 ,1(x28)
    li x5 , 3
    sb x5, 2(x28)
    li x5 , 4
    sb x5 , 3(x28)

    #b[]={10,20,30,40}
    li x6, 10
    sh x6, 0(x29)
    li x6, 20
    sh x6 ,2(x29)
    li x6 , 30
    sh x6, 4(x29)
    li x6 , 40
    sh x6 , 6(x29)
    


    # for i = 0
    
    lb x5, 0(x28)
    lh x6, 0(x29)
    add x7, x5 ,x6
    sw x7, 0(x30)

    # for i=1 
    
    lb x5,1(x28)
    lh x6,2(x29)
    add x7,x5,x6
    sw x7, 4(x30)

    # for i=2
    lb x5,2(x28)
    lh x6,4(x29)
    add x7,x5,x6
    sw x7, 8(x30)

    # for i=3
    lb x5,3(x28)
    lh x6,6(x29)
    add x7,x5,x6
    sw x7, 12(x30)
end:
    j end

