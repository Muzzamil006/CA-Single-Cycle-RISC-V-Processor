## Basys 3 constraints for top_fpga_stack_demo (Task 2b)

## Clock (100 MHz)
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 10.000 -name sys_clk -waveform {0.000 5.000} [get_ports clk]

## Reset button (center button, BTNC) -> pbin
set_property PACKAGE_PIN U18 [get_ports pbin]
set_property IOSTANDARD LVCMOS33 [get_ports pbin]

## LEDs LD0-LD15 -> physical_leds
set_property PACKAGE_PIN U16 [get_ports {physical_leds[0]}]
set_property PACKAGE_PIN E19 [get_ports {physical_leds[1]}]
set_property PACKAGE_PIN U19 [get_ports {physical_leds[2]}]
set_property PACKAGE_PIN V19 [get_ports {physical_leds[3]}]
set_property PACKAGE_PIN W18 [get_ports {physical_leds[4]}]
set_property PACKAGE_PIN U15 [get_ports {physical_leds[5]}]
set_property PACKAGE_PIN U14 [get_ports {physical_leds[6]}]
set_property PACKAGE_PIN V14 [get_ports {physical_leds[7]}]
set_property PACKAGE_PIN V13 [get_ports {physical_leds[8]}]
set_property PACKAGE_PIN V3  [get_ports {physical_leds[9]}]
set_property PACKAGE_PIN W3  [get_ports {physical_leds[10]}]
set_property PACKAGE_PIN U3  [get_ports {physical_leds[11]}]
set_property PACKAGE_PIN P3  [get_ports {physical_leds[12]}]
set_property PACKAGE_PIN N3  [get_ports {physical_leds[13]}]
set_property PACKAGE_PIN P1  [get_ports {physical_leds[14]}]
set_property PACKAGE_PIN L1  [get_ports {physical_leds[15]}]
set_property IOSTANDARD LVCMOS33 [get_ports {physical_leds[*]}]

## Configuration
set_property CFGBVS VCCO [current_design]
set_property CONFIG_VOLTAGE 3.3 [current_design]

## 10 MHz processor clock produced by clock_divider (100 MHz / 10)
create_generated_clock -name clk_cpu -source [get_ports clk] -divide_by 10 [get_pins -hierarchical -filter {NAME =~ *clk_div/clk_out_reg/Q}]
