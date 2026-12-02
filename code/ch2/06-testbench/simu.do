vlib work
vcom -93 registre_decalage.vhd
vcom -93 shift_tb.vhd
vsim shift_tb(arch)
add wave *
run -all
