set root [file normalize [file join [file dirname [info script]] ..]]
create_project lab9_task3 [file join $root vivado_task3] -part xc7a35tcpg236-1 -force
set t3 [file join $root task3]
add_files [list [file join $t3 top_control_path.v] [file join $t3 MainControl.v] [file join $t3 ALUControl.v] [file join $t3 leds.v] [file join $t3 switches.v] [file join $t3 debouncer.v]]
add_files -fileset constrs_1 [file join $t3 basys3_control.xdc]
set_property top top_control_path [current_fileset]
update_compile_order -fileset sources_1
