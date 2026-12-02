# 2. VHDL basics

This chapter teaches you to **write**, **read** and **simulate** VHDL. Read the pages in this order:

| # | Page | You will learn |
|---|---|---|
| 2.1 | [Structure of a VHDL file](structure.md) | libraries, `entity`, `port`, `architecture`, comments |
| 2.2 | [Signals, constants, operators](signals-operators.md) | internal wires, initial values, `not and or xor…`, `= /= < >` |
| 2.3 | [Concurrent statements](concurrent.md) | `<=`, `when … else`, `with … select`, multiplexers |
| 2.4 | [Components (structural description)](components.md) | building a design from smaller designs, `port map` |
| 2.5 | [Processes and sequential statements](processes.md) | `process`, `if`, `case`, latches, flip-flops, resets, loops |
| 2.6 | [Delta delay and variables](delta-variables.md) | why signals update "late", `:=` vs `<=` |
| 2.7 | [Simulation and testbenches](simulation.md) | `wait`, `after`, clock generator, `assert` |
| ★ | [Chapter summary](summary.md) | everything on one page |

## Where we are in the design flow

```mermaid
flowchart LR
    A["<b>VHDL description</b><br/>(RTL)<br/>← this chapter"] --> B["Synthesis"]
    B --> C["Place & route"]
    C --> D["Board programming"]
    A -.-> S["Simulation<br/>(ModelSim)<br/>← end of this chapter"]
    style A fill:#4a7fd4,color:#fff,stroke:#2457a6
    style S fill:#4a7fd4,color:#fff,stroke:#2457a6
```

## The key idea: RTL (*Register-Transfer Level*)

**RTL** is a way of describing a digital circuit. Its behaviour is described as:

- **data transferred between registers** (registers are made of flip-flops, *bascules*),
- the **logic operations** applied to that data on the way.

VHDL and Verilog describe circuits at this level. The tools then derive the low-level gates and the real wiring from it.

![RTL: combinational logic between registers](../assets/ch2/rtl-register.svg)

In this tiny example the register holds `Q`. At every clock edge, `Q` goes through the combinational logic (an inverter) and comes back into the register, so `Q` toggles: 0, 1, 0, 1…

> [!TIP]
> Almost every digital circuit is **blocks of combinational logic between registers**. Keep this picture in mind for the whole module.

## Runnable examples for this chapter

| Folder | What it shows |
|---|---|
| `code/ch2/01-structure/` | 3 equivalent descriptions of the same function |
| `code/ch2/02-concurrent/` | 2-to-1 and 4-to-1 multiplexers, every coding style |
| `code/ch2/03-components/` | NAND-based half adder, `ANDOR` / `LOGIC` |
| `code/ch2/04-processes/` | latch vs gate, `case`, default assignment, resets, register chains |
| `code/ch2/05-variables/` | variable vs signal, parity, the delta-delay exercise |
| `code/ch2/06-testbench/` | shift register (3 architectures) + full testbench |

In each folder: open ModelSim, `cd` to it, then type `do simu.do`.
