# PYNQ-Z2, 125 MHz clock, external USB-UART adapter
set_property -dict { PACKAGE_PIN H16 IOSTANDARD LVCMOS33 } [get_ports { Clk }]
create_clock -name Clk -period 8.000 [get_ports { Clk }]
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { Rx }]
set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports { Tx }]
