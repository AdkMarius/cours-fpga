vlib work
vcom -93 variables.vhd
vcom -93 variables_tb.vhd
vcom -93 delta_tb.vhd
# 1) variables vs signals + parity
vsim variables_tb(RTL)
add wave *
run -all
# 2) delta-delay exercise (read the "p1 run" reports in the transcript)
vsim testbench(arch)
add wave *
run -all
