# Lab 10 - FSM in RISC-V assembly (RV32I subset: add addi sub sll srl and or xor lw sw beq)
# LEDs     : 512 (0x200)   sw only
# Switches : 768 (0x300)   lw only
# DELAY_K  : 813 for a 10 MHz clock, 81 for a 1 MHz clock (about 1 s per step)

start:
    addi sp, x0, 512
    addi s2, x0, 512
    addi s3, x0, 768
    sw   x0, 0(s2)

wait_input:
    lw   t0, 0(s3)
    beq  t0, x0, wait_input
    addi a0, t0, 0
    addi ra, x0, 36
    beq  x0, x0, countdown
ret_main:
    beq  x0, x0, wait_input

countdown:
    addi sp, sp, -16
    sw   ra, 12(sp)
    sw   s0, 8(sp)
    sw   s1, 4(sp)
    addi s0, a0, 0
    addi s1, x0, 512

count_loop:
    sw   s0, 0(s1)
    addi ra, x0, 76
    beq  x0, x0, delay
ret_delay:
    beq  s0, x0, count_done
    addi s0, s0, -1
    beq  x0, x0, count_loop

count_done:
    lw   s1, 4(sp)
    lw   s0, 8(sp)
    lw   ra, 12(sp)
    addi sp, sp, 16
    addi t0, x0, 36
    beq  ra, t0, ret_main
    beq  x0, x0, start

delay:
    addi t0, x0, 813
    addi t1, x0, 12
    sll  t0, t0, t1
delay_loop:
    addi t0, t0, -1
    beq  t0, x0, delay_done
    beq  x0, x0, delay_loop
delay_done:
    addi t1, x0, 76
    beq  ra, t1, ret_delay
    beq  x0, x0, start
