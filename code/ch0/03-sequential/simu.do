vlib work
vcom -93 sequential.vhd
vcom -93 sequential_tb.vhd
vsim sequential_tb(sim)
add wave *
run -all
