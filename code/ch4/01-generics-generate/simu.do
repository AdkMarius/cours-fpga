vlib work
vcom -93 generic_counter.vhd
vcom -93 generate.vhd
vcom -93 generics_tb.vhd
vsim generics_tb(RTL)
add wave *
run -all
