set root [file normalize [file join [file dirname [info script]] ..]]
set out [file join $root reports]
file mkdir $out
launch_runs synth_1 -jobs 4
wait_on_run synth_1
launch_runs impl_1 -jobs 4
wait_on_run impl_1
open_run impl_1
report_utilization -file [file join $out utilization.txt]
report_timing_summary -file [file join $out timing_summary.txt]
