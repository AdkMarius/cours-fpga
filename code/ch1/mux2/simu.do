# Run from this folder:  vsim -do simu.do        (GUI)
#                    or: vsim -c -do "do simu.do; quit -f"   (console only)
vlib work
vcom -93 mux2.vhd
vcom -93 mux2_tb.vhd
vsim mux2_tb(RTL)
add wave *
run -all
