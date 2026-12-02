vlib work
vcom -93 processes.vhd
vcom -93 sync.vhd
vcom -93 processes_tb.vhd
vsim processes_tb(RTL)
add wave *
run -all
