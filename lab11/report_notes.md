# Lab 11 report notes

## Task 1 - modules

| Module | What it does |
|---|---|
| ProgramCounter | Register holding the address of the current instruction (PC). On every rising clock edge it loads pc_next, or 0 if reset is high. |
| pcAdder | PC + 4, the address of the next instruction (each instruction is 4 bytes). |
| branchAdder | PC + (imm shifted left by 1), the branch target. |
| mux2 | Picks pc_plus4 when PCSrc = 0 and branch_target when PCSrc = 1. Also reused for the ALUSrc and MemtoReg selection. |
| immGen | Pulls the constant (immediate) out of the instruction and sign-extends it (copies the top bit so negative numbers stay negative) to 32 bits. |

## Immediate formats used by immGen

| Type | Opcodes | Immediate built from | Note |
|---|---|---|---|
| I | 0010011 (addi), 0000011 (lw) | inst[31:20] | sign-extended |
| S | 0100011 (sw) | inst[31:25], inst[11:7] | sign-extended |
| B | 1100011 (beq) | inst[31], inst[7], inst[30:25], inst[11:8] | This is imm[12:1] (bit 0 is always 0 in RISC-V). It is sign-extended and branchAdder shifts it left by 1, as the manual's diagram shows. |

Example: beq x5,x0,wait_input is 0xfe028ee3. immGen outputs 0xFFFFFFFE (-2), branchAdder shifts it to -4, so the target is PC - 4.

## Task 1 - waveform comments

- While PCSrc = 0, pc goes 0, 4, 8, 12: the PC increases by 4 each clock edge.
- With PCSrc = 1 and the beq above, pc goes from 12 to 8 (a backward branch of -4). With 0x00000463 it goes from 8 to 16 (a forward branch of +8).
- immGen checks cover positive and negative I, S and B immediates (for example 512, -16, 12, -4, -2, +4, -56, 2047, -2048). errors stays 0 for the whole run.

## Task 2 - control signals for the instructions in the program

| Instruction | RegWrite | ALUSrc | MemRead | MemWrite | MemtoReg | Branch | ALUOp | ALU operation |
|---|---|---|---|---|---|---|---|---|
| addi | 1 | 1 | 0 | 0 | 0 | 0 | 00 | add |
| sll | 1 | 0 | 0 | 0 | 0 | 0 | 10 | shift left |
| lw | 1 | 1 | 1 | 0 | 1 | 0 | 00 | add (address) |
| sw | 0 | 1 | 0 | 1 | 0 | 0 | 00 | add (address) |
| beq | 0 | 0 | 0 | 0 | 0 | 1 | 01 | subtract (Zero flag = equal) |

PCSrc = Branch AND Zero.

## Task 2 - memory map (byte addresses)

| Range | Device | Access |
|---|---|---|
| 0 - 511 | Data memory (stack lives just below 512) | lw / sw |
| 512 (0x200) | LEDs | sw only |
| 768 (0x300) | Switches | lw only |

## Task 2 - datapath check (item d)

- Instruction bits [6:0] go to MainControl; [14:12] and [31:25] go to ALUControl.
- Instruction bits [19:15], [24:20], [11:7] are rs1, rs2, rd of the register file.
- ALU input A is always ReadData1. ALU input B is ReadData2 or the immediate, chosen by ALUSrc.
- ALU result is the data memory / I/O address. Store data is ReadData2.
- Register write data is the ALU result or the memory read data, chosen by MemtoReg.
- Next PC is PC + 4 or the branch target, chosen by Branch AND Zero.

## Getting the deliverables from Vivado

- Schematic: Flow Navigator > RTL Analysis > Open Elaborated Design > Schematic. Open TopLevelProcessor (by setting it as top temporarily, or expanding the cpu block under top_fpga) and take a screenshot.
- Utilization report: after implementation, Reports > Report Utilization (or the file written by run_reports.tcl).
- Timing report: Reports > Timing > Report Timing Summary. The worst setup slack (WNS) must be positive at the 10 MHz clock (100 ns period). The critical path is expected to run through the register file, the ripple-carry ALU, the Zero flag and back into the PC.
- Because I could not run Vivado here, the numbers in these reports are yours to collect; the design was only checked with a simulator.
