# PYNQ-Z2, 125 MHz clock, external USB-UART adapter
set_property -dict { PACKAGE_PIN H16 IOSTANDARD LVCMOS33 } [get_ports { sysclk }]
create_clock -name sysclk -period 8.00 [get_ports { sysclk }]
set_property -dict { PACKAGE_PIN D19 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { reset }]
set_property -dict { PACKAGE_PIN T14 IOSTANDARD LVCMOS33 PULLUP true } [get_ports { Rx }]
set_property -dict { PACKAGE_PIN U12 IOSTANDARD LVCMOS33 } [get_ports { Tx }]
