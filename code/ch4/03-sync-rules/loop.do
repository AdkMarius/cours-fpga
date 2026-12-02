# Demonstrates an unstable combinational loop: the simulation stops at 10 ns
# with "Iteration limit ... reached". This is EXPECTED.
vlib work
vcom -93 loop_unstable.vhd
vsim rebouclage_tb(arch)
add wave *
run -all
