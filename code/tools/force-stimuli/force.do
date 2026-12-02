# Simulation without testbench: the inputs are driven by "force" commands.
vlib work
vcom -93 example.vhd
vsim example(RTL)
add wave *
# A: period 100 ns, starts at 0;  B: period 200 ns;  C: period 400 ns
# -> A B C go through the 8 combinations 000 ... 111 in 400 ns
force A 0 0, 1 50ns  -repeat 100ns
force B 0 0, 1 100ns -repeat 200ns
force C 0 0, 1 200ns -repeat 400ns
run 375ns
# now C B A = 111: Y must be 0
echo "at $now : A=[examine A] B=[examine B] C=[examine C] Y=[examine Y]"
run 50ns
echo "at $now : A=[examine A] B=[examine B] C=[examine C] Y=[examine Y]"
