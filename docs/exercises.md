# 🏋️ All the exercises

Every exercise of the site, in reading order. The solutions are on each page, hidden in collapsible blocks: **try first, then open**. Every page also ends with short **✅ Check yourself** questions.

▶ = a runnable version exists in `code/` (design + testbench + `simu.do`).

## 0. Digital logic

| Page | Exercise | Skill |
|---|---|---|
| [0.1 Boolean algebra](00-digital-logic/boolean-algebra.md) | 1. Prove $x + \overline{x}y = x + y$ | Boolean rules |
| | 2. Simplify G from its truth table | factoring |
| | 3. Simplify $f_1$ with a Karnaugh map | Karnaugh |
| [0.2 Numbers and codes](00-digital-logic/numbers-codes.md) | Check yourself: conversions, 2's complement, overflow | number representation |

## 2. VHDL basics

| Page | Exercise | Skill |
|---|---|---|
| [2.3 Concurrent statements](02-vhdl-basics/concurrent.md) | 1. 2-to-1 multiplexer, three ways ▶ | `and/or`, `when … else`, `with … select` |
| | 2. 4-to-1 multiplexer ▶ | selected assignment |
| [2.4 Components](02-vhdl-basics/components.md) | Build `LOGIC` from two `ANDOR` ▶ | component instantiation, `port map` |
| [2.5 Processes](02-vhdl-basics/processes.md) | Two D flip-flops with resets ▶ | synchronous vs asynchronous reset |
| | Make Q and R change as soon as P changes ▶ | sensitivity list, delta delay |
| [2.6 Delta delay & variables](02-vhdl-basics/delta-variables.md) | Redraw the circuit if V is a signal | signal vs variable hardware |
| | Delta delay with signals and a variable ▶ | delta cycles, step by step |

## 3. VHDL types

| Page | Exercise | Skill |
|---|---|---|
| [3.3 numeric_std](03-types/numeric-std.md) | 1. Add two `std_logic_vector`s ▶ | conversions |
| | 2. Add two integers into a `std_logic_vector` ▶ | `to_unsigned` |
| | 3. Add three different types ▶ | `resize`, mixed types |
| | 4. 8-to-1 multiplexer ▶ | `to_integer` as an index |

## 4. Advanced VHDL

| Page | Exercise | Skill |
|---|---|---|
| [4.2 FSM](04-advanced/fsm.md) | Stopwatch controller ▶ | state diagram → VHDL |
| [4.3 Synchronous design rules](04-advanced/sync-design-rules.md) | 1. How many flip-flops? ▶ | register inference |
| | 2. How many flip-flops? ▶ | register inference |
| | 3. Only one D flip-flop ▶ | rewriting a design |

## 5. DE1-SoC and UART

| Page | Exercise | Skill |
|---|---|---|
| [5.2 Serial communication](05-de1soc/serial.md) | 1. Frame of 'A' with even parity | frame format, LSB first |
| | 2. Maximum bytes per second at 115200 8N1 | baud rate |
| | 3. Cycles per bit and half bit at 9600 baud | timing in clock cycles |
| | 4. Stop bit read as '0' | framing error |
| [5.3 A UART in VHDL](05-de1soc/uart-vhdl.md) | 1. Change the baud rate | generics |
| | 2. Add an even parity bit to the transmitter | FSM extension |
| | 3. Send "OK" on a key press | FSM + ROM + handshake with `Busy` |

## Going further: ideas for practice

Small projects that combine several chapters. Simulate each one with a testbench before trying it on the board.

1. **Counter on the displays**: count seconds (divide the 50 MHz clock with a counter to 49 999 999) and show 00–59 on HEX1 HEX0 (two BCD digits, [0.2](00-digital-logic/numbers-codes.md), [5.1](05-de1soc/board.md)).
2. **Reaction-time game**: an LED lights after a delay; measure the time until `KEY(0)` is pressed and show it in ms (FSM, counter, synchronizer, edge detector).
3. **UART calculator**: receive two digits and an operator from the terminal, send back the result in ASCII ([5.3](05-de1soc/uart-vhdl.md)).
4. **Switches to terminal**: each time `SW` changes (debounced), send its value in hexadecimal on the UART.
