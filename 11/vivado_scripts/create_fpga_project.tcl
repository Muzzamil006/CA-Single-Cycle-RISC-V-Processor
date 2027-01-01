set root [file normalize [file join [file dirname [info script]] ..]]
create_project lab11_fpga [file join $root vivado_fpga] -part xc7a35tcpg236-1 -force
set d [file join $root task2 design]
set f [file join $root task2 fpga]
add_files [glob [file join $d *.v]]
add_files [file join $d fsm_program.mem]
add_files [file join $f top_fpga.v]
add_files -fileset constrs_1 [file join $f basys3_lab11.xdc]
set_property top top_fpga [current_fileset]
update_compile_order -fileset sources_1
