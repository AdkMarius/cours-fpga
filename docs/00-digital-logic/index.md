# 0. Digital logic fundamentals

*Électronique numérique : logique combinatoire et séquentielle*

Before writing VHDL you need to know **what hardware you are describing**. This chapter covers the prerequisites of the whole module: logic gates, Boolean algebra, binary numbers, flip-flops and counters. Every later chapter relies on it.

| # | Page | You will learn |
|---|---|---|
| 0.1 | [Boolean algebra & Karnaugh maps](boolean-algebra.md) | logic variables, NOT/AND/OR, properties, De Morgan, canonical forms, simplification with Karnaugh maps |
| 0.2 | [Numbers and codes](numbers-codes.md) | bases 2/10/16, conversions, negative numbers (sign-magnitude, 1's and 2's complement), overflow, BCD, ASCII, Gray, parity |
| 0.3 | [Combinational logic](combinational.md) | gate symbols, NAND/NOR universality, **hazards**, multiplexer, encoder, decoder |
| 0.4 | [Sequential logic: flip-flops](sequential.md) | RS latch, D latch, synchronous vs asynchronous, master-slave, D and JK flip-flops, truth and excitation tables |
| 0.5 | [Counters, registers, memories](counters-registers.md) | ripple vs synchronous counters, modulo-N counters, buffer and shift registers, RAM / ROM |

## How this connects to the FPGA course

| This chapter | Where it is used later |
|---|---|
| Truth tables, Karnaugh | what a **LUT** stores (ch. 1), simplifying `when…else` (ch. 2) |
| Two's complement | `signed` in `numeric_std` (ch. 3) |
| Hazards | **glitches** on FSM outputs and why we register them (ch. 4) |
| Multiplexer | what `when…else` / `with…select` synthesize to (ch. 2) |
| D flip-flop, master-slave | every `rising_edge(clk)` process (ch. 2) |
| Ripple vs synchronous counter | why FPGA designs use **one clock** (ch. 4, sync design rules) |
| Shift register, RAM | `generate` (ch. 4), arrays as memories (ch. 3) |

## Runnable examples

| Folder | What it shows |
|---|---|
| `code/ch0/01-combinational/` | XOR from 4 NANDs, mux as function generator, priority encoder, decoder, Gray code |
| `code/ch0/02-hazards/` | hazards made visible with gate delays (`after`), and their fix with the consensus term |
| `code/ch0/03-sequential/` | RS latch from NOR gates, D latch, master-slave flip-flop, JK, ripple counter (transient states), mod-10 counter |

> [!NOTE]
> The hazard and latch examples use `after` delays to show real gate behaviour. These delays are for **simulation only**: synthesis ignores them.
