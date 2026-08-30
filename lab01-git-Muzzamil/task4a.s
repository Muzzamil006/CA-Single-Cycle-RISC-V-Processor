main:
    li x10, 0x78786464
    li x11, 0xA8A81919
    li x28, 0x100
    sw x10, 0(x28)
    li x29, 0x1F0
    sw x11, 0(x29)
    lhu x12, 0(x28)
    lh x13, 0(x29)
    lb x14, 0(x29)
end:
    j end