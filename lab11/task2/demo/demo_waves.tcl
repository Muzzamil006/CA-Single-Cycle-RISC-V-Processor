set tb /DemoProcessor_tb
add_wave -name clk $tb/clk
add_wave -name pc -radix hex $tb/pc
add_wave -name instruction -radix hex $tb/instruction
add_wave -name inst_type -radix ascii $tb/inst_type
add_wave -name opcode -radix bin $tb/opcode
add_wave -name rd -radix unsigned $tb/rd
add_wave -name funct3 -radix bin $tb/funct3
add_wave -name rs1 -radix unsigned $tb/rs1
add_wave -name rs2 -radix unsigned $tb/rs2
add_wave -name funct7 -radix bin $tb/funct7
add_wave -name imm -radix signed $tb/imm
add_wave -name reg_write $tb/reg_write
add_wave -name alu_src $tb/alu_src
add_wave -name mem_read $tb/mem_read
add_wave -name mem_write $tb/mem_write
add_wave -name mem_to_reg $tb/mem_to_reg
add_wave -name branch $tb/branch
add_wave -name alu_control -radix bin $tb/alu_control
add_wave -name read_data1 -radix unsigned $tb/read_data1
add_wave -name read_data2 -radix unsigned $tb/read_data2
add_wave -name alu_result -radix unsigned $tb/alu_result
add_wave -name write_back -radix unsigned $tb/write_back
add_wave -name leds -radix unsigned $tb/leds
add_wave -name errors $tb/errors
add_wave -name done $tb/done
