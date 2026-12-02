vlib work
vcom -93 combinational.vhd
vcom -93 combinational_tb.vhd
vsim combinational_tb(sim)
add wave *
run -all
