# Lab 9 - Control Path for a Single-Cycle RISC-V Processor

Board: Basys 3 (xc7a35tcpg236-1). Tool: Vivado.

## Folder contents

- Lab9_Manual_Pages_107-109.pdf : the lab manual pages
- task2/ : MainControl.v, ALUControl.v, ControlPath_tb.v (simulation)
- task3/ : top_control_path.v, MainControl.v, ALUControl.v, leds.v, switches.v, debouncer.v, basys3_control.xdc (FPGA)
- reference_lab6/ : Lab 6 ALU files, used only to copy the ALUControl codes. Do NOT add these to a Vivado project.
- vivado_scripts/ : optional Tcl scripts that rebuild each Vivado project automatically
- report_notes.md : truth tables, waveform comments and FSM description for the report

leds.v, switches.v and debouncer.v are the Lab 5 files, reused as the manual requires.

## Task 2 - simulation

Option A (script): open Vivado, Tools > Run Tcl Script, choose vivado_scripts/create_task2_project.tcl. Then Run Simulation > Run Behavioral Simulation and click Zoom Fit on the waveform.

Option B (manual): create an RTL project, add task2/MainControl.v and task2/ALUControl.v as design sources, add task2/ControlPath_tb.v as a simulation source, set ControlPath_tb as the simulation top, and run Behavioral Simulation.

Pass condition: the errors signal stays 0 for the whole run.

## Task 3 - FPGA

Option A (script): Tools > Run Tcl Script, choose vivado_scripts/create_task3_project.tcl.

Option B (manual): create an RTL project for the Basys 3, add the six .v files from task3/ as design sources and basys3_control.xdc as the constraints file. Set top_control_path as the top module. Do not add any Lab 6 files.

Then:
1. RTL Analysis > Open Elaborated Design > Schematic (screenshot for the report)
2. Generate Bitstream (this runs synthesis and implementation first)
3. Open Hardware Manager > Open Target > Auto Connect > Program Device

## Using the board

Press BTNC once to reset. With all switches down, only LD9 lights.

Switches: SW0-SW6 opcode, SW7-SW9 funct3, SW15 funct7 bit 5 (1 only for SUB). Keep SW10-SW14 down.
LEDs: LD0 RegWrite, LD1 ALUSrc, LD2 MemRead, LD3 MemWrite, LD4 MemtoReg, LD5 Branch, LD6-LD7 ALUOp, LD8-LD11 ALUControl.

| Instruction | Switches up | LEDs on |
|---|---|---|
| ADD | 0,1,4,5 | 0,7,9 |
| SUB | 0,1,4,5,15 | 0,7,9,10 |
| SLL | 0,1,4,5,7 | 0,7,10 |
| SRL | 0,1,4,5,7,9 | 0,7,8,10 |
| AND | 0,1,4,5,7,8,9 | 0,7 |
| OR | 0,1,4,5,8,9 | 0,7,8 |
| XOR | 0,1,4,5,9 | 0,7,8,9 |
| ADDI | 0,1,4 | 0,1,9 |
| LB | 0,1 | 0,1,2,4,9 |
| LH | 0,1,7 | 0,1,2,4,9 |
| LW | 0,1,8 | 0,1,2,4,9 |
| SB | 0,1,5 | 1,3,9 |
| SH | 0,1,5,7 | 1,3,9 |
| SW | 0,1,5,8 | 1,3,9 |
| BEQ | 0,1,5,6 | 5,6,9,10 |

## Common errors

- "module not found" or "module redefined": a file is missing or added twice. Task 3 needs exactly the six design files listed above.
- "module alu_1bit not found": ALU.v from reference_lab6 was added by mistake. Remove it.
- Pin or port errors: make sure the xdc file is added and top_control_path is the top module.
