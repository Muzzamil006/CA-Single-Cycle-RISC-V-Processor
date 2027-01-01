set root [file normalize [file join [file dirname [info script]] ..]]
create_project proj_task2a_sim [file join $root vivado_task2a_sim] -part xc7a35tcpg236-1 -force
set d [file join $root design]
set t [file join $root task2a_instruction_test]
add_files [glob [file join $d *.v]]
add_files -fileset sim_1 [list [file join $t DemoProcessor_tb.v] [file join $t demo_program.mem]]
set_property top TopLevelProcessor [current_fileset]
set_property top DemoProcessor_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
