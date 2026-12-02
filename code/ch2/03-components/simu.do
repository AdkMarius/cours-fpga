vlib work
# compile the sub-components first, then the top-level, then the testbench
vcom -93 nand_gate.vhd
vcom -93 halfadder.vhd
vcom -93 andor.vhd
vcom -93 components_tb.vhd
vsim components_tb(RTL)
add wave *
run -all
