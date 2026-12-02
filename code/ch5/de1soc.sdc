# Timing constraint: the 50 MHz board clock (period 20 ns)
create_clock -name CLOCK_50 -period 20.000 [get_ports CLOCK_50]
derive_clock_uncertainty
