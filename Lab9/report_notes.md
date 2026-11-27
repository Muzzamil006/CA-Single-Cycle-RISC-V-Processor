# Lab 9 report notes

## Task 1 - Main control unit truth table

| Instruction(s) | opcode | RegWrite | ALUSrc | MemRead | MemWrite | MemtoReg | Branch | ALUOp |
|---|---|---|---|---|---|---|---|---|
| ADD, SUB, SLL, SRL, AND, OR, XOR | 0110011 | 1 | 0 | 0 | 0 | 0 | 0 | 10 |
| ADDI | 0010011 | 1 | 1 | 0 | 0 | 0 | 0 | 00 |
| LW, LH, LB | 0000011 | 1 | 1 | 1 | 0 | 1 | 0 | 00 |
| SW, SH, SB | 0100011 | 0 | 1 | 0 | 1 | X | 0 | 00 |
| BEQ | 1100011 | 0 | 0 | 0 | 0 | X | 1 | 01 |

Comments: The main control unit looks only at the opcode (a 7-bit code that tells which family an instruction belongs to) and sets the control signals for the rest of the processor. Instructions in the same family share one row because the family alone decides these signals.

- R-type: both inputs come from registers, so ALUSrc is 0. The result is saved to a register, so RegWrite is 1. Memory and branch signals are 0. ALUOp is 10, meaning the ALU control must check funct3 and funct7.
- ADDI: adds a constant (immediate) to a register, so ALUSrc is 1 and RegWrite is 1. ALUOp is 00, meaning add.
- Loads: MemRead is 1 to read memory. MemtoReg is 1 so the register receives the memory value instead of the ALU result. RegWrite is 1 to save it. ALUSrc is 1 and ALUOp is 00 because the ALU adds a register and an offset to get the address.
- Stores: MemWrite is 1 and RegWrite is 0. ALUSrc is 1 and ALUOp is 00 for the same address calculation. MemtoReg is X because it only matters when a register is written.
- BEQ: Branch is 1 and ALUSrc is 0 because two registers are compared. ALUOp is 01 so the ALU subtracts. MemtoReg is X for the same reason as stores.

An X (don't care) means the value has no effect for that instruction. In the Verilog these are set to 0 as a safe default.

## Task 1 - ALU control unit truth table

| Instruction(s) | ALUOp | funct7 | funct3 | ALUControl | Operation |
|---|---|---|---|---|---|
| LW, LH, LB, SW, SH, SB, ADDI | 00 | X | X | 0010 | ADD |
| BEQ | 01 | X | X | 0110 | SUB |
| ADD | 10 | 0000000 | 000 | 0010 | ADD |
| SUB | 10 | 0100000 | 000 | 0110 | SUB |
| SLL | 10 | 0000000 | 001 | 0100 | Shift left |
| SRL | 10 | 0000000 | 101 | 0101 | Shift right |
| AND | 10 | 0000000 | 111 | 0000 | AND |
| OR | 10 | 0000000 | 110 | 0001 | OR |
| XOR | 10 | 0000000 | 100 | 0011 | XOR |

Comments: The ALU control unit combines ALUOp (a 2-bit hint from the main control) with funct3 and funct7 (extra bits that separate instructions of the same family) to produce ALUControl, a 4-bit code that tells the ALU which operation to perform. The codes match the ALU from Lab 6.

- ALUOp 00 (loads, stores, ADDI): ALUControl is 0010 (add). funct3 and funct7 are X because they do not change the ALU operation. For loads and stores, funct3 only selects the data size, which matters in the memory, not the ALU.
- ALUOp 01 (BEQ): ALUControl is 0110 (subtract). A zero result means the two registers are equal.
- ALUOp 10 (R-type): funct3 selects the operation. 000 is ADD or SUB, decided by funct7 (0000000 gives ADD, 0100000 gives SUB, only bit 5 differs). 001 gives SLL, 101 gives SRL, 111 gives AND, 110 gives OR, 100 gives XOR.
- ALUOp 11 is never produced by the main control, so it is not in the table. In the Verilog it defaults to ADD.

## Task 2 - Waveform comments

Overall: The testbench applies all 15 instructions one at a time by setting opcode (the instruction type) and funct3/funct7 (extra bits that tell instructions of the same type apart). The control unit then sets its outputs to tell the processor what to do. errors stays at 0, so every output matched the expected value. Each instruction lasts 10 ns. The opcode is shown in hex: 33 = 0110011, 13 = 0010011, 03 = 0000011, 23 = 0100011, 63 = 1100011.

- 0-10 ns, idle: all inputs are 0, so all control signals are off.
- 10-80 ns, R-type (opcode 33): RegWrite is high, ALUSrc is low, ALUOp = 2. ALUControl changes per instruction: 2 for ADD, 6 for SUB, 4 for SLL, 5 for SRL, 0 for AND, 1 for OR, 3 for XOR. funct7 changes only for SUB.
- 80-90 ns, ADDI (opcode 13): ALUSrc goes high because the ALU adds a constant. ALUOp = 0, so ALUControl = 2.
- 90-120 ns, LW/LH/LB (opcode 03): MemRead and MemtoReg go high. RegWrite and ALUSrc stay high. ALUControl stays 2 because the ALU adds a register and an offset to find the address.
- 120-150 ns, SW/SH/SB (opcode 23): MemWrite goes high and RegWrite drops to 0. ALUSrc stays high and ALUControl stays 2. MemtoReg is a don't care, set to 0.
- 150-160 ns, BEQ (opcode 63): Branch goes high. ALUOp = 1, so ALUControl = 6: the ALU subtracts the two registers, and a zero result means they are equal. Everything else is low.

Conclusion: each signal changes only when it should, and ALUControl picks the right operation every time, so the modules match the Task 1 truth tables.

## Why the opcode values mean what they mean

The opcode is a fixed 7-bit code defined by the RISC-V specification. The bottom 2 bits are always 11 for normal 32-bit instructions, and the upper 5 bits select the family: 01100 R-type, 00100 ADDI, 00000 loads, 01000 stores, 11000 branches.

## Task 3 - FSM description

A finite-state machine (FSM) is a circuit that is always in exactly one of a fixed set of states and moves between them on each clock edge. In this design the FSM is inside the top-level module and has two states. Its job is to read the switch positions and update the LEDs with the control signals produced by the Main Control and ALU Control modules.

- READ: the FSM captures the switch values into internal registers. SW0 to SW6 become the opcode, SW7 to SW9 become funct3, and SW10 to SW15 become the upper bits of funct7. It then moves to UPDATE.
- UPDATE: the Main Control and ALU Control modules have produced their outputs from the captured values. The FSM loads these outputs (RegWrite, ALUSrc, MemRead, MemWrite, MemtoReg, Branch, ALUOp and ALUControl) into the LED register, so they appear on LD0 to LD11. It then returns to READ.

| Current state | Condition | Next state | Action |
|---|---|---|---|
| READ | always | UPDATE | latch switch inputs |
| UPDATE | always | READ | write control signals to LEDs |
| any state | reset button pressed | READ | clear registers and LEDs |

State diagram: two circles, READ and UPDATE. READ goes to UPDATE on every clock edge and UPDATE goes back to READ. The reset button (BTNC) forces the machine to READ from either state.

Verification: because the FSM repeats continuously on the fast clock, the LEDs follow the switches almost instantly. Setting the switches for an instruction and reading the LED pattern checks the hardware against the Task 1 truth tables and the Task 2 simulation.

Notes: the reset button, switch interface and LED interface are the Lab 5 modules reused as required. funct7 bit 6 is not wired to a switch because the board has only 16 switches and that bit is 0 for all supported instructions.
