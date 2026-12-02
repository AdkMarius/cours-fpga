# VHDL-2008: note the -2008 switch
vlib work
vcom -2008 vhdl2008.vhd
vsim demo2008_tb(sim)
add wave *
run -all
