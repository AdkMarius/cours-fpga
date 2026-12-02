vlib work
vcom -93 ../01-board-io/seg7.vhd
vcom -93 uart_tx.vhd
vcom -93 uart_rx.vhd
vcom -93 uart_echo.vhd
vcom -93 uart_tb.vhd
vsim uart_tb(RTL)
add wave Clk Start TxData Line Valid RxData
add wave PcTx FpgaTx LEDR
run -all
