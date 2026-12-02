vlib work
vcom -93 hazard.vhd
vcom -93 hazard_tb.vhd
vsim hazard_tb(sim)
add wave *
run -all
