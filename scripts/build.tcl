set_device -name GW2A-18C GW2A-LV18PG256C8/I7
foreach f [glob *.v *.sv] {add_file $f}
add_file pins.cst
add_file timing.sdc
set_option -top_module top
set_option -output_base_name board
set_option -verilog_std sysv2017
set_option -use_sspi_as_gpio 1
run all
