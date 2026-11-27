set root [file normalize [file join [file dirname [info script]] ..]]
create_project proj_task1_fsm [file join $root vivado_task1_fsm] -part xc7a35tcpg236-1 -force
set d [file join $root design]
set f [file join $root task1_fsm_demo]
add_files [glob [file join $d *.v]]
add_files [file join $d fsm_program.mem]
add_files [file join $f top_fpga.v]
add_files -fileset constrs_1 [file join $f basys3_fsm.xdc]
add_files -fileset sim_1 [list [file join $f TopLevelProcessor_tb.v] [file join $f fsm_program_sim.mem]]
set_property top top_fpga [current_fileset]
set_property top TopLevelProcessor_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
