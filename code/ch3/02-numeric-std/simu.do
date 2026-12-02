vlib work
vcom -93 adders.vhd
vcom -93 adders_tb.vhd
vsim adders_tb(RTL)
add wave *
run -all
