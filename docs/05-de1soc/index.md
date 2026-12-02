# 5. The DE1-SoC board and interfacing

*Interfaçage avec un FPGA*

Chapters 2 to 4 taught you to describe hardware. This chapter puts it **on a real board**: which inputs and outputs the DE1-SoC offers, how they are wired, and how the FPGA talks to a computer over a **serial link (UART)**. The UART is the core of the mini-project.

| # | Page | You will learn |
|---|---|---|
| 5.1 | [The DE1-SoC board](board.md) | SoC = processor + FPGA, push buttons (pull-up), switches, LEDs, 7-segment displays, GPIO headers, pin assignment |
| 5.2 | [Serial communication and the UART protocol](serial.md) | serial vs parallel, common serial interfaces, the UART frame, baud rate, how a receiver finds the bits, parity |
| 5.3 | [A UART in VHDL](uart-vhdl.md) | transmitter, receiver, echo top level, testbench that plays the PC, wiring and testing on the board |
| ★ | [Chapter summary](summary.md) | everything on one page |

## Runnable examples for this chapter

| Folder / file | What it shows |
|---|---|
| `code/ch5/01-board-io/` | 7-segment decoder, a first top level using SW, KEY, LEDR, HEX0 and HEX1 (key presses counted with a synchronizer and an edge detector) |
| `code/ch5/02-uart/` | `uart_tx`, `uart_rx`, the `uart_echo` top level, and a testbench that checks a loopback and then plays the PC at 115200 baud |
| `code/ch5/de1soc_pins.tcl` | pin assignments of the DE1-SoC (clock, keys, switches, LEDs, the 6 displays, UART on GPIO_0) |
| `code/ch5/de1soc.sdc` | timing constraint for the 50 MHz clock |

Both top levels were also compiled with Quartus for the board's chip (5CSEMA5F31C6) with these two files.
