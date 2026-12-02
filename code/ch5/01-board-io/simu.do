vlib work
vcom -93 seg7.vhd
vcom -93 board_demo.vhd
vcom -93 board_demo_tb.vhd
vsim board_demo_tb(RTL)
add wave *
run -all
