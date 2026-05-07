## Clock signal 100MHz 
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## VGA RGB
set_property PACKAGE_PIN G19 [get_ports {vgaRGB[0]}]  ; # VGA red 0
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[0]}]
set_property PACKAGE_PIN H19 [get_ports {vgaRGB[1]}]  ; # VGA red 1
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[1]}]
set_property PACKAGE_PIN J19 [get_ports {vgaRGB[2]}]  ; # VGA red 2
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[2]}]
set_property PACKAGE_PIN N19 [get_ports {vgaRGB[3]}]  ; # VGA red 3
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[3]}]
set_property PACKAGE_PIN J17 [get_ports {vgaRGB[8]}] ; # VGA green 0
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[8]}]
set_property PACKAGE_PIN H17 [get_ports {vgaRGB[9]}] ; # VGA green 1
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[9]}]
set_property PACKAGE_PIN G17 [get_ports {vgaRGB[10]}]  ; # VGA green 2
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[10]}]
set_property PACKAGE_PIN D17 [get_ports {vgaRGB[11]}]  ; # VGA green 3
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[11]}]
set_property PACKAGE_PIN N18 [get_ports {vgaRGB[4]}]  ; # VGA blue 0
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[4]}]
set_property PACKAGE_PIN L18 [get_ports {vgaRGB[5]}]  ; # VGA blue 1
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[5]}]
set_property PACKAGE_PIN K18 [get_ports {vgaRGB[6]}]  ; # VGA blue 2
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[6]}]
set_property PACKAGE_PIN J18 [get_ports {vgaRGB[7]}]  ; # VGA blue 3
set_property IOSTANDARD LVCMOS33 [get_ports {vgaRGB[7]}]

set_property PACKAGE_PIN P19 [get_ports HS]
set_property IOSTANDARD LVCMOS33 [get_ports HS]
set_property PACKAGE_PIN R19 [get_ports VS]
set_property IOSTANDARD LVCMOS33 [get_ports VS]

## Buttons
set_property PACKAGE_PIN U18 [get_ports BTNC]
set_property IOSTANDARD LVCMOS33 [get_ports BTNC]
set_property PACKAGE_PIN W19 [get_ports BTNL]
set_property IOSTANDARD LVCMOS33 [get_ports BTNL]
set_property PACKAGE_PIN T17 [get_ports BTNR]
set_property IOSTANDARD LVCMOS33 [get_ports BTNR]
