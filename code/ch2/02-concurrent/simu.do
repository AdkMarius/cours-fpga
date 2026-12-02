vlib work
vcom -93 mux21.vhd
vcom -93 mux41.vhd
vcom -93 example4.vhd
vcom -93 concurrent_tb.vhd
vsim concurrent_tb(RTL)
add wave *
run -all
