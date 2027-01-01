set root [file normalize [file join [file dirname [info script]] ..]]
create_project lab9_task2 [file join $root vivado_task2] -part xc7a35tcpg236-1 -force
add_files [list [file join $root task2 MainControl.v] [file join $root task2 ALUControl.v]]
add_files -fileset sim_1 [file join $root task2 ControlPath_tb.v]
set_property top ControlPath_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
