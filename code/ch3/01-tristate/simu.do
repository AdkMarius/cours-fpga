vlib work
vcom -93 bus_tristate.vhd
vcom -93 bus_tristate_tb.vhd
vsim bus_tristate_tb(RTL)
add wave *
run -all
