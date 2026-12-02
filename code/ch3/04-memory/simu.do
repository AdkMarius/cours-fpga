vlib work
vcom -93 rams.vhd
vcom -93 rams_tb.vhd
vsim rams_tb(RTL)
add wave *
run -all
