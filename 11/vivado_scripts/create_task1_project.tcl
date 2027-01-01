set root [file normalize [file join [file dirname [info script]] ..]]
create_project lab11_task1 [file join $root vivado_task1] -part xc7a35tcpg236-1 -force
set t1 [file join $root task1]
add_files [list [file join $t1 ProgramCounter.v] [file join $t1 pcAdder.v] [file join $t1 branchAdder.v] [file join $t1 mux2.v] [file join $t1 immGen.v]]
add_files -fileset sim_1 [file join $t1 pc_datapath_tb.v]
set_property top pc_datapath_tb [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
