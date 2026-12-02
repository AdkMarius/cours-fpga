vlib work
vcom -93 example.vhd
vcom -93 example_tb.vhd
vsim example_tb(RTL)
add wave *
run -all
