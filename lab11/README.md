# Lab 11 - Single-Cycle RISC-V Processor

Board: Basys 3 (xc7a35tcpg236-1). Tool: Vivado.

## Folder contents

- task1/ : ProgramCounter.v, pcAdder.v, branchAdder.v, mux2.v, immGen.v and pc_datapath_tb.v (Task 1 deliverables)
- task2/design/ : TopLevelProcessor.v plus every module it instantiates, and fsm_program.mem (the Lab 10 program)
- task2/sim/ : TopLevelProcessor_tb.v and fsm_program_sim.mem (same program with a tiny delay so simulation is fast)
- task2/fpga/ : top_fpga.v (clock divider + reset wrapper) and basys3_lab11.xdc
- vivado_scripts/ : optional Tcl scripts that rebuild each Vivado project
- report_notes.md : module table, control signal table, and how to collect the schematic, utilization and timing reports

Reused unchanged: ALU files and mux_result_32 (Lab 6), RegisterFile (Lab 7), DataMemory and AddressDecoder (Lab 8), MainControl and ALUControl (Lab 9), instructionMemory and fsm_program.mem (Lab 10, only a MEM_FILE parameter added), and leds, switches, debouncer, clock_divider (Lab 5).
MemorySystem.v is addressDecoderTop from Lab 8 with one change: the data memory index is address[8:2] because the processor produces byte addresses.

## Task 1 - simulation

Tools > Run Tcl Script > vivado_scripts/create_task1_project.tcl, then Run Behavioral Simulation and Zoom Fit.
Manual: add the five .v files as design sources and pc_datapath_tb.v as the simulation source, with pc_datapath_tb as the simulation top.
Pass condition: the errors signal stays 0.

## Task 2 - simulation

Tools > Run Tcl Script > vivado_scripts/create_task2_sim_project.tcl, then Run Behavioral Simulation. Set the runtime to about 10 us.
Manual: add all .v files in task2/design as design sources, TopLevelProcessor_tb.v and fsm_program_sim.mem as simulation sources, and set TopLevelProcessor_tb as the simulation top.
Pass condition: done goes to 1 and errors stays 0. Add leds, pc and instruction to the waveform; leds should go 3,2,1,0 and then 5,4,3,2,1,0.

If instructionMemory reports that it cannot open the .mem file, the .mem file was not added to the right source set. A warning about "Not enough words" is normal because the program is shorter than 256 bytes.

## FPGA

Tools > Run Tcl Script > vivado_scripts/create_fpga_project.tcl.
Manual: add all .v files in task2/design, fsm_program.mem and task2/fpga/top_fpga.v as design sources, basys3_lab11.xdc as constraints, and set top_fpga as the top module.

Then: Generate Bitstream, then Hardware Manager > Open Target > Auto Connect > Program Device.
For the report files, run vivado_scripts/run_reports.tcl after opening the project, or use Reports in the Vivado GUI.

## Using the board

Press BTNC to reset. The processor runs at 10 MHz (100 MHz clock divided by 10), which matches the delay constant 813 in fsm_program.mem: each countdown step lasts about one second.
Put any non-zero value on the switches. The LEDs show that value and count down to 0, one step per second, and the program then reads the switches again.
Switches SW0-SW15 are the input and LD0-LD15 are the output.
To use a 1 MHz clock instead, set HALF_PERIOD to 50 in top_fpga and change the delay constant in the program to 81, as noted in Lab 10.

## Demo program (R, I, load, store, branch)

task2/demo/ holds a short program that runs one of each instruction type, plus a testbench that splits every instruction into its fields.

- demo_program.s : the assembly listing
- demo_program.mem : the machine code (add as a simulation source)
- DemoProcessor_tb.v : testbench (simulation source, set as simulation top)
- demo_waves.tcl : optional, adds the useful signals to the waveform (type `source <path>/demo_waves.tcl` in the Tcl console after the simulation starts)

Run for about 300 ns. Pass condition: done = 1 and errors = 0. At the end x3 = 8, x8 = 40, x10 = 8, x11 = 40, x13 = 1, x12 = 0, data memory words 4 and 5 hold 8 and 40, and the LEDs show 8.
