set root [file normalize [file join [file dirname [info script]] ..]]
create_project proj_task2b_stack [file join $root vivado_task2b_stack] -part xc7a35tcpg236-1 -force
set d [file join $root design]
set f [file join $root task2b_stack_demo]
add_files [glob [file join $d *.v]]
add_files [list [file join $f top_fpga_stack_demo.v] [file join $f stack_demo.mem]]
add_files -fileset constrs_1 [file join $f basys3_stack_demo.xdc]
add_files -fileset sim_1 [list [file join $f stack_demo_tb.v] [file join $f stack_demo_sim.mem]]
set_property top top_fpga_stack_demo [current_fileset]
set_property top stack_demo_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
