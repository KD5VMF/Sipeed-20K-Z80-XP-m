create_clock -name clk -period 37.037 [get_ports {clk}]
create_clock -name usb -period 16.666 [get_ports {ulpi_clk}]
create_clock -name pix -period 13.468 [get_nets {display/pclk}]
set_clock_groups -asynchronous -group [get_clocks {clk}] -group [get_clocks {usb}] -group [get_clocks {pix}]
