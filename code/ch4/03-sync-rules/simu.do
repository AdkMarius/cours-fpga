vlib work
vcom -93 sync_rules.vhd
vcom -93 sync_rules_tb.vhd
vsim sync_rules_tb(RTL)
add wave *
run -all
