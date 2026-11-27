set root [file normalize [file join [file dirname [info script]] ..]]
create_project lab11_task2_sim [file join $root vivado_task2_sim] -part xc7a35tcpg236-1 -force
set d [file join $root task2 design]
add_files [glob [file join $d *.v]]
add_files -fileset sim_1 [list [file join $root task2 sim TopLevelProcessor_tb.v] [file join $root task2 sim fsm_program_sim.mem]]
set_property top TopLevelProcessor_tb [get_filesets sim_1]
set_property top TopLevelProcessor [current_fileset]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
