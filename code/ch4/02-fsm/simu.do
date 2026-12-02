vlib work
vcom -93 fsm.vhd
vcom -93 watch_controller.vhd
vcom -93 fsm_tb.vhd
vsim fsm_tb(RTL)
add wave *
add wave /fsm_tb/U1/State
run -all
